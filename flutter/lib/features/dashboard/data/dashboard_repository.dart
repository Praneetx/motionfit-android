import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import '../../goals/data/goal_repository.dart';
import '../../progress/data/summary_repository.dart';
import '../../workouts/data/workout_repository.dart';
import '../domain/dashboard_data.dart';

/// Collects everything the dashboard needs from the other repositories.
/// The result wrapper lets the UI tell a failed read apart from a real day
/// with zero steps and no workouts.
class DashboardRepository {
  DashboardRepository(
    this._summaryRepository,
    this._goalRepository,
    this._workoutRepository,
  );

  final SummaryRepository _summaryRepository;
  final GoalRepository _goalRepository;
  final WorkoutRepository _workoutRepository;

  static const int _recentWorkoutLimit = 5;

  /// Loads the dashboard for one date.
  Future<LoadResult<DashboardData>> loadResult(String? dateIso) async {
    if (!DateUtils.isValidIsoDate(dateIso)) {
      return LoadResult.error('The selected date is not valid.');
    }
    final date = dateIso!;
    try {
      final day = await _summaryRepository.loadDaySummary(date);
      final goal = await _goalRepository.getGoal();
      final recentWorkouts = await _workoutRepository.loadWorkouts(
        null,
        null,
        _recentWorkoutLimit,
      );
      return LoadResult.success(
        DashboardData(
          dateIso: date,
          steps: day.steps,
          workoutCount: day.workoutCount,
          workoutMinutes: day.workoutMinutes,
          stepGoal: goal.dailyStepGoal,
          workoutMinutesGoal: goal.dailyWorkoutMinutesGoal,
          recentWorkouts: recentWorkouts,
        ),
      );
    } catch (_) {
      return LoadResult.error(
        'Could not load your activity data. Please try again.',
      );
    }
  }

  /// Legacy wrapper: loads the dashboard for one date, or `null` if it failed.
  Future<DashboardData?> load(String? dateIso) async {
    final result = await loadResult(dateIso);
    return result.isSuccess ? result.data : null;
  }
}
