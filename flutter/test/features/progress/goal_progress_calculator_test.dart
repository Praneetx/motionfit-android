import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/progress/domain/goal_progress_calculator.dart';

/// Ported from `GoalProgressCalculatorTest.java`.
void main() {
  group('GoalProgressCalculator', () {
    test('percent_computesFifty', () {
      expect(
        GoalProgressCalculator.percent(5000, 10000),
        closeTo(50.0, 0.0001),
      );
    });

    test('percent_isZeroWhenNothingDone', () {
      expect(GoalProgressCalculator.percent(0, 8000), closeTo(0.0, 0.0001));
    });

    test('percent_neverDividesByZero', () {
      expect(GoalProgressCalculator.percent(5000, 0), closeTo(0.0, 0.0001));
      expect(GoalProgressCalculator.percent(5000, -10), closeTo(0.0, 0.0001));
    });

    test('percent_canExceedHundred', () {
      expect(
        GoalProgressCalculator.percent(12000, 8000),
        closeTo(150.0, 0.0001),
      );
    });

    test('percent_treatsNegativeActualAsZero', () {
      expect(GoalProgressCalculator.percent(-500, 8000), closeTo(0.0, 0.0001));
    });

    test('clampedPercent_neverAboveHundred', () {
      expect(GoalProgressCalculator.clampedPercent(12000, 8000), 100);
      expect(GoalProgressCalculator.clampedPercent(4000, 8000), 50);
    });

    test('roundedPercent_roundsToNearest', () {
      expect(GoalProgressCalculator.roundedPercent(999, 1000), 100);
      expect(GoalProgressCalculator.roundedPercent(2, 3), 67);
    });

    test('fraction_isClampedBetweenZeroAndOne', () {
      expect(GoalProgressCalculator.fraction(4000, 8000), closeTo(0.5, 0.0001));
      expect(
        GoalProgressCalculator.fraction(12000, 8000),
        closeTo(1.0, 0.0001),
      );
      expect(GoalProgressCalculator.fraction(0, 8000), closeTo(0.0, 0.0001));
    });

    test('isReached_onlyWhenGoalIsPositiveAndMet', () {
      expect(GoalProgressCalculator.isReached(8000, 8000), isTrue);
      expect(GoalProgressCalculator.isReached(9000, 8000), isTrue);
      expect(GoalProgressCalculator.isReached(7999, 8000), isFalse);
      expect(GoalProgressCalculator.isReached(5, 0), isFalse);
    });

    test('formatPercent_hasOneDecimalPlace', () {
      expect(GoalProgressCalculator.formatPercent(5000, 10000), '50.0%');
    });
  });
}
