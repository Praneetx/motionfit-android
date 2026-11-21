package io.github.praneetx.motionfit.database

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.util.Log

import io.github.praneetx.motionfit.utils.DateUtils

/**
 * Owns the SQLite database file. It creates every table on first launch, seeds
 * sensible defaults (goals + settings) and performs additive schema migrations.
 *
 * A single shared instance is used across the whole app so that we never open
 * the database file from several helpers at once.
 *
 * The three-argument constructor is a test seam: it opens a named database at an
 * explicit target version so a migration can be exercised without touching the
 * production singleton.
 */
class FitnessDatabaseHelper(
    context: Context,
    databaseName: String,
    targetVersion: Int,
) : SQLiteOpenHelper(context, databaseName, null, targetVersion) {

    override fun onCreate(db: SQLiteDatabase) {
        Log.i(TAG, "Creating database schema (version " + DatabaseContract.DATABASE_VERSION + ")")
        db.execSQL(DatabaseContract.SQL_CREATE_DAILY_STEPS)
        db.execSQL(DatabaseContract.SQL_CREATE_WORKOUTS)
        db.execSQL(DatabaseContract.SQL_CREATE_FITNESS_GOALS)
        db.execSQL(DatabaseContract.SQL_CREATE_APP_SETTINGS)
        db.execSQL(DatabaseContract.SQL_CREATE_RUNNING_SESSIONS)
        db.execSQL(DatabaseContract.SQL_INDEX_WORKOUT_DATE)
        db.execSQL(DatabaseContract.SQL_INDEX_WORKOUT_TYPE)

        // Provide sensible starting values on a brand new install.
        ensureDefaultGoal(db)
        ensureDefaultSettings(db)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        Log.i(TAG, "Upgrading database $oldVersion -> $newVersion")
        if (oldVersion < 2) {
            migrateV1ToV2(db)
        }
    }

    override fun onDowngrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // Downgrades are not supported in this educational MVP. Recreating the
        // schema is destructive, which is documented in docs/limitations.md.
        Log.w(TAG, "Downgrade $oldVersion -> $newVersion; recreating schema")
        dropAllTables(db)
        onCreate(db)
    }

    companion object {
        private const val TAG = "FitnessDatabaseHelper"

        @Volatile
        private var instance: FitnessDatabaseHelper? = null

        /** Returns the process-wide database helper (double-checked locking). */
        @JvmStatic
        fun getInstance(context: Context): FitnessDatabaseHelper =
            instance ?: synchronized(this) {
                instance ?: FitnessDatabaseHelper(
                    context.applicationContext,
                    DatabaseContract.DATABASE_NAME,
                    DatabaseContract.DATABASE_VERSION,
                ).also { instance = it }
            }

        /**
         * Additive 1 -> 2 migration. It must never call onCreate as a shortcut:
         * doing so would hide migration mistakes and make the upgrade test pass
         * for the wrong reason.
         */
        private fun migrateV1ToV2(db: SQLiteDatabase) {
            db.execSQL(
                "ALTER TABLE " + DatabaseContract.TABLE_DAILY_STEPS +
                    " ADD COLUMN " + DatabaseContract.COL_DS_LAST_RAW_SENSOR + " INTEGER"
            )
            db.execSQL(
                "ALTER TABLE " + DatabaseContract.TABLE_WORKOUTS +
                    " ADD COLUMN " + DatabaseContract.COL_W_DURATION_SECONDS + " INTEGER"
            )
            db.execSQL(
                "ALTER TABLE " + DatabaseContract.TABLE_WORKOUTS +
                    " ADD COLUMN " + DatabaseContract.COL_W_STEP_COUNT + " INTEGER"
            )
            db.execSQL(DatabaseContract.SQL_CREATE_RUNNING_SESSIONS)

            // A V1 database already has goals and reminder settings. These calls
            // only fill in missing rows, including the two new V2 settings.
            ensureDefaultGoal(db)
            ensureDefaultSettings(db)
        }

        /** Inserts the default goal row if it does not exist yet (id = 1). */
        @JvmStatic
        fun ensureDefaultGoal(db: SQLiteDatabase) {
            val values = ContentValues()
            values.put(DatabaseContract.COL_G_ID, 1)
            values.put(DatabaseContract.COL_G_STEP_GOAL, DatabaseContract.DEFAULT_STEP_GOAL)
            values.put(DatabaseContract.COL_G_MINUTES_GOAL, DatabaseContract.DEFAULT_WORKOUT_MINUTES_GOAL)
            values.put(DatabaseContract.COL_G_UPDATED_AT, DateUtils.nowTimestamp())
            db.insertWithOnConflict(
                DatabaseContract.TABLE_FITNESS_GOALS,
                null,
                values,
                SQLiteDatabase.CONFLICT_IGNORE,
            )
        }

        /** Inserts default reminder and V2 settings if they are missing. */
        @JvmStatic
        fun ensureDefaultSettings(db: SQLiteDatabase) {
            insertSettingIfMissing(
                db,
                DatabaseContract.SETTING_REMINDER_ENABLED,
                DatabaseContract.DEFAULT_REMINDER_ENABLED.toString(),
            )
            insertSettingIfMissing(
                db,
                DatabaseContract.SETTING_REMINDER_HOUR,
                DatabaseContract.DEFAULT_REMINDER_HOUR.toString(),
            )
            insertSettingIfMissing(
                db,
                DatabaseContract.SETTING_REMINDER_MINUTE,
                DatabaseContract.DEFAULT_REMINDER_MINUTE.toString(),
            )
            insertSettingIfMissing(
                db,
                DatabaseContract.SETTING_AUTO_STEPS_ENABLED,
                DatabaseContract.DEFAULT_AUTO_STEPS_ENABLED.toString(),
            )
            insertSettingIfMissing(
                db,
                DatabaseContract.SETTING_ONBOARDING_COMPLETED,
                DatabaseContract.DEFAULT_ONBOARDING_COMPLETED.toString(),
            )
        }

        private fun insertSettingIfMissing(db: SQLiteDatabase, key: String, value: String) {
            val values = ContentValues()
            values.put(DatabaseContract.COL_S_KEY, key)
            values.put(DatabaseContract.COL_S_VALUE, value)
            db.insertWithOnConflict(
                DatabaseContract.TABLE_APP_SETTINGS,
                null,
                values,
                SQLiteDatabase.CONFLICT_IGNORE,
            )
        }

        private fun dropAllTables(db: SQLiteDatabase) {
            db.execSQL("DROP TABLE IF EXISTS " + DatabaseContract.TABLE_RUNNING_SESSIONS)
            db.execSQL("DROP TABLE IF EXISTS " + DatabaseContract.TABLE_DAILY_STEPS)
            db.execSQL("DROP TABLE IF EXISTS " + DatabaseContract.TABLE_WORKOUTS)
            db.execSQL("DROP TABLE IF EXISTS " + DatabaseContract.TABLE_FITNESS_GOALS)
            db.execSQL("DROP TABLE IF EXISTS " + DatabaseContract.TABLE_APP_SETTINGS)
        }
    }
}
