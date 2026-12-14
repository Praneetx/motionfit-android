/// Pure goal-progress maths shared by the dashboard, goals and progress screens.
class GoalProgressCalculator {
  const GoalProgressCalculator._();

  /// Raw percentage of a goal that was achieved. May be above 100.
  static double percent(int actual, int goal) {
    if (goal <= 0) {
      return 0;
    }
    final safeActual = actual < 0 ? 0 : actual;
    return safeActual * 100.0 / goal;
  }

  /// Percentage rounded to the nearest whole number (can exceed 100).
  static int roundedPercent(int actual, int goal) {
    if (goal <= 0) {
      return 0;
    }
    return percent(actual, goal).round();
  }

  /// Percentage clamped into the 0..100 range (for a progress bar label).
  static int clampedPercent(int actual, int goal) {
    final value = percent(actual, goal);
    if (value < 0) {
      return 0;
    }
    if (value > 100) {
      return 100;
    }
    return value.round();
  }

  /// Fraction in the 0.0..1.0 range.
  static double fraction(int actual, int goal) {
    final value = percent(actual, goal) / 100.0;
    if (value < 0) {
      return 0;
    }
    if (value > 1) {
      return 1;
    }
    return value;
  }

  /// True when the daily goal has been met or exceeded.
  static bool isReached(int actual, int goal) => goal > 0 && actual >= goal;

  /// Nicely formatted label such as `87.5%` (never negative).
  static String formatPercent(int actual, int goal) =>
      '${percent(actual, goal).toStringAsFixed(1)}%';
}
