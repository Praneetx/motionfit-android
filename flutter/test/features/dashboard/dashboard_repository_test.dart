import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/dashboard/data/dashboard_repository.dart';
import 'package:motionfit/features/goals/data/goal_repository.dart';
import 'package:motionfit/features/progress/data/summary_repository.dart';
import 'package:motionfit/features/progress/domain/day_summary.dart';
import 'package:motionfit/features/workouts/data/workout_repository.dart';
import 'package:motionfit/features/workouts/domain/workout.dart';

import '../../support/test_database.dart';

class _FailingSummaryRepository extends SummaryRepository {
  _FailingSummaryRepository(super.dailyStepsDao, super.workoutDao);

  @override
  Future<DaySummary> loadDaySummary(String? dateIso) {
    throw StateError('forced summary failure');
  }
}

class _FailingWorkoutRepository extends WorkoutRepository {
  _FailingWorkoutRepository(super.dao);

  @override
  Future<List<Workout>> loadWorkouts(
    String? typeFilter,
    String? dateFilter,
    int limit,
  ) {
    throw StateError('forced workout failure');
  }
}

void main() {
  const emptyDay = '2031-06-06';

  test('empty day is successful zero data', () async {
    final db = await openTestDatabase();
    final repository = DashboardRepository(
      SummaryRepository(db.dailyStepsDao, db.workoutDao),
      GoalRepository(db.fitnessGoalDao),
      WorkoutRepository(db.workoutDao),
    );

    final result = await repository.loadResult(emptyDay);

    expect(result.isSuccess, isTrue);
    expect(result.data, isNotNull);
    expect(result.data!.dateIso, emptyDay);
    expect(result.data!.steps, 0);
    expect(result.data!.workoutCount, 0);
    expect(result.data!.workoutMinutes, 0);
    expect(result.data!.recentWorkouts, isEmpty);
    expect(result.data!.stepGoal, 8000);
    expect(result.data!.workoutMinutesGoal, 30);
  });

  test('invalid date is an error not zero data', () async {
    final db = await openTestDatabase();
    final repository = DashboardRepository(
      SummaryRepository(db.dailyStepsDao, db.workoutDao),
      GoalRepository(db.fitnessGoalDao),
      WorkoutRepository(db.workoutDao),
    );

    final result = await repository.loadResult('not-a-date');

    expect(result.isSuccess, isFalse);
    expect(result.data, isNull);
    expect(result.errorMessage, 'The selected date is not valid.');
  });

  test('summary read failure is an error not zero data', () async {
    final db = await openTestDatabase();
    final repository = DashboardRepository(
      _FailingSummaryRepository(db.dailyStepsDao, db.workoutDao),
      GoalRepository(db.fitnessGoalDao),
      WorkoutRepository(db.workoutDao),
    );

    final result = await repository.loadResult(emptyDay);

    expect(result.isSuccess, isFalse);
    expect(result.data, isNull);
    expect(result.errorMessage, isNotNull);
  });

  test('recent workout read failure is an error not zero data', () async {
    final db = await openTestDatabase();
    final repository = DashboardRepository(
      SummaryRepository(db.dailyStepsDao, db.workoutDao),
      GoalRepository(db.fitnessGoalDao),
      _FailingWorkoutRepository(db.workoutDao),
    );

    final result = await repository.loadResult(emptyDay);

    expect(result.isSuccess, isFalse);
    expect(result.data, isNull);
    expect(result.errorMessage, isNotNull);
  });

  test('loads steps, goals and at most five recent workouts', () async {
    final db = await openTestDatabase();
    await db.dailyStepsDao.insertIgnoringConflict(
      date: emptyDay,
      steps: 1500,
      lastRawSensor: null,
      source: 'manual',
      createdAt: '2031-06-06T10:00:00',
      updatedAt: '2031-06-06T10:00:00',
    );
    for (var i = 0; i < 6; i++) {
      await db.workoutDao.insertWorkout(
        workoutType: 'Yoga',
        workoutDate: '2031-06-0${i + 1}',
        durationMinutes: 10,
        durationSeconds: null,
        stepCount: null,
        notes: null,
        createdAt: '2031-06-06T10:00:00',
        updatedAt: '2031-06-06T10:00:00',
      );
    }
    final repository = DashboardRepository(
      SummaryRepository(db.dailyStepsDao, db.workoutDao),
      GoalRepository(db.fitnessGoalDao),
      WorkoutRepository(db.workoutDao),
    );

    final result = await repository.loadResult(emptyDay);
    expect(result.isSuccess, isTrue);
    expect(result.data!.steps, 1500);
    expect(result.data!.workoutCount, 1);
    expect(result.data!.workoutMinutes, 10);
    expect(result.data!.recentWorkouts, hasLength(5));
    expect(await repository.load(emptyDay), isNotNull);
    expect(await repository.load('bad'), isNull);
  });
}
