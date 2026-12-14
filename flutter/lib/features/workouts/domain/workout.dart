/// One workout record. Workouts store duration only - no distance or calories.
class Workout {
  const Workout({
    this.workoutType,
    this.workoutDate,
    this.durationMinutes = 0,
    this.notes,
    this.id = 0,
    this.durationSeconds,
    this.stepCount,
    this.createdAt,
    this.updatedAt,
  });

  final String? workoutType;
  final String? workoutDate;
  final int durationMinutes;
  final String? notes;
  final int id;

  /// Exact duration in seconds for a Running-mode workout, or `null` for
  /// manual and migrated workouts.
  final int? durationSeconds;

  /// Recorded steps for a Running-mode workout, or `null` when unavailable.
  final int? stepCount;
  final String? createdAt;
  final String? updatedAt;

  /// The workout categories offered by the app.
  static const List<String> types = [
    'Walking',
    'Running',
    'Yoga',
    'Strength Training',
    'Stretching',
    'Cycling',
    'Other',
  ];
}
