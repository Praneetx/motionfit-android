package io.github.praneetx.motionfit.repositories

import android.content.Context
import android.database.sqlite.SQLiteException
import android.util.Log

import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.database.WorkoutDao
import io.github.praneetx.motionfit.database.toEntity
import io.github.praneetx.motionfit.database.toModel
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.LoadResult
import io.github.praneetx.motionfit.utils.OperationResult

import javax.inject.Inject
import javax.inject.Singleton

/**
 * Read/write access to the `workouts` table.
 *
 * Filters are always passed as bound parameters (`?`) so user input can never
 * be concatenated into SQL.
 */
@Singleton
open class WorkoutRepository @Inject constructor(
    private val workoutDao: WorkoutDao,
) {

    /** Source-compatible constructor for tests and legacy call sites. */
    constructor(context: Context) : this(
        MotionfitDatabase.getInstance(context).workoutDao(),
    )

    /** Inserts a new workout after validating its fields. */
    fun insert(workout: Workout?): OperationResult {
        validate(workout)?.let { return OperationResult.error(it) }
        val validWorkout = workout!!
        return try {
            val now = DateUtils.nowTimestamp()
            val id = workoutDao.insert(validWorkout.toEntity(createdAt = now, updatedAt = now))
            if (id <= 0L) {
                return OperationResult.error("Could not save the workout. Please try again.")
            }
            validWorkout.id = id
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "insert failed", e)
            OperationResult.error("Could not save the workout. Please try again.")
        }
    }

    /** Updates an existing workout (matched by its id). */
    fun update(workout: Workout?): OperationResult {
        if (workout == null || workout.id <= 0) {
            return OperationResult.error("This workout could not be found.")
        }
        validate(workout)?.let { return OperationResult.error(it) }
        return try {
            val rows = workoutDao.update(
                id = workout.id,
                workoutType = workout.workoutType!!.trim(),
                workoutDate = workout.workoutDate!!,
                durationMinutes = workout.durationMinutes,
                durationSeconds = workout.durationSeconds,
                stepCount = workout.stepCount,
                notes = workout.notes?.trim()?.takeIf { it.isNotEmpty() },
                updatedAt = DateUtils.nowTimestamp(),
            )
            if (rows == 0) {
                return OperationResult.error("This workout could not be found.")
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "update failed", e)
            OperationResult.error("Could not update the workout. Please try again.")
        }
    }

    fun delete(workoutId: Long): OperationResult {
        return try {
            val rows = workoutDao.deleteById(workoutId)
            if (rows == 0) {
                return OperationResult.error("This workout could not be found.")
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "delete failed", e)
            OperationResult.error("Could not delete the workout. Please try again.")
        }
    }

    fun deleteAll(): OperationResult {
        return try {
            workoutDao.deleteAll()
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "deleteAll failed", e)
            OperationResult.error("Could not delete workout records.")
        }
    }

    fun getById(workoutId: Long): Workout? {
        try {
            return workoutDao.getById(workoutId)?.toModel()
        } catch (e: SQLiteException) {
            Log.e(TAG, "getById failed", e)
        }
        return null
    }

    /**
     * Returns workouts newest first, optionally filtered.
     *
     * @param typeFilter optional exact workout type (null/blank = all types)
     * @param dateFilter optional exact date in `YYYY-MM-DD` (null/blank = all dates)
     * @param limit      maximum rows to return (0 or less = no limit)
     */
    fun getWorkouts(typeFilter: String?, dateFilter: String?, limit: Int): List<Workout> {
        return try {
            loadWorkouts(typeFilter, dateFilter, limit)
        } catch (e: SQLiteException) {
            Log.e(TAG, "getWorkouts failed", e)
            ArrayList()
        }
    }

    /**
     * Strict, screen-facing variant for distinguishing a failed read from a
     * real empty list. The legacy [getWorkouts] method above keeps its
     * best-effort behaviour.
     */
    fun loadWorkoutsResult(
        typeFilter: String?,
        dateFilter: String?,
        limit: Int,
    ): LoadResult<List<Workout>> {
        return try {
            LoadResult.success(loadWorkouts(typeFilter, dateFilter, limit))
        } catch (e: SQLiteException) {
            Log.e(TAG, "loadWorkoutsResult failed", e)
            LoadResult.error("Could not load workouts. Please try again.")
        }
    }

    /**
     * Strict variant for screens that must tell a failed read apart from a real
     * empty list. Kept open and public so tests can substitute a failing read
     * while the public read methods keep their best-effort behaviour.
     */
    open fun loadWorkouts(typeFilter: String?, dateFilter: String?, limit: Int): List<Workout> {
        val type = typeFilter?.trim()?.takeIf { it.isNotEmpty() }
        val date = dateFilter?.trim()?.takeIf { it.isNotEmpty() }
        return workoutDao.query(type, date, limit).map { it.toModel() }
    }

    fun getAll(): List<Workout> = getWorkouts(null, null, 0)

    fun getForDate(dateIso: String?): List<Workout> = getWorkouts(null, dateIso, 0)

    fun getRecent(limit: Int): List<Workout> = getWorkouts(null, null, limit)

    private companion object {
        private const val TAG = "WorkoutRepository"

        private fun validate(workout: Workout?): String? {
            if (workout == null) {
                return "The workout details are missing."
            }
            if (workout.workoutType.isNullOrBlank()) {
                return "Please choose a workout type."
            }
            if (!DateUtils.isValidIsoDate(workout.workoutDate)) {
                return "Please choose a valid workout date."
            }
            if (workout.durationMinutes <= 0) {
                return "Duration must be a positive number of minutes."
            }
            if (workout.durationSeconds != null && workout.durationSeconds!! <= 0) {
                return "Exact duration must be a positive number of seconds."
            }
            if (workout.stepCount != null && workout.stepCount!! < 0) {
                return "Step count cannot be negative."
            }
            return null
        }
    }
}
