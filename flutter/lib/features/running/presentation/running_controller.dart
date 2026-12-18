import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/strings.dart';
import '../domain/running_session_controller.dart';
import 'running_state.dart';

part 'running_controller.g.dart';

/// Binds the single tracker for the Run route.
///
/// The tracker still owns the clock, sensor baseline and the exactly-once
/// finish transaction. This controller mirrors immutable snapshots, forwards
/// commands and keeps the saved summary on screen.
@riverpod
class RunningController extends _$RunningController {
  bool _active = false;
  bool _pendingStopRequest = false;
  bool _tickInFlight = false;
  StreamSubscription<RunningSnapshot>? _subscription;
  Timer? _ticker;

  @override
  RunningUiState build() {
    ref.onDispose(_disposeInternal);
    return const RunningUiState();
  }

  void _disposeInternal() {
    _active = false;
    _ticker?.cancel();
    _ticker = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  /// Binds while the route is visible; safe to call repeatedly.
  Future<void> start() async {
    if (_active) {
      return;
    }
    _active = true;
    _subscribe();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    await _connect();
  }

  /// Unbinds when the route leaves the foreground; the run itself continues.
  Future<void> stop() async {
    _active = false;
    _ticker?.cancel();
    _ticker = null;
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    if (!ref.mounted) {
      return;
    }
    state = state.copyWith(connected: false);
  }

  void _subscribe() {
    unawaited(_subscription?.cancel());
    final tracker = ref.read(runningTrackerProvider);
    _subscription = tracker.watchSnapshots().listen(_onSnapshot);
  }

  void _onSnapshot(RunningSnapshot snapshot) {
    if (!_active || !ref.mounted) {
      return;
    }
    final current = state;
    if (current.finishing || current.summary != null || current.error != null) {
      return;
    }
    state = current.copyWith(snapshot: snapshot, connected: true);
  }

  Future<void> _connect() async {
    final tracker = ref.read(runningTrackerProvider);
    try {
      final environment = await tracker.environment();
      final snapshot = await tracker.getSnapshot();
      if (!_active || !ref.mounted) {
        return;
      }
      _applySnapshot(snapshot);
      state = state.copyWith(environment: environment, connected: true);
      await _consumePendingStop();
    } catch (_) {
      if (_active && ref.mounted) {
        _enterError();
      }
    }
  }

  /// Re-reads the live snapshot after returning from settings or a dialog.
  Future<void> refresh() async {
    final tracker = ref.read(runningTrackerProvider);
    await tracker.refresh();
    final current = state;
    if (!_active ||
        current.finishing ||
        current.summary != null ||
        current.error != null) {
      return;
    }
    try {
      final environment = await tracker.environment();
      final snapshot = await tracker.getSnapshot();
      if (!ref.mounted) {
        return;
      }
      final latest = state;
      if (latest.finishing || latest.summary != null || latest.error != null) {
        return;
      }
      state = latest.copyWith(
        snapshot: snapshot,
        connected: true,
        environment: environment,
      );
    } catch (_) {
      // Keep the last snapshot; the next tick or action retries.
    }
  }

  /// Re-evaluates the tracker and snapshot after a permission result.
  Future<void> onPermissionsChanged() async {
    final tracker = ref.read(runningTrackerProvider);
    await tracker.refresh();
    final current = state;
    if (current.finishing || current.summary != null || current.error != null) {
      return;
    }
    try {
      final environment = await tracker.environment();
      await _renderSnapshot();
      if (ref.mounted) {
        state = state.copyWith(environment: environment);
      }
    } catch (_) {
      await _renderSnapshot();
    }
  }

  /// A notification Stop tap arrives before or after binding.
  Future<void> requestStopWhenConnected() async {
    if (!state.connected) {
      _pendingStopRequest = true;
      return;
    }
    await _showStopConfirmation();
  }

  Future<void> _consumePendingStop() async {
    if (!_pendingStopRequest) {
      return;
    }
    _pendingStopRequest = false;
    await _showStopConfirmation();
  }

  Future<RunningFeedback?> startRun() async {
    if (!state.connected) {
      return RunningFeedback.couldNotStart;
    }
    final result = await ref.read(runningTrackerProvider).startRun();
    if (!result.isSuccess) {
      return RunningFeedback.couldNotStart;
    }
    state = state.copyWith(summary: null, error: null);
    await _renderSnapshot();
    return null;
  }

  Future<RunningFeedback?> togglePauseResume() async {
    if (!state.connected) {
      return null;
    }
    final status = state.snapshot.status;
    if (status != RunningSnapshotStatus.running &&
        status != RunningSnapshotStatus.paused) {
      return null;
    }
    final tracker = ref.read(runningTrackerProvider);
    final result = status == RunningSnapshotStatus.running
        ? await tracker.pauseRun()
        : await tracker.resumeRun();
    if (!result.isSuccess) {
      return RunningFeedback.actionFailed;
    }
    await _renderSnapshot();
    return null;
  }

  Future<RunningFeedback?> resumeInterruptedRun() async {
    if (!state.connected) {
      return RunningFeedback.actionFailed;
    }
    final result = await ref.read(runningTrackerProvider).resumeRun();
    if (!result.isSuccess) {
      return RunningFeedback.actionFailed;
    }
    _pendingStopRequest = false;
    await _renderSnapshot();
    return null;
  }

  Future<void> requestStopConfirmation() async {
    if (!state.connected) {
      return;
    }
    await _showStopConfirmation();
  }

  void dismissStopConfirmation() {
    state = state.copyWith(stopConfirmation: null);
  }

  Future<RunningFeedback?> confirmFinish() async {
    final confirmed = state.stopConfirmation;
    if (confirmed == null) {
      return null;
    }
    state = state.copyWith(stopConfirmation: null);
    if (!state.connected) {
      return RunningFeedback.couldNotSave;
    }
    state = state.copyWith(finishing: true);
    final result = await ref.read(runningTrackerProvider).finishRun();
    if (!ref.mounted) {
      return null;
    }
    if (!result.ok) {
      final detail = result.message == null ? '' : '\n\n${result.message}';
      state = state.copyWith(
        finishing: false,
        error: RunningScreenError(
          title: AppStrings.runningSaveFailedTitle,
          body: '${AppStrings.runningSaveFailedBody}$detail',
        ),
      );
      return null;
    }
    final summary = RunningSummary(
      durationMs: result.durationMs >= 0
          ? result.durationMs
          : confirmed.durationMs,
      stepCount: result.stepCount,
    );
    state = state.copyWith(finishing: false, summary: summary);
    return RunningFeedback.saved;
  }

  void requestDiscardConfirmation() {
    if (!state.connected || state.finishing) {
      return;
    }
    state = state.copyWith(discardConfirmation: true);
  }

  void dismissDiscardConfirmation() {
    state = state.copyWith(discardConfirmation: false);
  }

  Future<RunningFeedback?> confirmDiscard() async {
    state = state.copyWith(discardConfirmation: false);
    if (!state.connected) {
      return RunningFeedback.couldNotDiscard;
    }
    final result = await ref.read(runningTrackerProvider).discardRun();
    if (!result.isSuccess) {
      return RunningFeedback.couldNotDiscard;
    }
    state = state.copyWith(summary: null, error: null);
    await _renderSnapshot();
    return RunningFeedback.discarded;
  }

  Future<void> retry() async {
    final tracker = ref.read(runningTrackerProvider);
    if (!state.connected) {
      try {
        final environment = await tracker.environment();
        final snapshot = await tracker.getSnapshot();
        if (!ref.mounted) {
          return;
        }
        state = state.copyWith(
          error: null,
          snapshot: snapshot,
          environment: environment,
          connected: true,
        );
        await _consumePendingStop();
      } catch (_) {
        if (ref.mounted) {
          _enterError();
        }
      }
      return;
    }
    state = state.copyWith(error: null);
    await _renderSnapshot();
  }

  Future<void> _showStopConfirmation() async {
    final current = state;
    if (current.finishing || current.summary != null) {
      return;
    }
    final snapshot = await ref
        .read(runningTrackerProvider)
        .requestFinishSnapshot();
    if (!ref.mounted) {
      return;
    }
    final latest = state;
    if (latest.finishing || latest.summary != null) {
      return;
    }
    if (snapshot.status == RunningSnapshotStatus.ready) {
      return;
    }
    state = latest.copyWith(
      stopConfirmation: RunningStopConfirmation(
        durationMs: snapshot.durationMs,
        stepCount: snapshot.stepCount,
        interrupted: snapshot.status == RunningSnapshotStatus.interrupted,
      ),
    );
  }

  Future<void> _renderSnapshot() async {
    final snapshot = await ref.read(runningTrackerProvider).getSnapshot();
    if (!ref.mounted) {
      return;
    }
    _applySnapshot(snapshot);
  }

  void _applySnapshot(RunningSnapshot snapshot) {
    final current = state;
    if (current.finishing || current.summary != null || current.error != null) {
      return;
    }
    state = current.copyWith(snapshot: snapshot, connected: true);
  }

  void _tick() {
    if (_tickInFlight) {
      return;
    }
    final current = state;
    if (!_active ||
        current.finishing ||
        current.summary != null ||
        current.error != null) {
      return;
    }
    if (!current.connected ||
        current.snapshot.status != RunningSnapshotStatus.running) {
      return;
    }
    _tickInFlight = true;
    final tracker = ref.read(runningTrackerProvider);
    unawaited(() async {
      try {
        final snapshot = await tracker.getSnapshot();
        if (!ref.mounted || !_active) {
          return;
        }
        final latest = state;
        if (latest.finishing ||
            latest.summary != null ||
            latest.error != null) {
          return;
        }
        state = latest.copyWith(snapshot: snapshot);
      } catch (_) {
        // Keep the last snapshot until the next tick.
      } finally {
        _tickInFlight = false;
      }
    }());
  }

  void _enterError() {
    state = state.copyWith(
      error: const RunningScreenError(
        title: AppStrings.runningErrorTitle,
        body: AppStrings.runningErrorBody,
      ),
    );
  }
}
