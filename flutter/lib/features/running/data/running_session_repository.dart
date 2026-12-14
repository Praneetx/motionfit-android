import '../../../core/db/database.dart';
import '../../../core/db/db_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import '../domain/running_session.dart';
import '../domain/running_session_clock.dart';
import '../domain/workout_duration.dart';

/// Read/write access to the singleton `running_sessions` row.
///
/// All transitions run in a transaction. Finish re-reads the row inside its
/// transaction, inserts exactly one Running workout, deletes the session and
/// only then commits. If anything fails, the transaction rolls back and the
/// session is left in place for a retry.
class RunningSessionRepository {
  RunningSessionRepository(this._database);

  final MotionfitDatabase _database;

  static RunningStatus _readStatus(String? value) =>
      (value ?? '').toLowerCase() == DatabaseContract.runningStatusActive
      ? RunningStatus.active
      : RunningStatus.paused;

  static String _writeStatus(RunningStatus status) =>
      status == RunningStatus.active
      ? DatabaseContract.runningStatusActive
      : DatabaseContract.runningStatusPaused;

  static bool _isValidStartedAt(String? value) =>
      DateUtils.isValidTimestamp(value);

  static RunningSession _toModel(RunningSessionRow row) {
    return RunningSession(
      id: row.id,
      status: _readStatus(row.status),
      startedAt: row.startedAt,
      startedElapsedMs: row.startedElapsedMs,
      accumulatedMs: row.accumulatedMs,
      durationMs: row.durationMs,
      lastResumedElapsedMs: row.lastResumedElapsedMs,
      stepCount: row.stepCount,
      startRawSteps: row.startRawSteps,
      lastRawSteps: row.lastRawSteps,
      bootCount: row.bootCount,
      isInterrupted: row.interrupted,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static RunningClockState _toClockState(RunningSession session) {
    return RunningClockState(
      status: session.status ?? RunningStatus.paused,
      startedElapsedMs: session.startedElapsedMs,
      accumulatedMs: session.accumulatedMs,
      lastResumedElapsedMs: session.lastResumedElapsedMs,
      durationMs: session.durationMs,
    );
  }

  Future<RunningSession?> _readSession() async {
    final row = await _database.runningSessionDao.get();
    return row == null ? null : _toModel(row);
  }

  static int _atLeastZero(int value) => value < 0 ? 0 : value;

  /// Starts the only allowed session. A second start is rejected and leaves
  /// the existing row untouched.
  Future<OperationResult> start(
    String? startedAt,
    int startedElapsedMs,
    int bootCount,
    int? startRawSteps,
  ) async {
    if (!_isValidStartedAt(startedAt)) {
      return OperationResult.error('The run start time is invalid.');
    }
    if (startedElapsedMs < 0) {
      return OperationResult.error('The run start time is invalid.');
    }
    if (startRawSteps != null && startRawSteps < 0) {
      return OperationResult.error('Step count cannot be negative.');
    }

    final clock = RunningSessionClock.start(startedElapsedMs);
    try {
      return await _database.transaction(() async {
        if (await _readSession() != null) {
          return OperationResult.error('A run is already in progress.');
        }

        final now = DateUtils.nowTimestamp();
        final inserted = await _database.runningSessionDao.insertSession(
          id: RunningSession.singletonId,
          status: DatabaseContract.runningStatusActive,
          startedAt: startedAt!,
          startedElapsedMs: clock.startedElapsedMs,
          accumulatedMs: 0,
          durationMs: 0,
          lastResumedElapsedMs: clock.lastResumedElapsedMs,
          stepCount: 0,
          startRawSteps: startRawSteps,
          lastRawSteps: startRawSteps,
          bootCount: bootCount,
          interrupted: false,
          createdAt: now,
          updatedAt: now,
        );
        if (inserted != 1) {
          throw StateError(
            'Unexpected running_sessions insert result: $inserted',
          );
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error(
        'Could not start the run. Please try again.',
      );
    }
  }

  /// Returns the current session, or `null` when no run is in progress.
  Future<RunningSession?> getSession() async {
    try {
      return await _readSession();
    } catch (_) {
      return null;
    }
  }

  /// Emits the current session whenever the singleton row changes.
  Stream<RunningSession?> watchSession() {
    return _database.runningSessionDao.watch().map(
      (row) => row == null ? null : _toModel(row),
    );
  }

  /// Pauses the clock and persists the accumulated duration snapshot.
  Future<OperationResult> pause(int nowElapsedMs) =>
      _transitionClock(nowElapsedMs, pause: true);

  /// Resumes the clock and clears any interrupted/recovery flag.
  Future<OperationResult> resume(int nowElapsedMs) =>
      _transitionClock(nowElapsedMs, pause: false);

  Future<OperationResult> _transitionClock(
    int nowElapsedMs, {
    required bool pause,
  }) async {
    try {
      return await _database.transaction(() async {
        final session = await _readSession();
        if (session == null) {
          return OperationResult.error('No run is in progress.');
        }

        final before = _toClockState(session);
        final after = pause
            ? RunningSessionClock.pause(before, nowElapsedMs)
            : RunningSessionClock.resume(before, nowElapsedMs);

        final rows = await _database.runningSessionDao.updateClock(
          id: RunningSession.singletonId,
          status: _writeStatus(after.status),
          accumulatedMs: _atLeastZero(after.accumulatedMs),
          durationMs: _atLeastZero(after.durationMs),
          lastResumedElapsedMs: after.lastResumedElapsedMs,
          markInterrupted: pause ? session.isInterrupted : false,
          updatedAt: DateUtils.nowTimestamp(),
        );
        if (rows != 1) {
          throw StateError('Could not update the running clock.');
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error(
        'Could not update the run. Please try again.',
      );
    }
  }

  /// Persists the periodic duration/step snapshot.
  Future<OperationResult> update(
    int nowElapsedMs,
    int stepCount,
    int? lastRawSteps,
  ) async {
    if (stepCount < 0) {
      return OperationResult.error('Step count cannot be negative.');
    }
    if (lastRawSteps != null && lastRawSteps < 0) {
      return OperationResult.error('Step count cannot be negative.');
    }

    try {
      return await _database.transaction(() async {
        final session = await _readSession();
        if (session == null) {
          return OperationResult.error('No run is in progress.');
        }

        final snapshot = RunningSessionClock.snapshot(
          _toClockState(session),
          nowElapsedMs,
        );
        final rows = await _database.runningSessionDao.updateSnapshot(
          id: RunningSession.singletonId,
          durationMs: _atLeastZero(snapshot.durationMs),
          stepCount: stepCount,
          lastRawSteps: lastRawSteps,
          updatedAt: DateUtils.nowTimestamp(),
        );
        if (rows != 1) {
          throw StateError('Could not update the running session.');
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error(
        'Could not update the run. Please try again.',
      );
    }
  }

  /// Freezes the session after a reboot/elapsed-time invalidation and marks it
  /// as interrupted. The UI must offer Resume / Finish / Discard.
  Future<OperationResult> markInterrupted(int nowElapsedMs) async {
    try {
      return await _database.transaction(() async {
        final session = await _readSession();
        if (session == null) {
          return OperationResult.error('No run is in progress.');
        }

        final frozen = RunningSessionClock.pause(
          _toClockState(session),
          nowElapsedMs,
        );
        final rows = await _database.runningSessionDao.updateClock(
          id: RunningSession.singletonId,
          status: _writeStatus(frozen.status),
          accumulatedMs: _atLeastZero(frozen.accumulatedMs),
          durationMs: _atLeastZero(frozen.durationMs),
          lastResumedElapsedMs: frozen.lastResumedElapsedMs,
          markInterrupted: true,
          updatedAt: DateUtils.nowTimestamp(),
        );
        if (rows != 1) {
          throw StateError('Could not mark the running session interrupted.');
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error(
        'Could not update the run. Please try again.',
      );
    }
  }

  /// Freezes the persisted duration without using the current uptime. This is
  /// the reboot-safe recovery path: downtime and time spent after a crash are
  /// never added to the run.
  Future<OperationResult> markInterruptedAfterReboot() async {
    try {
      return await _database.transaction(() async {
        final session = await _readSession();
        if (session == null) {
          return OperationResult.error('No run is in progress.');
        }

        final frozen = RunningSessionClock.recover(
          _toClockState(session),
          0,
          sameBoot: false,
        );
        final rows = await _database.runningSessionDao.updateClock(
          id: RunningSession.singletonId,
          status: _writeStatus(frozen.status),
          accumulatedMs: _atLeastZero(frozen.accumulatedMs),
          durationMs: _atLeastZero(frozen.durationMs),
          lastResumedElapsedMs: frozen.lastResumedElapsedMs,
          markInterrupted: true,
          updatedAt: DateUtils.nowTimestamp(),
        );
        if (rows != 1) {
          throw StateError('Could not mark the running session interrupted.');
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error(
        'Could not update the run. Please try again.',
      );
    }
  }

  /// Records the first raw sensor value as the session baseline when the
  /// service started before the sensor delivered its initial reading.
  Future<OperationResult> initializeStepBaseline(int startRawSteps) async {
    if (startRawSteps < 0) {
      return OperationResult.error('Step count cannot be negative.');
    }
    try {
      return await _database.transaction(() async {
        final session = await _readSession();
        if (session == null) {
          return OperationResult.error('No run is in progress.');
        }
        if (session.startRawSteps != null) {
          return OperationResult.ok();
        }

        final rows = await _database.runningSessionDao.initializeStepBaseline(
          id: RunningSession.singletonId,
          startRawSteps: startRawSteps,
          updatedAt: DateUtils.nowTimestamp(),
        );
        if (rows != 1) {
          throw StateError('Could not initialize the running step baseline.');
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error(
        'Could not update the run. Please try again.',
      );
    }
  }

  /// Saves exactly one Running workout and deletes the session in one
  /// transaction. An absent session is treated as already finished.
  Future<OperationResult> finish(int nowElapsedMs, [int? stepCount]) async {
    if (stepCount != null && stepCount < 0) {
      return OperationResult.error('Step count cannot be negative.');
    }
    try {
      return await _database.transaction(() async {
        final session = await _readSession();
        if (session == null) {
          return OperationResult.error('This run has already finished.');
        }
        if (!_isValidStartedAt(session.startedAt)) {
          return OperationResult.error('The run start time is invalid.');
        }
        final startedAt = session.startedAt!;

        final workoutDate = startedAt.substring(0, 10);
        final finalClock = RunningSessionClock.finish(
          _toClockState(session),
          nowElapsedMs,
        );
        final durationSeconds = WorkoutDuration.seconds(finalClock.durationMs);
        final durationMinutes = WorkoutDuration.minutes(durationSeconds);
        final steps = session.startRawSteps == null
            ? null
            : _atLeastZero(stepCount ?? session.stepCount);

        final now = DateUtils.nowTimestamp();
        final workoutId = await _database.workoutDao.insertWorkout(
          workoutType: DatabaseContract.runningType,
          workoutDate: workoutDate,
          durationMinutes: durationMinutes,
          durationSeconds: durationSeconds,
          stepCount: steps,
          notes: null,
          createdAt: now,
          updatedAt: now,
        );
        if (workoutId <= 0) {
          throw StateError('Could not insert the finished workout.');
        }

        final deleted = await _database.runningSessionDao.deleteById(
          RunningSession.singletonId,
        );
        if (deleted != 1) {
          throw StateError('Could not delete the finished running session.');
        }
        return OperationResult.ok();
      });
    } catch (_) {
      return OperationResult.error('Could not save the run. Please try again.');
    }
  }

  /// Deletes the session without creating a workout.
  Future<OperationResult> discard() async {
    try {
      await _database.runningSessionDao.deleteById(RunningSession.singletonId);
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not discard the run. Please try again.',
      );
    }
  }
}
