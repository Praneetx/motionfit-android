package io.github.praneetx.motionfit.database

/**
 * One single place that defines the SQLite table names, column names and SQL
 * statements. Keeping all SQL text here makes the database schema easy to read,
 * document and change (see docs/database.md).
 */
object DatabaseContract {

    const val DATABASE_NAME = "fitness_tracker.db"
    const val DATABASE_VERSION = 2

    // ------------------------------------------------------------------
    // daily_steps : exactly one consolidated step total per calendar date
    // ------------------------------------------------------------------
    const val TABLE_DAILY_STEPS = "daily_steps"
    const val COL_DS_ID = "id"
    const val COL_DS_DATE = "activity_date"
    const val COL_DS_STEPS = "steps"
    const val COL_DS_SOURCE = "source"
    const val COL_DS_LAST_RAW_SENSOR = "last_raw_sensor"
    const val COL_DS_CREATED_AT = "created_at"
    const val COL_DS_UPDATED_AT = "updated_at"

    const val SQL_CREATE_DAILY_STEPS =
        "CREATE TABLE IF NOT EXISTS " + TABLE_DAILY_STEPS + " (" +
            COL_DS_ID + " INTEGER PRIMARY KEY AUTOINCREMENT, " +
            // UNIQUE guarantees only one row per date, no matter what code runs.
            COL_DS_DATE + " TEXT NOT NULL UNIQUE, " +
            // CHECK rejects negative step totals at the database level.
            COL_DS_STEPS + " INTEGER NOT NULL DEFAULT 0 CHECK (" + COL_DS_STEPS + " >= 0), " +
            COL_DS_SOURCE + " TEXT NOT NULL DEFAULT 'manual', " +
            // Nullable: NULL means manual-only or a migrated row with no sensor reading.
            COL_DS_LAST_RAW_SENSOR + " INTEGER, " +
            COL_DS_CREATED_AT + " TEXT NOT NULL, " +
            COL_DS_UPDATED_AT + " TEXT NOT NULL" +
            ");"

    // ------------------------------------------------------------------
    // workouts : individual workout records
    // ------------------------------------------------------------------
    const val TABLE_WORKOUTS = "workouts"
    const val COL_W_ID = "id"
    const val COL_W_TYPE = "workout_type"
    const val COL_W_DATE = "workout_date"
    const val COL_W_DURATION = "duration_minutes"
    const val COL_W_DURATION_SECONDS = "duration_seconds"
    const val COL_W_STEP_COUNT = "step_count"
    const val COL_W_NOTES = "notes"
    const val COL_W_CREATED_AT = "created_at"
    const val COL_W_UPDATED_AT = "updated_at"

    const val SQL_CREATE_WORKOUTS =
        "CREATE TABLE IF NOT EXISTS " + TABLE_WORKOUTS + " (" +
            COL_W_ID + " INTEGER PRIMARY KEY AUTOINCREMENT, " +
            COL_W_TYPE + " TEXT NOT NULL, " +
            COL_W_DATE + " TEXT NOT NULL, " +
            // Duration must always be strictly positive.
            COL_W_DURATION + " INTEGER NOT NULL CHECK (" + COL_W_DURATION + " > 0), " +
            // Running-only exact values; NULL for manual and migrated workouts.
            COL_W_DURATION_SECONDS + " INTEGER, " +
            COL_W_STEP_COUNT + " INTEGER, " +
            COL_W_NOTES + " TEXT, " +
            COL_W_CREATED_AT + " TEXT NOT NULL, " +
            COL_W_UPDATED_AT + " TEXT NOT NULL" +
            ");"

    // ------------------------------------------------------------------
    // fitness_goals : exactly one active goal row (id = 1)
    // ------------------------------------------------------------------
    const val TABLE_FITNESS_GOALS = "fitness_goals"
    const val COL_G_ID = "id"
    const val COL_G_STEP_GOAL = "daily_step_goal"
    const val COL_G_MINUTES_GOAL = "daily_workout_minutes_goal"
    const val COL_G_UPDATED_AT = "updated_at"

    const val SQL_CREATE_FITNESS_GOALS =
        "CREATE TABLE IF NOT EXISTS " + TABLE_FITNESS_GOALS + " (" +
            // CHECK (id = 1) enforces a single goal record for the MVP.
            COL_G_ID + " INTEGER PRIMARY KEY CHECK (" + COL_G_ID + " = 1), " +
            COL_G_STEP_GOAL + " INTEGER NOT NULL CHECK (" + COL_G_STEP_GOAL + " > 0), " +
            COL_G_MINUTES_GOAL + " INTEGER NOT NULL CHECK (" + COL_G_MINUTES_GOAL + " > 0), " +
            COL_G_UPDATED_AT + " TEXT NOT NULL" +
            ");"

    // ------------------------------------------------------------------
    // app_settings : small key/value store (reminder preferences, auto ...)
    // ------------------------------------------------------------------
    const val TABLE_APP_SETTINGS = "app_settings"
    const val COL_S_KEY = "setting_key"
    const val COL_S_VALUE = "setting_value"

    const val SQL_CREATE_APP_SETTINGS =
        "CREATE TABLE IF NOT EXISTS " + TABLE_APP_SETTINGS + " (" +
            COL_S_KEY + " TEXT PRIMARY KEY, " +
            COL_S_VALUE + " TEXT" +
            ");"

    // ------------------------------------------------------------------
    // running_sessions : at most one in-progress Running session (id = 1)
    // ------------------------------------------------------------------
    const val TABLE_RUNNING_SESSIONS = "running_sessions"
    const val COL_RS_ID = "id"
    const val COL_RS_STATUS = "status"
    const val COL_RS_STARTED_AT = "started_at"
    const val COL_RS_STARTED_ELAPSED_MS = "started_elapsed_ms"
    const val COL_RS_ACCUMULATED_MS = "accumulated_ms"
    const val COL_RS_DURATION_MS = "duration_ms"
    const val COL_RS_LAST_RESUMED_ELAPSED_MS = "last_resumed_elapsed_ms"
    const val COL_RS_STEP_COUNT = "step_count"
    const val COL_RS_START_RAW_STEPS = "start_raw_steps"
    const val COL_RS_LAST_RAW_STEPS = "last_raw_steps"
    const val COL_RS_BOOT_COUNT = "boot_count"
    const val COL_RS_INTERRUPTED = "interrupted"
    const val COL_RS_CREATED_AT = "created_at"
    const val COL_RS_UPDATED_AT = "updated_at"

    const val SQL_CREATE_RUNNING_SESSIONS =
        "CREATE TABLE IF NOT EXISTS " + TABLE_RUNNING_SESSIONS + " (" +
            COL_RS_ID + " INTEGER PRIMARY KEY CHECK (" + COL_RS_ID + " = 1), " +
            COL_RS_STATUS + " TEXT NOT NULL CHECK (" + COL_RS_STATUS + " IN ('active', 'paused')), " +
            COL_RS_STARTED_AT + " TEXT NOT NULL, " +
            COL_RS_STARTED_ELAPSED_MS + " INTEGER NOT NULL, " +
            COL_RS_ACCUMULATED_MS + " INTEGER NOT NULL DEFAULT 0 CHECK (" + COL_RS_ACCUMULATED_MS + " >= 0), " +
            COL_RS_DURATION_MS + " INTEGER NOT NULL DEFAULT 0 CHECK (" + COL_RS_DURATION_MS + " >= 0), " +
            COL_RS_LAST_RESUMED_ELAPSED_MS + " INTEGER, " +
            COL_RS_STEP_COUNT + " INTEGER NOT NULL DEFAULT 0 CHECK (" + COL_RS_STEP_COUNT + " >= 0), " +
            COL_RS_START_RAW_STEPS + " INTEGER, " +
            COL_RS_LAST_RAW_STEPS + " INTEGER, " +
            COL_RS_BOOT_COUNT + " INTEGER NOT NULL DEFAULT -1, " +
            COL_RS_INTERRUPTED + " INTEGER NOT NULL DEFAULT 0 CHECK (" + COL_RS_INTERRUPTED + " IN (0, 1)), " +
            COL_RS_CREATED_AT + " TEXT NOT NULL, " +
            COL_RS_UPDATED_AT + " TEXT NOT NULL" +
            ");"

    // ------------------------------------------------------------------
    // Indexes to keep date-range summary queries fast.
    // ------------------------------------------------------------------
    const val SQL_INDEX_WORKOUT_DATE =
        "CREATE INDEX IF NOT EXISTS idx_workouts_date ON " + TABLE_WORKOUTS +
            " (" + COL_W_DATE + ");"

    const val SQL_INDEX_WORKOUT_TYPE =
        "CREATE INDEX IF NOT EXISTS idx_workouts_type ON " + TABLE_WORKOUTS +
            " (" + COL_W_TYPE + ");"

    // ------------------------------------------------------------------
    // Settings keys and default values
    // ------------------------------------------------------------------
    const val SETTING_REMINDER_ENABLED = "reminder_enabled"
    const val SETTING_REMINDER_HOUR = "reminder_hour"
    const val SETTING_REMINDER_MINUTE = "reminder_minute"
    const val SETTING_AUTO_STEPS_ENABLED = "auto_steps_enabled"
    const val SETTING_ONBOARDING_COMPLETED = "onboarding_completed"

    const val DEFAULT_REMINDER_ENABLED = false
    const val DEFAULT_REMINDER_HOUR = 18
    const val DEFAULT_REMINDER_MINUTE = 0
    const val DEFAULT_AUTO_STEPS_ENABLED = false
    const val DEFAULT_ONBOARDING_COMPLETED = false

    // Sensible starting goals for a brand new local profile.
    const val DEFAULT_STEP_GOAL = 8000
    const val DEFAULT_WORKOUT_MINUTES_GOAL = 30
}
