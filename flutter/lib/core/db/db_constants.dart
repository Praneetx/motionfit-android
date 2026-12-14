/// SQLite table/column names and default values shared with the native schema.
class DatabaseContract {
  const DatabaseContract._();

  static const String databaseName = 'fitness_tracker.db';
  static const int databaseVersion = 3;

  static const String tableDailySteps = 'daily_steps';
  static const String colDsId = 'id';
  static const String colDsDate = 'activity_date';
  static const String colDsSteps = 'steps';
  static const String colDsSource = 'source';
  static const String colDsLastRawSensor = 'last_raw_sensor';
  static const String colDsCreatedAt = 'created_at';
  static const String colDsUpdatedAt = 'updated_at';

  static const String tableWorkouts = 'workouts';
  static const String colWId = 'id';
  static const String colWType = 'workout_type';
  static const String colWDate = 'workout_date';
  static const String colWDuration = 'duration_minutes';
  static const String colWDurationSeconds = 'duration_seconds';
  static const String colWStepCount = 'step_count';
  static const String colWNotes = 'notes';
  static const String colWCreatedAt = 'created_at';
  static const String colWUpdatedAt = 'updated_at';

  static const String tableFitnessGoals = 'fitness_goals';
  static const String colGId = 'id';
  static const String colGStepGoal = 'daily_step_goal';
  static const String colGMinutesGoal = 'daily_workout_minutes_goal';
  static const String colGUpdatedAt = 'updated_at';

  static const String tableAppSettings = 'app_settings';
  static const String colSKey = 'setting_key';
  static const String colSValue = 'setting_value';

  static const String tableRunningSessions = 'running_sessions';
  static const String colRsId = 'id';
  static const String colRsStatus = 'status';
  static const String colRsStartedAt = 'started_at';
  static const String colRsStartedElapsedMs = 'started_elapsed_ms';
  static const String colRsAccumulatedMs = 'accumulated_ms';
  static const String colRsDurationMs = 'duration_ms';
  static const String colRsLastResumedElapsedMs = 'last_resumed_elapsed_ms';
  static const String colRsStepCount = 'step_count';
  static const String colRsStartRawSteps = 'start_raw_steps';
  static const String colRsLastRawSteps = 'last_raw_steps';
  static const String colRsBootCount = 'boot_count';
  static const String colRsInterrupted = 'interrupted';
  static const String colRsCreatedAt = 'created_at';
  static const String colRsUpdatedAt = 'updated_at';

  static const String settingReminderEnabled = 'reminder_enabled';
  static const String settingReminderHour = 'reminder_hour';
  static const String settingReminderMinute = 'reminder_minute';
  static const String settingAutoStepsEnabled = 'auto_steps_enabled';
  static const String settingOnboardingCompleted = 'onboarding_completed';

  static const bool defaultReminderEnabled = false;
  static const int defaultReminderHour = 18;
  static const int defaultReminderMinute = 0;
  static const bool defaultAutoStepsEnabled = false;
  static const bool defaultOnboardingCompleted = false;

  static const int defaultStepGoal = 8000;
  static const int defaultWorkoutMinutesGoal = 30;

  static const String runningType = 'Running';
  static const String runningStatusActive = 'active';
  static const String runningStatusPaused = 'paused';

  static const String roomMasterTableIdentityHash =
      '7a04fc733095f299376a3ae782a034f5';
}
