import 'package:drift/drift.dart';

/// Matches Room v3 `daily_steps` exactly.
@DataClassName('DailyStepsRow')
@TableIndex(
  name: 'index_daily_steps_activity_date',
  columns: {#activityDate},
  unique: true,
)
class DailyStepsTable extends Table {
  @override
  String get tableName => 'daily_steps';

  IntColumn get id => integer().autoIncrement().named('id')();

  TextColumn get activityDate => text().named('activity_date')();

  IntColumn get steps =>
      integer().withDefault(const Constant<int>(0)).named('steps')();

  TextColumn get source =>
      text().withDefault(const Constant<String>('manual')).named('source')();

  IntColumn get lastRawSensor => integer().nullable().named('last_raw_sensor')();

  TextColumn get createdAt => text().named('created_at')();

  TextColumn get updatedAt => text().named('updated_at')();
}

/// Matches Room v3 `workouts` exactly.
@DataClassName('WorkoutRow')
@TableIndex(
  name: 'index_workouts_workout_date',
  columns: {#workoutDate},
)
@TableIndex(
  name: 'index_workouts_workout_type',
  columns: {#workoutType},
)
class WorkoutsTable extends Table {
  @override
  String get tableName => 'workouts';

  IntColumn get id => integer().autoIncrement().named('id')();

  TextColumn get workoutType => text().named('workout_type')();

  TextColumn get workoutDate => text().named('workout_date')();

  IntColumn get durationMinutes => integer().named('duration_minutes')();

  IntColumn get durationSeconds =>
      integer().nullable().named('duration_seconds')();

  IntColumn get stepCount => integer().nullable().named('step_count')();

  TextColumn get notes => text().nullable().named('notes')();

  TextColumn get createdAt => text().named('created_at')();

  TextColumn get updatedAt => text().named('updated_at')();
}

/// Matches Room v3 `fitness_goals` exactly.
@DataClassName('FitnessGoalRow')
class FitnessGoalsTable extends Table {
  @override
  String get tableName => 'fitness_goals';

  IntColumn get id => integer().named('id')();

  IntColumn get dailyStepGoal => integer().named('daily_step_goal')();

  IntColumn get dailyWorkoutMinutesGoal =>
      integer().named('daily_workout_minutes_goal')();

  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Matches Room v3 `app_settings` exactly.
@DataClassName('AppSettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get settingKey => text().named('setting_key')();

  TextColumn get settingValue => text().nullable().named('setting_value')();

  @override
  Set<Column<Object>> get primaryKey => {settingKey};
}

/// Matches Room v3 `running_sessions` exactly.
@DataClassName('RunningSessionRow')
class RunningSessionsTable extends Table {
  @override
  String get tableName => 'running_sessions';

  IntColumn get id => integer().named('id')();

  TextColumn get status => text().named('status')();

  TextColumn get startedAt => text().named('started_at')();

  IntColumn get startedElapsedMs => integer().named('started_elapsed_ms')();

  IntColumn get accumulatedMs =>
      integer().withDefault(const Constant<int>(0)).named('accumulated_ms')();

  IntColumn get durationMs =>
      integer().withDefault(const Constant<int>(0)).named('duration_ms')();

  IntColumn get lastResumedElapsedMs =>
      integer().nullable().named('last_resumed_elapsed_ms')();

  IntColumn get stepCount =>
      integer().withDefault(const Constant<int>(0)).named('step_count')();

  IntColumn get startRawSteps => integer().nullable().named('start_raw_steps')();

  IntColumn get lastRawSteps => integer().nullable().named('last_raw_steps')();

  IntColumn get bootCount =>
      integer().withDefault(const Constant<int>(-1)).named('boot_count')();

  BoolColumn get interrupted =>
      boolean().withDefault(const Constant<bool>(false)).named('interrupted')();

  TextColumn get createdAt => text().named('created_at')();

  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
