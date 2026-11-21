package io.github.praneetx.motionfit.repositories

import android.content.Context
import android.database.sqlite.SQLiteException
import android.util.Log

import dagger.hilt.android.qualifiers.ApplicationContext

import io.github.praneetx.motionfit.database.DatabaseContract
import io.github.praneetx.motionfit.database.FitnessGoalDao
import io.github.praneetx.motionfit.database.FitnessGoalEntity
import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.database.toModel
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

import javax.inject.Inject
import javax.inject.Singleton

/**
 * Read/write access to the single-row `fitness_goals` table (id = 1).
 */
@Singleton
class GoalRepository @Inject constructor(
    @ApplicationContext context: Context,
    private val goalDao: FitnessGoalDao,
) {

    /** Source-compatible constructor for tests and legacy call sites. */
    constructor(context: Context) : this(
        context.applicationContext,
        MotionfitDatabase.getInstance(context).fitnessGoalDao(),
    )

    /** Returns the current goal, falling back to the defaults if it is missing. */
    fun getGoal(): FitnessGoal {
        try {
            goalDao.get()?.let { return it.toModel() }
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
            goalDao.upsert(
                FitnessGoalEntity(
                    id = 1,
                    dailyStepGoal = dailyStepGoal,
                    dailyWorkoutMinutesGoal = dailyWorkoutMinutesGoal,
                    updatedAt = DateUtils.nowTimestamp(),
                )
            )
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
