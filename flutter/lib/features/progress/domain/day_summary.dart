/// Aggregated activity for one calendar day.
class DaySummary {
  const DaySummary({
    this.dateIso,
    this.steps = 0,
    this.workoutCount = 0,
    this.workoutMinutes = 0,
  });

  final String? dateIso;
  final int steps;
  final int workoutCount;
  final int workoutMinutes;
}
