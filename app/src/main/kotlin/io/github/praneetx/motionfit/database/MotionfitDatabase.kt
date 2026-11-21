package io.github.praneetx.motionfit.database

import android.content.Context

import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase

import io.github.praneetx.motionfit.utils.DateUtils

/**
 * Room owner of `fitness_tracker.db`.
 *
 * The app upgraded straight from the hand-written version-2 schema, so the
 * 2 -> 3 migration rebuilds every table without the CHECK constraints Room
 * cannot express. Column names, nullability, defaults, indexes and row data are
 * preserved; validation stays in the repositories.
 *
 * Queries still run synchronously in this phase; [allowMainThreadQueries] keeps
 * the existing call sites working until the ViewModel/coroutine migration.
 */
@Database(
    entities = [
        DailyStepsEntity::class,
        WorkoutEntity::class,
        FitnessGoalEntity::class,
        AppSettingEntity::class,
        RunningSessionEntity::class,
    ],
    version = MotionfitDatabase.DATABASE_VERSION,
    exportSchema = true,
)
abstract class MotionfitDatabase : RoomDatabase() {

    abstract fun dailyStepsDao(): DailyStepsDao

    abstract fun workoutDao(): WorkoutDao

    abstract fun fitnessGoalDao(): FitnessGoalDao

    abstract fun appSettingsDao(): AppSettingsDao

    abstract fun runningSessionDao(): RunningSessionDao

    companion object {
        const val DATABASE_VERSION = 3
        const val DATABASE_NAME = DatabaseContract.DATABASE_NAME

        @Volatile
        private var instance: MotionfitDatabase? = null

        @JvmStatic
        fun getInstance(context: Context): MotionfitDatabase =
            instance ?: synchronized(this) {
                instance ?: build(context.applicationContext).also { instance = it }
            }

        /** Builds a database for an explicit file; used by migration tests. */
        @JvmStatic
        fun build(context: Context): MotionfitDatabase =
            Room.databaseBuilder(context.applicationContext, MotionfitDatabase::class.java, DATABASE_NAME)
                .addMigrations(MotionfitMigrations.MIGRATION_2_3)
                .allowMainThreadQueries()
                .addCallback(DefaultDataCallback)
                .build()

        /** Opens a test-only database file through the production schema path. */
        @JvmStatic
        fun openForTest(context: Context, databaseName: String): MotionfitDatabase =
            Room.databaseBuilder(context.applicationContext, MotionfitDatabase::class.java, databaseName)
                .addMigrations(MotionfitMigrations.MIGRATION_2_3)
                .allowMainThreadQueries()
                .addCallback(DefaultDataCallback)
                .build()

        private val DefaultDataCallback = object : RoomDatabase.Callback() {
            override fun onCreate(db: SupportSQLiteDatabase) {
                super.onCreate(db)
                db.execSQL(
                    "INSERT OR IGNORE INTO " + DatabaseContract.TABLE_FITNESS_GOALS +
                        " (" + DatabaseContract.COL_G_ID + ", " + DatabaseContract.COL_G_STEP_GOAL +
                        ", " + DatabaseContract.COL_G_MINUTES_GOAL + ", " + DatabaseContract.COL_G_UPDATED_AT +
                        ") VALUES (1, ?, ?, ?)",
                    arrayOf(
                        DatabaseContract.DEFAULT_STEP_GOAL,
                        DatabaseContract.DEFAULT_WORKOUT_MINUTES_GOAL,
                        DateUtils.nowTimestamp(),
                    ),
                )
                seedSetting(db, DatabaseContract.SETTING_REMINDER_ENABLED,
                    DatabaseContract.DEFAULT_REMINDER_ENABLED.toString())
                seedSetting(db, DatabaseContract.SETTING_REMINDER_HOUR,
                    DatabaseContract.DEFAULT_REMINDER_HOUR.toString())
                seedSetting(db, DatabaseContract.SETTING_REMINDER_MINUTE,
                    DatabaseContract.DEFAULT_REMINDER_MINUTE.toString())
                seedSetting(db, DatabaseContract.SETTING_AUTO_STEPS_ENABLED,
                    DatabaseContract.DEFAULT_AUTO_STEPS_ENABLED.toString())
                seedSetting(db, DatabaseContract.SETTING_ONBOARDING_COMPLETED,
                    DatabaseContract.DEFAULT_ONBOARDING_COMPLETED.toString())
            }

            private fun seedSetting(db: SupportSQLiteDatabase, key: String, value: String) {
                db.execSQL(
                    "INSERT OR IGNORE INTO " + DatabaseContract.TABLE_APP_SETTINGS +
                        " (" + DatabaseContract.COL_S_KEY + ", " + DatabaseContract.COL_S_VALUE +
                        ") VALUES (?, ?)",
                    arrayOf(key, value),
                )
            }
        }
    }
}

/** All schema migrations applied by [MotionfitDatabase]. */
object MotionfitMigrations {

    /**
     * Version 2 -> 3: rebuild the five tables without CHECK constraints.
     *
     * SQLite cannot drop constraints, so each table is recreated with the exact
     * Room schema, populated from the old table (ids included), swapped in, and
     * its indexes recreated. Missing defaults/columns are not invented: every
     * version-2 row already satisfies the version-3 columns.
     */
    @JvmField
    val MIGRATION_2_3: Migration = object : Migration(2, 3) {
        override fun migrate(db: SupportSQLiteDatabase) {
            migrateDailySteps(db)
            migrateWorkouts(db)
            migrateFitnessGoals(db)
            migrateAppSettings(db)
            migrateRunningSessions(db)
        }
    }

    private fun migrateDailySteps(db: SupportSQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `daily_steps_new` (" +
                "`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, " +
                "`activity_date` TEXT NOT NULL, " +
                "`steps` INTEGER NOT NULL DEFAULT 0, " +
                "`source` TEXT NOT NULL DEFAULT 'manual', " +
                "`last_raw_sensor` INTEGER, " +
                "`created_at` TEXT NOT NULL, " +
                "`updated_at` TEXT NOT NULL)"
        )
        db.execSQL(
            "INSERT INTO `daily_steps_new` (`id`, `activity_date`, `steps`, `source`, " +
                "`last_raw_sensor`, `created_at`, `updated_at`) " +
                "SELECT `id`, `activity_date`, `steps`, `source`, `last_raw_sensor`, " +
                "`created_at`, `updated_at` FROM `daily_steps`"
        )
        db.execSQL("DROP TABLE `daily_steps`")
        db.execSQL("ALTER TABLE `daily_steps_new` RENAME TO `daily_steps`")
        db.execSQL(
            "CREATE UNIQUE INDEX IF NOT EXISTS `index_daily_steps_activity_date` " +
                "ON `daily_steps` (`activity_date`)"
        )
    }

    private fun migrateWorkouts(db: SupportSQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `workouts_new` (" +
                "`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, " +
                "`workout_type` TEXT NOT NULL, " +
                "`workout_date` TEXT NOT NULL, " +
                "`duration_minutes` INTEGER NOT NULL, " +
                "`duration_seconds` INTEGER, " +
                "`step_count` INTEGER, " +
                "`notes` TEXT, " +
                "`created_at` TEXT NOT NULL, " +
                "`updated_at` TEXT NOT NULL)"
        )
        db.execSQL(
            "INSERT INTO `workouts_new` (`id`, `workout_type`, `workout_date`, " +
                "`duration_minutes`, `duration_seconds`, `step_count`, `notes`, " +
                "`created_at`, `updated_at`) " +
                "SELECT `id`, `workout_type`, `workout_date`, `duration_minutes`, " +
                "`duration_seconds`, `step_count`, `notes`, `created_at`, `updated_at` " +
                "FROM `workouts`"
        )
        db.execSQL("DROP TABLE `workouts`")
        db.execSQL("ALTER TABLE `workouts_new` RENAME TO `workouts`")
        db.execSQL(
            "CREATE INDEX IF NOT EXISTS `index_workouts_workout_date` " +
                "ON `workouts` (`workout_date`)"
        )
        db.execSQL(
            "CREATE INDEX IF NOT EXISTS `index_workouts_workout_type` " +
                "ON `workouts` (`workout_type`)"
        )
    }

    private fun migrateFitnessGoals(db: SupportSQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `fitness_goals_new` (" +
                "`id` INTEGER NOT NULL, " +
                "`daily_step_goal` INTEGER NOT NULL, " +
                "`daily_workout_minutes_goal` INTEGER NOT NULL, " +
                "`updated_at` TEXT NOT NULL, " +
                "PRIMARY KEY(`id`))"
        )
        db.execSQL(
            "INSERT INTO `fitness_goals_new` (`id`, `daily_step_goal`, " +
                "`daily_workout_minutes_goal`, `updated_at`) " +
                "SELECT `id`, `daily_step_goal`, `daily_workout_minutes_goal`, `updated_at` " +
                "FROM `fitness_goals`"
        )
        db.execSQL("DROP TABLE `fitness_goals`")
        db.execSQL("ALTER TABLE `fitness_goals_new` RENAME TO `fitness_goals`")
    }

    private fun migrateAppSettings(db: SupportSQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `app_settings_new` (" +
                "`setting_key` TEXT NOT NULL, " +
                "`setting_value` TEXT, " +
                "PRIMARY KEY(`setting_key`))"
        )
        db.execSQL(
            "INSERT INTO `app_settings_new` (`setting_key`, `setting_value`) " +
                "SELECT `setting_key`, `setting_value` FROM `app_settings`"
        )
        db.execSQL("DROP TABLE `app_settings`")
        db.execSQL("ALTER TABLE `app_settings_new` RENAME TO `app_settings`")
    }

    private fun migrateRunningSessions(db: SupportSQLiteDatabase) {
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `running_sessions_new` (" +
                "`id` INTEGER NOT NULL, " +
                "`status` TEXT NOT NULL, " +
                "`started_at` TEXT NOT NULL, " +
                "`started_elapsed_ms` INTEGER NOT NULL, " +
                "`accumulated_ms` INTEGER NOT NULL DEFAULT 0, " +
                "`duration_ms` INTEGER NOT NULL DEFAULT 0, " +
                "`last_resumed_elapsed_ms` INTEGER, " +
                "`step_count` INTEGER NOT NULL DEFAULT 0, " +
                "`start_raw_steps` INTEGER, " +
                "`last_raw_steps` INTEGER, " +
                "`boot_count` INTEGER NOT NULL DEFAULT -1, " +
                "`interrupted` INTEGER NOT NULL DEFAULT 0, " +
                "`created_at` TEXT NOT NULL, " +
                "`updated_at` TEXT NOT NULL, " +
                "PRIMARY KEY(`id`))"
        )
        db.execSQL(
            "INSERT INTO `running_sessions_new` (`id`, `status`, `started_at`, " +
                "`started_elapsed_ms`, `accumulated_ms`, `duration_ms`, " +
                "`last_resumed_elapsed_ms`, `step_count`, `start_raw_steps`, " +
                "`last_raw_steps`, `boot_count`, `interrupted`, `created_at`, `updated_at`) " +
                "SELECT `id`, `status`, `started_at`, `started_elapsed_ms`, " +
                "`accumulated_ms`, `duration_ms`, `last_resumed_elapsed_ms`, " +
                "`step_count`, `start_raw_steps`, `last_raw_steps`, `boot_count`, " +
                "`interrupted`, `created_at`, `updated_at` FROM `running_sessions`"
        )
        db.execSQL("DROP TABLE `running_sessions`")
        db.execSQL("ALTER TABLE `running_sessions_new` RENAME TO `running_sessions`")
    }
}
