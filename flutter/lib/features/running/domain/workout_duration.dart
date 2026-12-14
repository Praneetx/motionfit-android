/// Pure conversion rules for exact Running durations.
class WorkoutDuration {
  const WorkoutDuration._();

  /// Exact stored seconds, rounded to the nearest second with a 1s minimum.
  static int seconds(int durationMs) {
    if (durationMs <= 0) {
      return 1;
    }
    final rounded = (durationMs / 1000.0).round();
    return rounded < 1 ? 1 : rounded;
  }

  /// Whole minutes rounded up, with a 1-minute minimum.
  static int minutes(int durationSeconds) {
    if (durationSeconds <= 0) {
      return 1;
    }
    const intMax = 0x7fffffff;
    final minutes = (durationSeconds + 59) ~/ 60;
    return minutes > intMax ? intMax : minutes;
  }
}
