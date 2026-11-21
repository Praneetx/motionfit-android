package io.github.praneetx.motionfit.repositories

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log

import io.github.praneetx.motionfit.database.DatabaseContract
import androidx.sqlite.db.SupportSQLiteDatabase

import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

import javax.inject.Inject
import javax.inject.Singleton

/**
 * Implements the destructive "clear all data" action.
 *
 * Documented reset policy: all step records, workouts and any in-progress run
 * are deleted, the fitness goals are restored to their default values (8000
 * steps / 30 minutes), reminder preferences are reset to "disabled at 18:00",
 * and the V2 auto-tracking/onboarding settings return to their opt-in defaults.
 * Everything happens inside a single transaction so a failure cannot leave a
 * half-cleared database.
 */
@Singleton
class DataResetRepository @Inject constructor(
    private val database: MotionfitDatabase,
) {

    /** Source-compatible constructor for tests and legacy call sites. */
    constructor(context: Context) : this(MotionfitDatabase.getInstance(context))

    fun clearAllData(): OperationResult {
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                db.delete(DatabaseContract.TABLE_RUNNING_SESSIONS, null, null)
                db.delete(DatabaseContract.TABLE_DAILY_STEPS, null, null)
                db.delete(DatabaseContract.TABLE_WORKOUTS, null, null)

                resetGoal(db)
                resetSettings(db)

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "clearAllData failed", e)
            OperationResult.error("Could not clear the local data. Please try again.")
        }
    }

    private fun resetGoal(db: SupportSQLiteDatabase) {
        val goal = ContentValues()
        goal.put(DatabaseContract.COL_G_STEP_GOAL, DatabaseContract.DEFAULT_STEP_GOAL)
        goal.put(DatabaseContract.COL_G_MINUTES_GOAL, DatabaseContract.DEFAULT_WORKOUT_MINUTES_GOAL)
        goal.put(DatabaseContract.COL_G_UPDATED_AT, DateUtils.nowTimestamp())

        val rows = db.update(
            DatabaseContract.TABLE_FITNESS_GOALS,
            SQLiteDatabase.CONFLICT_NONE,
            goal,
            DatabaseContract.COL_G_ID + " = ?",
            arrayOf("1"),
        )
        if (rows == 0) {
            goal.put(DatabaseContract.COL_G_ID, 1)
            db.insert(
                DatabaseContract.TABLE_FITNESS_GOALS,
                SQLiteDatabase.CONFLICT_REPLACE,
                goal,
            )
        }
    }

    private fun resetSettings(db: SupportSQLiteDatabase) {
        putSetting(
            db,
            DatabaseContract.SETTING_REMINDER_ENABLED,
            DatabaseContract.DEFAULT_REMINDER_ENABLED.toString(),
        )
        putSetting(
            db,
            DatabaseContract.SETTING_REMINDER_HOUR,
            DatabaseContract.DEFAULT_REMINDER_HOUR.toString(),
        )
        putSetting(
            db,
            DatabaseContract.SETTING_REMINDER_MINUTE,
            DatabaseContract.DEFAULT_REMINDER_MINUTE.toString(),
        )
        putSetting(
            db,
            DatabaseContract.SETTING_AUTO_STEPS_ENABLED,
            DatabaseContract.DEFAULT_AUTO_STEPS_ENABLED.toString(),
        )
        putSetting(
            db,
            DatabaseContract.SETTING_ONBOARDING_COMPLETED,
            DatabaseContract.DEFAULT_ONBOARDING_COMPLETED.toString(),
        )
    }

    private fun putSetting(db: SupportSQLiteDatabase, key: String, value: String) {
        val values = ContentValues()
        values.put(DatabaseContract.COL_S_KEY, key)
        values.put(DatabaseContract.COL_S_VALUE, value)
        db.insert(
            DatabaseContract.TABLE_APP_SETTINGS,
            SQLiteDatabase.CONFLICT_REPLACE,
            values,
        )
    }

    private companion object {
        private const val TAG = "DataResetRepository"
    }
}
