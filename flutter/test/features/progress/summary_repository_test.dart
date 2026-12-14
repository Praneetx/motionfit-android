import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/core/db/database.dart';
import 'package:motionfit/features/progress/data/summary_repository.dart';
import 'package:motionfit/features/progress/domain/activity_summary_calculator.dart';
import 'package:motionfit/features/progress/domain/day_activity.dart';

import '../../support/test_database.dart';

class _FailingSummaryRepository extends SummaryRepository {
  _FailingSummaryRepository(super.dailyStepsDao, super.workoutDao);

  @override
  Future<List<DayActivity>> loadRecorded(DateTime start, DateTime end) {
    throw StateError('simulated read failure');
  }
}

void main() {
  late MotionfitDatabase db;
  late SummaryRepository repository;

  setUp(() async {
    db = await openTestDatabase();
    repository = SummaryRepository(db.dailyStepsDao, db.workoutDao);
  });

  test('empty period is a successful zero-filled series', () async {
    final today = DateTime.now();
    final result = await repository.loadDailySeriesResult(today, today);

    expect(result.isSuccess, isTrue);
    expect(result.errorMessage, isNull);
    expect(result.data, isNotNull);
    expect(result.data, hasLength(1));
    expect(result.data!.single.steps, 0);
  });

  test('read failure is an error and legacy read still zero fills', () async {
    final today = DateTime.now();
    final failing = _FailingSummaryRepository(db.dailyStepsDao, db.workoutDao);

    final result = await failing.loadDailySeriesResult(today, today);
    expect(result.isSuccess, isFalse);
    expect(result.data, isNull);
    expect(result.errorMessage, isNotNull);

    final legacy = await failing.getDailySeries(today, today);
    expect(legacy, hasLength(1));
    expect(legacy.single.steps, 0);
  });

  test('recorded steps and workouts are merged and zero filled', () async {
    expect(
      (await repository.loadRecorded(
        DateTime(2031, 6, 10),
        DateTime(2031, 6, 11),
      ))
          .isEmpty,
      isTrue,
    );

    await db.dailyStepsDao.insertIgnoringConflict(
      date: '2031-06-10',
      steps: 1200,
      lastRawSensor: null,
      source: 'manual',
      createdAt: '2031-06-10T10:00:00',
      updatedAt: '2031-06-10T10:00:00',
    );
    await db.workoutDao.insertWorkout(
      workoutType: 'Yoga',
      workoutDate: '2031-06-10',
      durationMinutes: 30,
      durationSeconds: null,
      stepCount: null,
      notes: null,
      createdAt: '2031-06-10T10:00:00',
      updatedAt: '2031-06-10T10:00:00',
    );
    await db.workoutDao.insertWorkout(
      workoutType: 'Walking',
      workoutDate: '2031-06-10',
      durationMinutes: 15,
      durationSeconds: null,
      stepCount: null,
      notes: null,
      createdAt: '2031-06-10T10:00:00',
      updatedAt: '2031-06-10T10:00:00',
    );
    await db.workoutDao.insertWorkout(
      workoutType: 'Yoga',
      workoutDate: '2031-06-11',
      durationMinutes: 20,
      durationSeconds: null,
      stepCount: null,
      notes: null,
      createdAt: '2031-06-11T10:00:00',
      updatedAt: '2031-06-11T10:00:00',
    );

    final series = await repository.getDailySeries(
      DateTime(2031, 6, 9),
      DateTime(2031, 6, 12),
    );
    expect(series, hasLength(4));
    expect(series[0].dateIso, '2031-06-09');
    expect(series[0].steps, 0);
    expect(series[1].dateIso, '2031-06-10');
    expect(series[1].steps, 1200);
    expect(series[1].workoutCount, 2);
    expect(series[1].workoutMinutes, 45);
    expect(series[2].dateIso, '2031-06-11');
    expect(series[2].steps, 0);
    expect(series[2].workoutCount, 1);
    expect(series[2].workoutMinutes, 20);
    expect(series[3].steps, 0);

    expect(ActivitySummaryCalculator.totalSteps(series), 1200);
    expect(ActivitySummaryCalculator.totalMinutes(series), 65);
    expect(ActivitySummaryCalculator.totalWorkouts(series), 3);
    expect(ActivitySummaryCalculator.averageSteps(series), 300);
    expect(ActivitySummaryCalculator.activeDays(series), 2);
  });

  test('day summary returns steps and workout totals for one date', () async {
    final empty = await repository.getDaySummary('2031-06-10');
    expect(empty.steps, 0);
    expect(empty.workoutCount, 0);
    expect(empty.workoutMinutes, 0);

    final invalid = await repository.loadDaySummary('not-a-date');
    expect(invalid.dateIso, 'not-a-date');
    expect(invalid.steps, 0);

    await db.dailyStepsDao.insertIgnoringConflict(
      date: '2031-06-10',
      steps: 4321,
      lastRawSensor: null,
      source: 'manual',
      createdAt: '2031-06-10T10:00:00',
      updatedAt: '2031-06-10T10:00:00',
    );
    await db.workoutDao.insertWorkout(
      workoutType: 'Cycling',
      workoutDate: '2031-06-10',
      durationMinutes: 25,
      durationSeconds: null,
      stepCount: null,
      notes: null,
      createdAt: '2031-06-10T10:00:00',
      updatedAt: '2031-06-10T10:00:00',
    );

    final day = await repository.getDaySummary('2031-06-10');
    expect(day.dateIso, '2031-06-10');
    expect(day.steps, 4321);
    expect(day.workoutCount, 1);
    expect(day.workoutMinutes, 25);
  });

  test('week and month series span Monday-Sunday and full month', () async {
    final week = await repository.getWeekSeries(DateTime(2031, 6, 11));
    expect(week, hasLength(7));
    expect(week.first.dateIso, '2031-06-09');
    expect(week.last.dateIso, '2031-06-15');

    final month = await repository.getMonthSeries(DateTime(2031, 2, 10));
    expect(month, hasLength(28));
    expect(month.first.dateIso, '2031-02-01');
    expect(month.last.dateIso, '2031-02-28');
  });
}
