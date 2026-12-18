import 'dart:async';

import '../core/utils/date_utils.dart';
import '../core/utils/result.dart';
import '../features/running/data/running_session_repository.dart';
import '../features/running/domain/cadence_tracker.dart';
import '../features/running/domain/running_session.dart';
import '../features/running/domain/running_session_clock.dart';
import '../features/running/domain/running_session_controller.dart';
import 'platform_services.dart';

/// In-process Running tracker built on the shared Running domain and the
/// durable `running_sessions` row.
///
/// The clock is a monotonic elapsed-time source and every transition runs
/// through [RunningSessionRepository], so finish still inserts exactly one
/// Running workout and deletes the session atomically.
class LocalRunningTracker implements RunningTracker {
  LocalRunningTracker({
    required this.repository,
    required this.stepSource,
    this.environmentSource,
    int? bootId,
    this.sensorAvailable = true,
    this.activityPermissionGranted = true,
    this.notificationsAllowed = true,
    this.foregroundTracking = false,
    this.tickInterval = const Duration(seconds: 1),
  }) : bootId = bootId ?? _newBootId();

  /// Unique per app process, stored in the session's `bootCount` column so a
  /// session left by an earlier process is detected regardless of clock values.
  final int bootId;
  final RunningSessionRepository repository;
  final StepCounterSource stepSource;
  final Future<RunningEnvironment> Function()? environmentSource;
  final Duration tickInterval;
  final CadenceTracker _cadence = CadenceTracker();
  final StreamController<RunningSnapshot> _snapshots =
      StreamController<RunningSnapshot>.broadcast();

  static const int _maxSteps = 0x7fffffff;

  static int _newBootId() =>
      DateTime.now().microsecondsSinceEpoch.remainder(0x3ffffffe) + 2;

  bool sensorAvailable;
  bool activityPermissionGranted;
  bool notificationsAllowed;
  bool foregroundTracking;

  Timer? _ticker;
  bool _tickInFlight = false;

  bool get _hasSensor => sensorAvailable;

  @override
  Future<RunningSnapshot> getSnapshot() async {
    final varNow = stepSource.elapsedNowMs();
    var session = await repository.getSession();
    if (session == null) {
      return RunningSessionController.snapshot(
        clock: null,
        nowMs: varNow,
        interrupted: false,
        stepCount: null,
        cadence: null,
        sensorAvailable: sensorAvailable,
        foregroundTracking: false,
        notificationsAllowed: notificationsAllowed,
        startedAt: null,
      );
    }
    final clock = _clockOf(session);
    final fromEarlierProcess = session.bootCount >= 0 && session.bootCount != bootId;
    final looksFromEarlierBoot =
        clock.status == RunningStatus.active &&
        (clock.startedElapsedMs > varNow ||
            (clock.lastResumedElapsedMs != null &&
                clock.lastResumedElapsedMs! > varNow));
    if ((fromEarlierProcess || looksFromEarlierBoot) && !session.isInterrupted) {
      await repository.markInterruptedAfterReboot();
      session = await repository.getSession() ?? session;
    }
    final hasSteps = session.startRawSteps != null;
    return RunningSessionController.snapshot(
      clock: _clockOf(session),
      nowMs: varNow,
      interrupted: session.isInterrupted,
      stepCount: hasSteps ? session.stepCount : null,
      cadence: _cadence.cadenceAt(varNow),
      sensorAvailable: sensorAvailable,
      foregroundTracking: foregroundTracking,
      notificationsAllowed: notificationsAllowed,
      startedAt: session.startedAt,
    );
  }

  static RunningClockState _clockOf(RunningSession session) =>
      RunningClockState(
        status: session.status ?? RunningStatus.paused,
        startedElapsedMs: session.startedElapsedMs,
        accumulatedMs: session.accumulatedMs,
        lastResumedElapsedMs: session.lastResumedElapsedMs,
        durationMs: session.durationMs,
      );

  @override
  Stream<RunningSnapshot> watchSnapshots() => _snapshots.stream;

  @override
  Future<RunningEnvironment> environment() async {
    final source = environmentSource;
    if (source != null) {
      try {
        final env = await source();
        sensorAvailable = env.sensorAvailable;
        activityPermissionGranted = env.activityPermissionGranted;
        notificationsAllowed = env.notificationsAllowed;
        return env;
      } catch (_) {
        // Keep the last known facts.
      }
    }
    return RunningEnvironment(
      sensorAvailable: sensorAvailable,
      activityPermissionGranted: activityPermissionGranted,
      notificationsAllowed: notificationsAllowed,
    );
  }

  @override
  Future<OperationResult> startRun() async {
    final now = stepSource.elapsedNowMs();
    final raw = _hasSensor ? await stepSource.readRawSteps() : null;
    final result = await repository.start(
      DateUtils.nowTimestamp(),
      now,
      bootId,
      raw,
    );
    if (result.isSuccess) {
      _cadence.reset();
      if (raw != null) {
        _cadence.onReading(raw, now);
      }
      _startTicker();
      await _emit();
    }
    return result;
  }

  @override
  Future<OperationResult> pauseRun() async {
    final session = await repository.getSession();
    if (session == null) {
      return OperationResult.error('No run is in progress.');
    }
    final result = await repository.pause(stepSource.elapsedNowMs());
    if (result.isSuccess) {
      _stopTicker();
      _cadence.reset();
      await _emit();
    }
    return result;
  }

  @override
  Future<OperationResult> resumeRun() async {
    final session = await repository.getSession();
    if (session == null) {
      return OperationResult.error('No run is in progress.');
    }
    final result = await repository.resume(stepSource.elapsedNowMs());
    if (result.isSuccess) {
      _cadence.reset();
      _startTicker();
      await _emit();
    }
    return result;
  }

  @override
  Future<RunningSnapshot> requestFinishSnapshot() => getSnapshot();

  @override
  Future<RunningFinishResult> finishRun() async {
    final snapshot = await requestFinishSnapshot();
    if (snapshot.status == RunningSnapshotStatus.ready) {
      return const RunningFinishResult(
        ok: false,
        message: 'No run is in progress.',
      );
    }
    final session = await repository.getSession();
    final now = stepSource.elapsedNowMs();
    final durationMs = session == null
        ? snapshot.durationMs
        : RunningSessionClock.finish(
            _clockOf(session),
            now,
          ).durationMs.clamp(0, 0x7fffffffffffffff);
    final result = await repository.finish(now, snapshot.stepCount);
    if (!result.isSuccess) {
      return RunningFinishResult(ok: false, message: result.message);
    }
    _stopTicker();
    _cadence.reset();
    await _emit();
    return RunningFinishResult(
      ok: true,
      durationMs: durationMs,
      stepCount: snapshot.stepCount,
    );
  }

  @override
  Future<OperationResult> discardRun() async {
    final result = await repository.discard();
    if (result.isSuccess) {
      _stopTicker();
      _cadence.reset();
      await _emit();
    }
    return result;
  }

  @override
  Future<void> refresh() => _emit();

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(tickInterval, (_) => _tick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _tick() async {
    if (_tickInFlight) {
      return;
    }
    _tickInFlight = true;
    try {
      var session = await repository.getSession();
      if (session == null ||
          session.isInterrupted ||
          session.status != RunningStatus.active) {
        _stopTicker();
        await _emit();
        return;
      }
      final now = stepSource.elapsedNowMs();
      if (_hasSensor) {
        final raw = await stepSource.readRawSteps();
        if (raw != null) {
          if (session.startRawSteps == null) {
            await repository.initializeStepBaseline(raw);
            _cadence.onReading(raw, now);
            await repository.update(now, 0, raw);
          } else {
            var steps = session.stepCount;
            final lastRaw = session.lastRawSteps ?? session.startRawSteps!;
            if (raw >= lastRaw) {
              steps += raw - lastRaw;
            } else if (_startedBeforeToday(session.startedAt)) {
              // Today's pedometer total resets at midnight; the run spans the
              // reset, so everything since midnight belongs to this run.
              steps += raw;
            }
            _cadence.onReading(raw, now);
            await repository.update(
              now,
              steps.clamp(0, _maxSteps),
              raw,
            );
          }
        } else {
          await repository.update(now, session.stepCount, session.lastRawSteps);
        }
      } else {
        await repository.update(now, session.stepCount, session.lastRawSteps);
      }
      await _emit();
    } finally {
      _tickInFlight = false;
    }
  }

  static bool _startedBeforeToday(String? startedAt) {
    if (startedAt == null || startedAt.length < 10) {
      return false;
    }
    return startedAt.substring(0, 10).compareTo(DateUtils.todayIso()) < 0;
  }

  Future<void> _emit() async {
    if (_snapshots.isClosed) {
      return;
    }
    final snapshot = await getSnapshot();
    if (!_snapshots.isClosed) {
      _snapshots.add(snapshot);
    }
  }

  void dispose() {
    _stopTicker();
    _snapshots.close();
  }
}
