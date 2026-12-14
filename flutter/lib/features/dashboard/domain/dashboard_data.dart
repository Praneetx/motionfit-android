import '../../workouts/domain/workout.dart';

/// Everything the dashboard needs for one day, loaded in a single call.
class DashboardData {
  const DashboardData({
    required this.dateIso,
    required this.steps,
    required this.workoutCount,
    required this.workoutMinutes,
    required this.stepGoal,
    required this.workoutMinutesGoal,
    this.recentWorkouts = const [],
  });

  final String dateIso;
  final int steps;
  final int workoutCount;
  final int workoutMinutes;
  final int stepGoal;
  final int workoutMinutesGoal;
  final List<Workout> recentWorkouts;
}
