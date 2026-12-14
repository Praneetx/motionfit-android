import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/progress/domain/activity_summary_calculator.dart';
import 'package:motionfit/features/progress/domain/day_activity.dart';

/// Ported from `ActivitySummaryCalculatorTest.java`: zero-filling, totals and
/// rounding behaviour.
void main() {
  DayActivity day(String date, int steps, int minutes, int count) =>
      DayActivity(
        dateIso: date,
        steps: steps,
        workoutMinutes: minutes,
        workoutCount: count,
      );

  group('ActivitySummaryCalculator', () {
    test('zeroFill_addsMissingDaysAsZero', () {
      const dates = ['2026-07-01', '2026-07-02', '2026-07-03'];
      final recorded = [day('2026-07-02', 500, 20, 1)];

      final series = ActivitySummaryCalculator.zeroFill(dates, recorded);

      expect(series, hasLength(3));
      expect(series[0].steps, 0);
      expect(series[1].steps, 500);
      expect(series[1].workoutMinutes, 20);
      expect(series[1].workoutCount, 1);
      expect(series[2].workoutMinutes, 0);
    });

    test('zeroFill_keepsDatesInGivenOrder', () {
      const dates = ['2026-07-03', '2026-07-01', '2026-07-02'];
      final series = ActivitySummaryCalculator.zeroFill(dates, []);

      expect(series[0].dateIso, '2026-07-03');
      expect(series[1].dateIso, '2026-07-01');
      expect(series[2].dateIso, '2026-07-02');
    });

    test('totals_sumEveryDayExactlyOnce', () {
      final days = [
        day('2026-07-01', 1000, 10, 1),
        day('2026-07-02', 2000, 20, 2),
        day('2026-07-03', 0, 0, 0),
      ];
      expect(ActivitySummaryCalculator.totalSteps(days), 3000);
      expect(ActivitySummaryCalculator.totalMinutes(days), 30);
      expect(ActivitySummaryCalculator.totalWorkouts(days), 3);
    });

    test('averageSteps_roundsToNearest', () {
      final days = [
        day('2026-07-01', 1000, 0, 0),
        day('2026-07-02', 2000, 0, 0),
      ];
      expect(ActivitySummaryCalculator.averageSteps(days), 1500);

      final thirds = [
        day('a', 1, 0, 0),
        day('b', 2, 0, 0),
        day('c', 2, 0, 0),
      ];
      expect(ActivitySummaryCalculator.averageSteps(thirds), 2); // 1.67 -> 2
    });

    test('bestStepDay_returnsHighestDay', () {
      final days = [
        day('2026-07-01', 1000, 0, 0),
        day('2026-07-02', 5000, 0, 0),
        day('2026-07-03', 3000, 0, 0),
      ];
      final best = ActivitySummaryCalculator.bestStepDay(days);

      expect(best, isNotNull);
      expect(best!.dateIso, '2026-07-02');
      expect(best.steps, 5000);
    });

    test('activeDays_countsDaysWithAnyActivity', () {
      final days = [
        day('2026-07-01', 1000, 0, 0),
        day('2026-07-02', 0, 0, 0),
        day('2026-07-03', 0, 15, 1),
        day('2026-07-04', 0, 0, 0),
      ];
      expect(ActivitySummaryCalculator.activeDays(days), 2);
    });

    test('emptyList_isHandledSafely', () {
      final empty = <DayActivity>[];
      expect(ActivitySummaryCalculator.totalSteps(empty), 0);
      expect(ActivitySummaryCalculator.averageSteps(empty), 0);
      expect(ActivitySummaryCalculator.bestStepDay(empty), isNull);
      expect(ActivitySummaryCalculator.activeDays(empty), 0);
    });
  });
}
