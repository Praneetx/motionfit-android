import 'day_activity.dart';

/// Aggregation logic for the daily / weekly / monthly progress screens.
class ActivitySummaryCalculator {
  const ActivitySummaryCalculator._();

  /// Returns exactly one entry per date in [dates] (same order), using the
  /// recorded activity when available and a zero-filled day otherwise.
  static List<DayActivity> zeroFill(
    List<String> dates,
    List<DayActivity> recorded,
  ) {
    final byDate = <String, DayActivity>{
      for (final day in recorded) day.dateIso: day,
    };
    return [
      for (final date in dates) byDate[date] ?? DayActivity(dateIso: date),
    ];
  }

  static int totalSteps(List<DayActivity> days) =>
      days.fold(0, (sum, day) => sum + day.steps);

  static int totalMinutes(List<DayActivity> days) =>
      days.fold(0, (sum, day) => sum + day.workoutMinutes);

  static int totalWorkouts(List<DayActivity> days) =>
      days.fold(0, (sum, day) => sum + day.workoutCount);

  static int averageSteps(List<DayActivity> days) => days.isEmpty
      ? 0
      : (totalSteps(days) / days.length).round();

  static int averageMinutes(List<DayActivity> days) => days.isEmpty
      ? 0
      : (totalMinutes(days) / days.length).round();

  /// Day with the highest step count; ties keep the earliest date.
  static DayActivity? bestStepDay(List<DayActivity> days) {
    if (days.isEmpty) {
      return null;
    }
    var best = days.first;
    for (final day in days.skip(1)) {
      if (day.steps > best.steps) {
        best = day;
      }
    }
    return best;
  }

  /// Number of days that had either steps or at least one workout.
  static int activeDays(List<DayActivity> days) =>
      days.where((day) => day.steps > 0 || day.workoutCount > 0).length;
}
