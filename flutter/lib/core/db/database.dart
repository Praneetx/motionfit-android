import 'package:drift/drift.dart';

import '../../features/goals/data/fitness_goal_dao.dart';
import '../../features/running/data/running_session_dao.dart';
import '../../features/settings/data/app_settings_dao.dart';
import '../../features/steps/data/daily_steps_dao.dart';
import '../../features/workouts/data/workout_dao.dart';
import '../utils/date_utils.dart';
import 'db_constants.dart';
import 'tables.dart';

part 'database.g.dart';

/// Owner of `fitness_tracker.db`, schema version 3 (identical to Room v3).
@DriftDatabase(
  tables: [
    DailyStepsTable,
    WorkoutsTable,
    FitnessGoalsTable,
    AppSettingsTable,
    RunningSessionsTable,
  ],
  daos: [
    DailyStepsDao,
    WorkoutDao,
    FitnessGoalDao,
    AppSettingsDao,
    RunningSessionDao,
  ],
)
class MotionfitDatabase extends _$MotionfitDatabase {
  MotionfitDatabase(super.executor);

  /// Test helper: an in-memory database with the production schema.
  MotionfitDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => DatabaseContract.databaseVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _installRoomCompatibility();
      await _seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      // Only version 3 existed before the Flutter migration. Native v1/v2
      // files were already upgraded to v3 by Room before this app could open
      // them; future schema changes must add an explicit drift migration here.
      throw StateError(
        'Unsupported database upgrade from $from to $to. '
        'This build only opens schema version ${DatabaseContract.databaseVersion}.',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = OFF');
    },
  );

  Future<void> _installRoomCompatibility() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS room_master_table '
      '(id INTEGER PRIMARY KEY, identity_hash TEXT)',
    );
    await customStatement(
      'INSERT OR REPLACE INTO room_master_table (id, identity_hash) '
      "VALUES (42, '${DatabaseContract.roomMasterTableIdentityHash}')",
    );
  }

  Future<void> _seedDefaults() async {
    await customStatement(
      'INSERT OR IGNORE INTO fitness_goals '
      '(id, daily_step_goal, daily_workout_minutes_goal, updated_at) '
      'VALUES (1, ?, ?, ?)',
      [
        DatabaseContract.defaultStepGoal,
        DatabaseContract.defaultWorkoutMinutesGoal,
        DateUtils.nowTimestamp(),
      ],
    );
    final defaults = <String, String>{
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
    };
    for (final entry in defaults.entries) {
      await customStatement(
        'INSERT OR IGNORE INTO app_settings (setting_key, setting_value) '
        'VALUES (?, ?)',
        [entry.key, entry.value],
      );
    }
  }
}
