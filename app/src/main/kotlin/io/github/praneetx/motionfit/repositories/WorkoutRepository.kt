package io.github.praneetx.motionfit.repositories

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log

import androidx.sqlite.db.SupportSQLiteDatabase

import io.github.praneetx.motionfit.database.DatabaseContract
import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.LoadResult
import io.github.praneetx.motionfit.utils.OperationResult

/**
 * Read/write access to the `workouts` table.
 *
 * Filters are always passed as bound parameters (`?`) so user input can never
 * be concatenated into SQL.
 */
open class WorkoutRepository(context: Context) {

    private val database: MotionfitDatabase = MotionfitDatabase.getInstance(context)

    /** Inserts a new workout after validating its fields. */
    fun insert(workout: Workout?): OperationResult {
        validate(workout)?.let { return OperationResult.error(it) }
        val validWorkout = workout!!
        return try {
            val db = database.openHelper.writableDatabase
            val now = DateUtils.nowTimestamp()
            val values = toContentValues(validWorkout)
            values.put(DatabaseContract.COL_W_CREATED_AT, now)
            values.put(DatabaseContract.COL_W_UPDATED_AT, now)
            val id = db.insert(DatabaseContract.TABLE_WORKOUTS, SQLiteDatabase.CONFLICT_ABORT, values)
            if (id == -1L) {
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
            val db = database.openHelper.writableDatabase
            val values = toContentValues(workout)
            values.put(DatabaseContract.COL_W_UPDATED_AT, DateUtils.nowTimestamp())
            val rows = db.update(
                DatabaseContract.TABLE_WORKOUTS,
                SQLiteDatabase.CONFLICT_NONE,
                values,
                DatabaseContract.COL_W_ID + " = ?",
                arrayOf(workout.id.toString()),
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
            val rows = database.openHelper.writableDatabase.delete(
                DatabaseContract.TABLE_WORKOUTS,
                DatabaseContract.COL_W_ID + " = ?",
                arrayOf(workoutId.toString()),
            )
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
            database.openHelper.writableDatabase.delete(DatabaseContract.TABLE_WORKOUTS, null, null)
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "deleteAll failed", e)
            OperationResult.error("Could not delete workout records.")
        }
    }

    fun getById(workoutId: Long): Workout? {
        try {
            val db = database.openHelper.readableDatabase
            val cursor = db.query(
                "SELECT * FROM " + DatabaseContract.TABLE_WORKOUTS +
                    " WHERE " + DatabaseContract.COL_W_ID + " = ?",
                arrayOf(workoutId.toString()),
            )
            cursor.use {
                if (it.moveToFirst()) {
                    return mapCursor(it)
                }
            }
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
        val selection = StringBuilder()
        val args = ArrayList<String>()

        if (!typeFilter.isNullOrBlank()) {
            selection.append(DatabaseContract.COL_W_TYPE).append(" = ?")
            args.add(typeFilter.trim())
        }
        if (!dateFilter.isNullOrBlank()) {
            if (selection.isNotEmpty()) {
                selection.append(" AND ")
            }
            selection.append(DatabaseContract.COL_W_DATE).append(" = ?")
            args.add(dateFilter.trim())
        }

        val orderBy = DatabaseContract.COL_W_DATE + " DESC, " + DatabaseContract.COL_W_ID + " DESC"
        val sql = StringBuilder("SELECT * FROM ")
            .append(DatabaseContract.TABLE_WORKOUTS)
        if (selection.isNotEmpty()) {
            sql.append(" WHERE ").append(selection)
        }
        sql.append(" ORDER BY ").append(orderBy)
        if (limit > 0) {
            sql.append(" LIMIT ").append(limit)
        }

        val results = ArrayList<Workout>()
        val db = database.openHelper.readableDatabase
        val cursor = db.query(
            sql.toString(),
            args.toTypedArray(),
        )
        cursor.use {
            while (it.moveToNext()) {
                results.add(mapCursor(it))
            }
        }
        return results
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

        private fun toContentValues(workout: Workout): ContentValues {
            val values = ContentValues()
            values.put(DatabaseContract.COL_W_TYPE, workout.workoutType!!.trim())
            values.put(DatabaseContract.COL_W_DATE, workout.workoutDate)
            values.put(DatabaseContract.COL_W_DURATION, workout.durationMinutes)
            if (workout.durationSeconds == null) {
                values.putNull(DatabaseContract.COL_W_DURATION_SECONDS)
            } else {
                values.put(DatabaseContract.COL_W_DURATION_SECONDS, workout.durationSeconds)
            }
            if (workout.stepCount == null) {
                values.putNull(DatabaseContract.COL_W_STEP_COUNT)
            } else {
                values.put(DatabaseContract.COL_W_STEP_COUNT, workout.stepCount)
            }
            val notes = workout.notes
            if (notes.isNullOrBlank()) {
                values.putNull(DatabaseContract.COL_W_NOTES)
            } else {
                values.put(DatabaseContract.COL_W_NOTES, notes.trim())
            }
            return values
        }

        private fun mapCursor(cursor: Cursor): Workout {
            val workout = Workout()
            workout.id = cursor.getLong(cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_ID))
            workout.workoutType = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_TYPE))
            workout.workoutDate = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_DATE))
            workout.durationMinutes = cursor.getInt(cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_DURATION))
            val secondsIndex = cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_DURATION_SECONDS)
            workout.durationSeconds = if (cursor.isNull(secondsIndex)) null else cursor.getInt(secondsIndex)
            val stepsIndex = cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_STEP_COUNT)
            workout.stepCount = if (cursor.isNull(stepsIndex)) null else cursor.getInt(stepsIndex)
            val notesIndex = cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_NOTES)
            workout.notes = if (cursor.isNull(notesIndex)) null else cursor.getString(notesIndex)
            workout.createdAt = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_CREATED_AT))
            workout.updatedAt = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_W_UPDATED_AT))
            return workout
        }
    }
}
