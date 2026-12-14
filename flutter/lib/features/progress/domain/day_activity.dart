/// Immutable snapshot of one calendar day's activity.
class DayActivity {
  const DayActivity({
    required this.dateIso,
    this.steps = 0,
    this.workoutMinutes = 0,
    this.workoutCount = 0,
  });

  final String dateIso;
  final int steps;
  final int workoutMinutes;
  final int workoutCount;
}
