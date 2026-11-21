package io.github.praneetx.motionfit.repositories

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log

import io.github.praneetx.motionfit.database.DatabaseContract
import io.github.praneetx.motionfit.database.FitnessDatabaseHelper
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

/**
 * Read/write access to the single-row `fitness_goals` table (id = 1).
 */
class GoalRepository(context: Context) {

    private val helper: FitnessDatabaseHelper = FitnessDatabaseHelper.getInstance(context)

    /** Returns the current goal, falling back to the defaults if it is missing. */
    fun getGoal(): FitnessGoal {
        try {
            val db = helper.getReadableDatabase()
            val cursor = db.query(
                DatabaseContract.TABLE_FITNESS_GOALS,
                arrayOf(
                    DatabaseContract.COL_G_ID,
                    DatabaseContract.COL_G_STEP_GOAL,
                    DatabaseContract.COL_G_MINUTES_GOAL,
                    DatabaseContract.COL_G_UPDATED_AT,
                ),
                DatabaseContract.COL_G_ID + " = ?",
                arrayOf("1"),
                null,
                null,
                null,
            )
            cursor.use {
                if (it.moveToFirst()) {
                    val goal = FitnessGoal()
                    goal.id = it.getLong(0)
                    goal.dailyStepGoal = it.getInt(1)
                    goal.dailyWorkoutMinutesGoal = it.getInt(2)
                    goal.updatedAt = it.getString(3)
                    return goal
                }
            }
        } catch (e: SQLiteException) {
            Log.e(TAG, "getGoal failed", e)
        }
        // Safe fallback so the UI never has to handle a null goal.
        val fallback = FitnessGoal(
            DatabaseContract.DEFAULT_STEP_GOAL,
            DatabaseContract.DEFAULT_WORKOUT_MINUTES_GOAL,
        )
        fallback.id = 1
        return fallback
    }

    /** Saves new goal values, rejecting zero or negative targets. */
    fun saveGoal(dailyStepGoal: Int, dailyWorkoutMinutesGoal: Int): OperationResult {
        if (dailyStepGoal <= 0) {
            return OperationResult.error("Daily step goal must be greater than zero.")
        }
        if (dailyWorkoutMinutesGoal <= 0) {
            return OperationResult.error("Daily workout goal must be greater than zero.")
        }
        return try {
            val db = helper.getWritableDatabase()
            val values = ContentValues()
            values.put(DatabaseContract.COL_G_STEP_GOAL, dailyStepGoal)
            values.put(DatabaseContract.COL_G_MINUTES_GOAL, dailyWorkoutMinutesGoal)
            values.put(DatabaseContract.COL_G_UPDATED_AT, DateUtils.nowTimestamp())

            val rowsUpdated = db.update(
                DatabaseContract.TABLE_FITNESS_GOALS,
                values,
                DatabaseContract.COL_G_ID + " = ?",
                arrayOf("1"),
            )
            if (rowsUpdated == 0) {
                values.put(DatabaseContract.COL_G_ID, 1)
                db.insertWithOnConflict(
                    DatabaseContract.TABLE_FITNESS_GOALS,
                    null,
                    values,
                    SQLiteDatabase.CONFLICT_REPLACE,
                )
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "saveGoal failed", e)
            OperationResult.error("Could not save the goals. Please try again.")
        }
    }

    /** Restores the default goal values (used by "clear all data"). */
    fun resetToDefaults(): OperationResult =
        saveGoal(DatabaseContract.DEFAULT_STEP_GOAL, DatabaseContract.DEFAULT_WORKOUT_MINUTES_GOAL)

    private companion object {
        private const val TAG = "GoalRepository"
    }
}
