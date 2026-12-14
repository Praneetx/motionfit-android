import '../../../core/db/database.dart';
import '../../../core/db/db_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';

/// Implements the destructive "clear all data" action.
///
/// Documented reset policy: all step records, workouts and any in-progress run
/// are deleted, the fitness goals are restored to their defaults (8000 steps /
/// 30 minutes), reminder preferences are reset to "disabled at 18:00", and the
/// auto-tracking/onboarding settings return to their opt-in defaults.
/// Everything happens inside a single transaction so a failure cannot leave a
/// half-cleared database.
class DataResetRepository {
  DataResetRepository(this._database);

  final MotionfitDatabase _database;

  Future<OperationResult> clearAllData() async {
    try {
      await _database.transaction(() async {
        await _database.runningSessionDao.deleteAll();
        await _database.dailyStepsDao.deleteAll();
        await _database.workoutDao.deleteAll();
        await _resetGoal();
        await _resetSettings();
      });
      return OperationResult.ok();
    } catch (_) {
      return OperationResult.error(
        'Could not clear the local data. Please try again.',
      );
    }
  }

  Future<void> _resetGoal() async {
    await _database.fitnessGoalDao.upsert(
      dailyStepGoal: DatabaseContract.defaultStepGoal,
      dailyWorkoutMinutesGoal: DatabaseContract.defaultWorkoutMinutesGoal,
      updatedAt: DateUtils.nowTimestamp(),
    );
  }

  Future<void> _resetSettings() async {
    await _database.appSettingsDao.upsertAll({
      DatabaseContract.settingReminderEnabled: DatabaseContract
          .defaultReminderEnabled
          .toString(),
      DatabaseContract.settingReminderHour: DatabaseContract.defaultReminderHour
          .toString(),
      DatabaseContract.settingReminderMinute: DatabaseContract
          .defaultReminderMinute
          .toString(),
      DatabaseContract.settingAutoStepsEnabled: DatabaseContract
          .defaultAutoStepsEnabled
          .toString(),
      DatabaseContract.settingOnboardingCompleted: DatabaseContract
          .defaultOnboardingCompleted
          .toString(),
    });
  }
}
