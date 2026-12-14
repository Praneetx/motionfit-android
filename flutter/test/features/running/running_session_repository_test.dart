import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/core/db/db_constants.dart';
import 'package:motionfit/features/running/data/running_session_repository.dart';
import 'package:motionfit/features/running/domain/running_session_clock.dart';
import 'package:motionfit/features/workouts/data/workout_repository.dart';

import '../../support/test_database.dart';

void main() {
  const startedAt = '2031-08-10T23:50:00';
  const startDate = '2031-08-10';
  const startElapsed = 1000;

  late MotionfitDatabase db;
  late RunningSessionRepository repository;
  late WorkoutRepository workoutRepository;

  setUp(() async {
    db = await openTestDatabase();
    repository = RunningSessionRepository(db);
    workoutRepository = WorkoutRepository(db.workoutDao);
  });

  Future<void> startSession() async {
    expect(
      (await repository.start(startedAt, startElapsed, 7, 500)).isSuccess,
      isTrue,
    );
  }

  Future<int> sessionCount() async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS c FROM running_sessions')
        .getSingle();
    return row.read<int>('c');
  }

  test('start inserts one active singleton snapshot', () async {
    expect(
      (await repository.start(startedAt, startElapsed, 7, 500)).isSuccess,
      isTrue,
    );

    final session = await repository.getSession();
    expect(session, isNotNull);
    expect(session!.id, 1);
    expect(session.status, RunningStatus.active);
    expect(session.startedAt, startedAt);
    expect(session.startedElapsedMs, startElapsed);
    expect(session.accumulatedMs, 0);
    expect(session.lastResumedElapsedMs, startElapsed);
    expect(session.durationMs, 0);
    expect(session.stepCount, 0);
    expect(session.startRawSteps, 500);
    expect(session.lastRawSteps, 500);
    expect(session.bootCount, 7);
    expect(session.isInterrupted, isFalse);
    expect(await sessionCount(), 1);
  });

  test(
    'second start does not create second row or replace the first',
    () async {
      await startSession();

      final second = await repository.start(
        '2031-08-11T00:10:00',
        2000,
        8,
        900,
      );

      expect(second.isSuccess, isFalse);
      expect(second.message, 'A run is already in progress.');
      final session = await repository.getSession();
      expect(session, isNotNull);
      expect(session!.startedAt, startedAt);
      expect(session.startedElapsedMs, startElapsed);
      expect(session.startRawSteps, 500);
      expect(await sessionCount(), 1);
    },
  );

  test('start validates arguments', () async {
    expect(
      (await repository.start('not-a-time', startElapsed, 1, null)).message,
      'The run start time is invalid.',
    );
    expect(
      (await repository.start(startedAt, -1, 1, null)).message,
      'The run start time is invalid.',
    );
    expect(
      (await repository.start(startedAt, startElapsed, 1, -1)).message,
      'Step count cannot be negative.',
    );
    expect(await sessionCount(), 0);
  });

  test('pause and resume persist clock and duration snapshots', () async {
    await startSession();

    expect((await repository.pause(61000)).isSuccess, isTrue);
    final paused = await repository.getSession();
    expect(paused, isNotNull);
    expect(paused!.status, RunningStatus.paused);
    expect(paused.accumulatedMs, 60000);
    expect(paused.lastResumedElapsedMs, isNull);
    expect(paused.durationMs, 60000);

    expect((await repository.resume(121000)).isSuccess, isTrue);
    final resumed = await repository.getSession();
    expect(resumed, isNotNull);
    expect(resumed!.status, RunningStatus.active);
    expect(resumed.accumulatedMs, 60000);
    expect(resumed.lastResumedElapsedMs, 121000);
    expect(resumed.durationMs, 60000);
  });

  test(
    'interrupted state is stored and read with frozen step snapshots',
    () async {
      await startSession();
      expect((await repository.update(31000, 42, 542)).isSuccess, isTrue);

      expect((await repository.markInterrupted(61000)).isSuccess, isTrue);

      final interrupted = await repository.getSession();
      expect(interrupted, isNotNull);
      expect(interrupted!.isInterrupted, isTrue);
      expect(interrupted.status, RunningStatus.paused);
      expect(interrupted.accumulatedMs, 60000);
      expect(interrupted.durationMs, 60000);
      expect(interrupted.lastResumedElapsedMs, isNull);
      expect(interrupted.stepCount, 42);
      expect(interrupted.lastRawSteps, 542);

      expect((await repository.resume(121000)).isSuccess, isTrue);
      final resumed = await repository.getSession();
      expect(resumed, isNotNull);
      expect(resumed!.isInterrupted, isFalse);
      expect(resumed.status, RunningStatus.active);
    },
  );

  test('finish inserts one Running workout and deletes the session', () async {
    await startSession();
    expect((await repository.update(30000, 123, 623)).isSuccess, isTrue);

    expect((await repository.finish(62000)).isSuccess, isTrue);

    expect(await repository.getSession(), isNull);
    expect(await sessionCount(), 0);

    final workouts = await workoutRepository.getForDate(startDate);
    expect(workouts, hasLength(1));
    final workout = workouts.single;
    expect(workout.workoutType, DatabaseContract.runningType);
    expect(workout.workoutDate, startDate);
    expect(workout.durationMinutes, 2);
    expect(workout.durationSeconds, 61);
    expect(workout.stepCount, 123);
    expect(workout.notes, isNull);
  });

  test('finish without sensor stores null steps', () async {
    expect(
      (await repository.start(startedAt, startElapsed, 7, null)).isSuccess,
      isTrue,
    );

    expect((await repository.finish(62000)).isSuccess, isTrue);

    final workouts = await workoutRepository.getForDate(startDate);
    expect(workouts, hasLength(1));
    expect(workouts.single.stepCount, isNull);
    expect(workouts.single.durationSeconds, 61);
  });

  test('finish with sensor and zero steps stores zero not null', () async {
    await startSession();

    expect((await repository.finish(62000)).isSuccess, isTrue);

    final workouts = await workoutRepository.getForDate(startDate);
    expect(workouts, hasLength(1));
    expect(workouts.single.stepCount, 0);
  });

  test('finishing twice inserts only one workout', () async {
    await startSession();

    expect((await repository.finish(62000)).isSuccess, isTrue);
    final second = await repository.finish(92000);
    expect(second.isSuccess, isFalse);
    expect(second.message, 'This run has already finished.');

    expect(await workoutRepository.getForDate(startDate), hasLength(1));
    expect(await sessionCount(), 0);
  });

  test(
    'failing workout insert rolls back and leaves the session for retry',
    () async {
      await startSession();
      await db.customStatement(
        'CREATE TRIGGER fail_running_workout_insert '
        'BEFORE INSERT ON ${DatabaseContract.tableWorkouts} '
        "BEGIN SELECT RAISE(ABORT, 'forced failure'); END;",
      );
      try {
        final failed = await repository.finish(62000);
        expect(failed.isSuccess, isFalse);
        expect(failed.message, 'Could not save the run. Please try again.');
      } finally {
        await db.customStatement(
          'DROP TRIGGER IF EXISTS fail_running_workout_insert',
        );
      }

      expect(await repository.getSession(), isNotNull);
      expect(await sessionCount(), 1);
      expect(await workoutRepository.getForDate(startDate), isEmpty);

      expect((await repository.finish(62000)).isSuccess, isTrue);
      expect(await workoutRepository.getForDate(startDate), hasLength(1));
    },
  );

  test(
    'finish with latest live steps saves the final partial interval',
    () async {
      await startSession();
      expect((await repository.update(30000, 10, 510)).isSuccess, isTrue);

      expect((await repository.finish(62000, 77)).isSuccess, isTrue);

      final workouts = await workoutRepository.getForDate(startDate);
      expect(workouts, hasLength(1));
      expect(workouts.single.stepCount, 77);
      expect(workouts.single.durationSeconds, 61);
    },
  );

  test('late first sensor reading becomes the baseline without counting past steps', () async {
    expect(
      (await repository.start(startedAt, startElapsed, 7, null)).isSuccess,
      isTrue,
    );

    expect((await repository.initializeStepBaseline(9000)).isSuccess, isTrue);
    final baseline = await repository.getSession();
    expect(baseline, isNotNull);
    expect(baseline!.startRawSteps, 9000);
    expect(baseline.lastRawSteps, 9000);
    expect(baseline.stepCount, 0);

    expect((await repository.initializeStepBaseline(9999)).isSuccess, isTrue);
    final unchanged = await repository.getSession();
    expect(unchanged, isNotNull);
    expect(unchanged!.startRawSteps, 9000);
  });

  test('reboot freeze uses persisted duration not new uptime', () async {
    await startSession();
    expect((await repository.update(31000, 42, 542)).isSuccess, isTrue);

    expect((await repository.markInterruptedAfterReboot()).isSuccess, isTrue);
    final interrupted = await repository.getSession();
    expect(interrupted, isNotNull);
    expect(interrupted!.isInterrupted, isTrue);
    expect(interrupted.accumulatedMs, 30000);
    expect(interrupted.durationMs, 30000);
    expect(interrupted.lastResumedElapsedMs, isNull);
    expect(interrupted.stepCount, 42);

    expect((await repository.resume(900000)).isSuccess, isTrue);
    expect((await repository.finish(910000)).isSuccess, isTrue);
    final workouts = await workoutRepository.getForDate(startDate);
    expect(workouts.single.durationSeconds, 40);
  });

  test('discard deletes the session without inserting a workout', () async {
    await startSession();

    expect((await repository.discard()).isSuccess, isTrue);

    expect(await repository.getSession(), isNull);
    expect(await sessionCount(), 0);
    expect(await workoutRepository.getForDate(startDate), isEmpty);
  });

  test('step snapshots are non-negative and survive reload', () async {
    await startSession();

    expect((await repository.update(31000, 321, 821)).isSuccess, isTrue);
    final updated = await repository.getSession();
    expect(updated, isNotNull);
    expect(updated!.stepCount, 321);
    expect(updated.lastRawSteps, 821);
    expect(updated.durationMs, 30000);

    expect((await repository.update(32000, -1, 821)).isSuccess, isFalse);
    expect((await repository.update(32000, 321, -5)).isSuccess, isFalse);

    final afterRejected = await repository.getSession();
    expect(afterRejected, isNotNull);
    expect(afterRejected!.stepCount, 321);
    expect(afterRejected.lastRawSteps, 821);
  });

  test('commands without a session return explicit errors', () async {
    expect((await repository.pause(1000)).message, 'No run is in progress.');
    expect((await repository.resume(1000)).message, 'No run is in progress.');
    expect(
      (await repository.update(1000, 1, null)).message,
      'No run is in progress.',
    );
    expect(
      (await repository.markInterrupted(1000)).message,
      'No run is in progress.',
    );
    expect(
      (await repository.markInterruptedAfterReboot()).message,
      'No run is in progress.',
    );
    expect(
      (await repository.initializeStepBaseline(10)).message,
      'No run is in progress.',
    );
    expect(
      (await repository.finish(1000)).message,
      'This run has already finished.',
    );
    expect((await repository.discard()).isSuccess, isTrue);
  });
}
