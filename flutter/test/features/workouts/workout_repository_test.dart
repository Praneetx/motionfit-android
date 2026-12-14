import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/features/workouts/data/workout_repository.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';

import '../../support/test_database.dart';

class _FailingWorkoutRepository extends WorkoutRepository {
  _FailingWorkoutRepository(super.dao);

  @override
  Future<List<Workout>> loadWorkouts(
    String? typeFilter,
    String? dateFilter,
    int limit,
  ) {
    throw StateError('simulated read failure');
  }
}

void main() {
  const date = '2031-07-10';

  late MotionfitDatabase db;
  late WorkoutRepository repository;

  setUp(() async {
    db = await openTestDatabase();
    repository = WorkoutRepository(db.workoutDao);
  });

  Future<int> insertWorkout(Workout workout) async {
    var insertedId = 0;
    final result = await repository.insert(
      workout,
      onInserted: (id) => insertedId = id,
    );
    expect(result.isSuccess, isTrue, reason: result.message);
    return insertedId;
  }

  test('exact duration and steps round trip', () async {
    final id = await insertWorkout(
      const Workout(
        workoutType: 'Running',
        workoutDate: date,
        durationMinutes: 1,
        notes: 'interval run',
        durationSeconds: 65,
        stepCount: 123,
      ),
    );
    expect(id, greaterThan(0));

    final stored = await repository.getById(id);
    expect(stored, isNotNull);
    expect(stored!.durationSeconds, 65);
    expect(stored.stepCount, 123);
    expect(stored.durationMinutes, 1);
  });

  test('manual workout leaves exact fields null', () async {
    final id = await insertWorkout(
      const Workout(
        workoutType: 'Yoga',
        workoutDate: date,
        durationMinutes: 30,
      ),
    );

    final stored = await repository.getById(id);
    expect(stored, isNotNull);
    expect(stored!.durationSeconds, isNull);
    expect(stored.stepCount, isNull);
  });

  test('update preserves exact fields carried by the model', () async {
    final id = await insertWorkout(
      const Workout(
        workoutType: 'Running',
        workoutDate: date,
        durationMinutes: 1,
        notes: 'first note',
        durationSeconds: 65,
        stepCount: 123,
      ),
    );

    final stored = await repository.getById(id);
    expect(stored, isNotNull);
    final updatedInput = Workout(
      id: stored!.id,
      workoutType: stored.workoutType,
      workoutDate: stored.workoutDate,
      durationMinutes: 2,
      notes: 'updated note',
      durationSeconds: stored.durationSeconds,
      stepCount: stored.stepCount,
    );
    expect((await repository.update(updatedInput)).isSuccess, isTrue);

    final updated = await repository.getById(id);
    expect(updated, isNotNull);
    expect(updated!.durationMinutes, 2);
    expect(updated.notes, 'updated note');
    expect(updated.durationSeconds, 65);
    expect(updated.stepCount, 123);
  });

  test('negative exact duration is rejected', () async {
    final result = await repository.insert(
      const Workout(
        workoutType: 'Running',
        workoutDate: date,
        durationMinutes: 1,
        durationSeconds: -1,
      ),
    );
    expect(result.isSuccess, isFalse);
    expect(await repository.getAll(), isEmpty);
  });

  test('negative step count is rejected', () async {
    final result = await repository.insert(
      const Workout(
        workoutType: 'Running',
        workoutDate: date,
        durationMinutes: 1,
        stepCount: -1,
      ),
    );
    expect(result.isSuccess, isFalse);
    expect(await repository.getAll(), isEmpty);
  });

  test('validation errors keep exact messages', () async {
    expect(
      (await repository.insert(null)).message,
      'The workout details are missing.',
    );
    expect(
      (await repository.insert(
        const Workout(workoutType: '  ', workoutDate: date, durationMinutes: 1),
      )).message,
      'Please choose a workout type.',
    );
    expect(
      (await repository.insert(
        const Workout(
          workoutType: 'Yoga',
          workoutDate: 'bad-date',
          durationMinutes: 1,
        ),
      )).message,
      'Please choose a valid workout date.',
    );
    expect(
      (await repository.insert(
        const Workout(
          workoutType: 'Yoga',
          workoutDate: date,
          durationMinutes: 0,
        ),
      )).message,
      'Duration must be a positive number of minutes.',
    );
    expect(
      (await repository.insert(
        const Workout(
          workoutType: 'Yoga',
          workoutDate: date,
          durationMinutes: 1,
          durationSeconds: 0,
        ),
      )).message,
      'Exact duration must be a positive number of seconds.',
    );
    expect(
      (await repository.update(null)).message,
      'This workout could not be found.',
    );
  });

  test('filters by type and date and orders newest first', () async {
    await insertWorkout(
      const Workout(
        workoutType: 'Yoga',
        workoutDate: '2031-07-10',
        durationMinutes: 20,
      ),
    );
    await insertWorkout(
      const Workout(
        workoutType: 'Running',
        workoutDate: '2031-07-11',
        durationMinutes: 10,
      ),
    );
    await insertWorkout(
      const Workout(
        workoutType: 'Running',
        workoutDate: '2031-07-10',
        durationMinutes: 30,
      ),
    );

    final all = await repository.getAll();
    expect(all.map((w) => w.workoutDate), [
      '2031-07-11',
      '2031-07-10',
      '2031-07-10',
    ]);

    final running = await repository.getWorkouts(' Running ', null, 0);
    expect(running, hasLength(2));
    expect(running.every((w) => w.workoutType == 'Running'), isTrue);

    final onDate = await repository.getWorkouts(null, '2031-07-10', 0);
    expect(onDate, hasLength(2));

    final recent = await repository.getRecent(1);
    expect(recent, hasLength(1));
    expect(recent.single.workoutDate, '2031-07-11');
  });

  test('update and delete reject missing workout ids', () async {
    expect(
      (await repository.update(
        const Workout(
          id: 999,
          workoutType: 'Yoga',
          workoutDate: date,
          durationMinutes: 10,
        ),
      )).message,
      'This workout could not be found.',
    );
    expect(
      (await repository.delete(999)).message,
      'This workout could not be found.',
    );
  });

  test('notes are trimmed and blank notes become null', () async {
    final id = await insertWorkout(
      const Workout(
        workoutType: 'Yoga',
        workoutDate: date,
        durationMinutes: 15,
        notes: '   ',
      ),
    );
    final stored = await repository.getById(id);
    expect(stored?.notes, isNull);
  });

  test('empty history is a successful empty list', () async {
    final result = await repository.loadWorkoutsResult(null, null, 0);
    expect(result.isSuccess, isTrue);
    expect(result.errorMessage, isNull);
    expect(result.data, isNotNull);
    expect(result.data, isEmpty);
  });

  test(
    'read failure is an error and legacy read still returns empty',
    () async {
      final failing = _FailingWorkoutRepository(db.workoutDao);

      final result = await failing.loadWorkoutsResult(null, null, 0);
      expect(result.isSuccess, isFalse);
      expect(result.data, isNull);
      expect(result.errorMessage, isNotNull);
      expect(result.errorMessage, 'Could not load workouts. Please try again.');

      expect(await failing.getWorkouts(null, null, 0), isEmpty);
    },
  );
}
