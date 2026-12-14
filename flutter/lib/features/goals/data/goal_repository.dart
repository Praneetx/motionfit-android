import '../../../core/db/db_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import '../domain/fitness_goal.dart';
import 'fitness_goal_dao.dart';

/// Read/write access to the single-row `fitness_goals` table (id = 1).
class GoalRepository {
  GoalRepository(this._dao);

  final FitnessGoalDao _dao;

  /// Returns the current goal, falling back to the defaults if it is missing.
  Future<FitnessGoal> getGoal() async {
    try {
      final row = await _dao.get();
      if (row != null) {
        return FitnessGoal(
          dailyStepGoal: row.dailyStepGoal,
          dailyWorkoutMinutesGoal: row.dailyWorkoutMinutesGoal,
          id: row.id,
          updatedAt: row.updatedAt,
        );
      }
    } catch (_) {
      // Fall through to the safe defaults so the UI never handles a null goal.
    }
    return const FitnessGoal(
      dailyStepGoal: DatabaseContract.defaultStepGoal,
      dailyWorkoutMinutesGoal: DatabaseContract.defaultWorkoutMinutesGoal,
      id: 1,
    );
  }

  /// Saves new goal values, rejecting zero or negative targets.
  Future<OperationResult> saveGoal(
    int dailyStepGoal,
    int dailyWorkoutMinutesGoal,
  ) async {
    if (dailyStepGoal <= 0) {
      return OperationResult.error(
        'Daily step goal must be greater than zero.',
      );
    }
    if (dailyWorkoutMinutesGoal <= 0) {
      return OperationResult.error(
        'Daily workout goal must be greater than zero.',
      );
    }
    try {
      await _dao.upsert(
        dailyStepGoal: dailyStepGoal,
        dailyWorkoutMinutesGoal: dailyWorkoutMinutesGoal,
        updatedAt: DateUtils.nowTimestamp(),
      );
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not save the goals. Please try again.',
      );
    }
  }

  /// Restores the default goal values (used by "clear all data").
  Future<OperationResult> resetToDefaults() => saveGoal(
    DatabaseContract.defaultStepGoal,
    DatabaseContract.defaultWorkoutMinutesGoal,
  );
}
