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
import io.github.praneetx.motionfit.logic.RunningClockState
import io.github.praneetx.motionfit.logic.RunningSessionClock
import io.github.praneetx.motionfit.logic.RunningStatus
import io.github.praneetx.motionfit.logic.WorkoutDuration
import io.github.praneetx.motionfit.models.RunningSession
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

import java.time.LocalDateTime
import java.time.format.DateTimeParseException
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Read/write access to the singleton `running_sessions` row.
 *
 * All transitions run in a transaction. Finish re-reads the row inside its
 * transaction, inserts exactly one Running workout, deletes the session and only
 * then commits. If anything fails, the transaction rolls back and the session is
 * left in place for a retry.
 */
@Singleton
class RunningSessionRepository @Inject constructor(
    private val database: MotionfitDatabase,
) {

    /** Source-compatible constructor for tests and legacy call sites. */
    constructor(context: Context) : this(MotionfitDatabase.getInstance(context))

    /**
     * Starts the only allowed session. A second start is rejected and leaves the
     * existing row untouched.
     */
    fun start(
        startedAt: String?,
        startedElapsedMs: Long,
        bootCount: Int,
        startRawSteps: Long?,
    ): OperationResult {
        if (!isValidStartedAt(startedAt)) {
            return OperationResult.error("The run start time is invalid.")
        }
        if (startedElapsedMs < 0) {
            return OperationResult.error("The run start time is invalid.")
        }
        if (startRawSteps != null && startRawSteps < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }

        val clock = RunningSessionClock.start(startedElapsedMs)
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                if (readSession(db) != null) {
                    return OperationResult.error("A run is already in progress.")
                }

                val now = DateUtils.nowTimestamp()
                val values = ContentValues()
                values.put(DatabaseContract.COL_RS_ID, RunningSession.SINGLETON_ID)
                values.put(DatabaseContract.COL_RS_STATUS, STATUS_ACTIVE)
                values.put(DatabaseContract.COL_RS_STARTED_AT, startedAt)
                values.put(DatabaseContract.COL_RS_STARTED_ELAPSED_MS, clock.startedElapsedMs)
                values.put(DatabaseContract.COL_RS_ACCUMULATED_MS, 0L)
                values.put(DatabaseContract.COL_RS_DURATION_MS, 0L)
                putNullableLong(
                    values,
                    DatabaseContract.COL_RS_LAST_RESUMED_ELAPSED_MS,
                    clock.lastResumedElapsedMs,
                )
                values.put(DatabaseContract.COL_RS_STEP_COUNT, 0)
                putNullableLong(values, DatabaseContract.COL_RS_START_RAW_STEPS, startRawSteps)
                putNullableLong(values, DatabaseContract.COL_RS_LAST_RAW_STEPS, startRawSteps)
                values.put(DatabaseContract.COL_RS_BOOT_COUNT, bootCount)
                values.put(DatabaseContract.COL_RS_INTERRUPTED, 0)
                values.put(DatabaseContract.COL_RS_CREATED_AT, now)
                values.put(DatabaseContract.COL_RS_UPDATED_AT, now)

                val rowId = db.insert(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    SQLiteDatabase.CONFLICT_ABORT,
                    values,
                )
                if (rowId != RunningSession.SINGLETON_ID) {
                    throw SQLiteException("Unexpected running_sessions row id: $rowId")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "start failed", e)
            OperationResult.error("Could not start the run. Please try again.")
        }
    }

    /** Returns the current session, or `null` when no run is in progress. */
    fun getSession(): RunningSession? {
        return try {
            readSession(database.openHelper.readableDatabase)
        } catch (e: SQLiteException) {
            Log.e(TAG, "getSession failed", e)
            null
        }
    }

    /** Pauses the clock and persists the accumulated duration snapshot. */
    fun pause(nowElapsedMs: Long): OperationResult = transitionClock(nowElapsedMs, true)

    /** Resumes the clock and clears any interrupted/recovery flag. */
    fun resume(nowElapsedMs: Long): OperationResult = transitionClock(nowElapsedMs, false)

    /**
     * Persists the periodic duration/step snapshot. The clock is calculated with
     * the pure rules; this method only writes the resulting values.
     */
    fun update(nowElapsedMs: Long, stepCount: Int, lastRawSteps: Long?): OperationResult {
        if (stepCount < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }
        if (lastRawSteps != null && lastRawSteps < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }

        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val session = readSession(db)
                if (session == null) {
                    return OperationResult.error("No run is in progress.")
                }

                val snapshot = RunningSessionClock.snapshot(
                    toClockState(session),
                    nowElapsedMs,
                )
                val values = ContentValues()
                values.put(
                    DatabaseContract.COL_RS_DURATION_MS,
                    snapshot.durationMs.coerceAtLeast(0L),
                )
                values.put(DatabaseContract.COL_RS_STEP_COUNT, stepCount)
                putNullableLong(values, DatabaseContract.COL_RS_LAST_RAW_STEPS, lastRawSteps)
                values.put(DatabaseContract.COL_RS_UPDATED_AT, DateUtils.nowTimestamp())

                val rows = db.update(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    SQLiteDatabase.CONFLICT_NONE,
                    values,
                    DatabaseContract.COL_RS_ID + " = ?",
                    arrayOf(RunningSession.SINGLETON_ID.toString()),
                )
                if (rows != 1) {
                    throw SQLiteException("Could not update the running session.")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "update failed", e)
            OperationResult.error("Could not update the run. Please try again.")
        }
    }

    /**
     * Freezes the session after a reboot/elapsed-time invalidation and marks it
     * as interrupted. The UI must offer Resume / Finish / Discard.
     */
    fun markInterrupted(nowElapsedMs: Long): OperationResult {
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val session = readSession(db)
                if (session == null) {
                    return OperationResult.error("No run is in progress.")
                }

                val frozen = RunningSessionClock.pause(toClockState(session), nowElapsedMs)
                val values = clockValues(frozen)
                values.put(DatabaseContract.COL_RS_INTERRUPTED, 1)
                values.put(DatabaseContract.COL_RS_UPDATED_AT, DateUtils.nowTimestamp())

                val rows = db.update(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    SQLiteDatabase.CONFLICT_NONE,
                    values,
                    DatabaseContract.COL_RS_ID + " = ?",
                    arrayOf(RunningSession.SINGLETON_ID.toString()),
                )
                if (rows != 1) {
                    throw SQLiteException("Could not mark the running session interrupted.")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "markInterrupted failed", e)
            OperationResult.error("Could not update the run. Please try again.")
        }
    }

    /**
     * Freezes the persisted duration without using the current uptime. This is
     * the reboot-safe recovery path: downtime and time spent after a crash are
     * never added to the run.
     */
    fun markInterruptedAfterReboot(): OperationResult {
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val session = readSession(db)
                if (session == null) {
                    return OperationResult.error("No run is in progress.")
                }

                val frozen = RunningSessionClock.recover(toClockState(session), 0L, false)
                val values = clockValues(frozen)
                values.put(DatabaseContract.COL_RS_INTERRUPTED, 1)
                values.put(DatabaseContract.COL_RS_UPDATED_AT, DateUtils.nowTimestamp())

                val rows = db.update(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    SQLiteDatabase.CONFLICT_NONE,
                    values,
                    DatabaseContract.COL_RS_ID + " = ?",
                    arrayOf(RunningSession.SINGLETON_ID.toString()),
                )
                if (rows != 1) {
                    throw SQLiteException("Could not mark the running session interrupted.")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "markInterruptedAfterReboot failed", e)
            OperationResult.error("Could not update the run. Please try again.")
        }
    }

    /**
     * Records the first raw sensor value as the session baseline when the service
     * started before the sensor delivered its initial reading.
     */
    fun initializeStepBaseline(startRawSteps: Long): OperationResult {
        if (startRawSteps < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val session = readSession(db)
                if (session == null) {
                    return OperationResult.error("No run is in progress.")
                }
                if (session.startRawSteps != null) {
                    db.setTransactionSuccessful()
                    return OperationResult.ok()
                }

                val values = ContentValues()
                putNullableLong(values, DatabaseContract.COL_RS_START_RAW_STEPS, startRawSteps)
                putNullableLong(values, DatabaseContract.COL_RS_LAST_RAW_STEPS, startRawSteps)
                values.put(DatabaseContract.COL_RS_STEP_COUNT, 0)
                values.put(DatabaseContract.COL_RS_UPDATED_AT, DateUtils.nowTimestamp())

                val rows = db.update(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    SQLiteDatabase.CONFLICT_NONE,
                    values,
                    DatabaseContract.COL_RS_ID + " = ?",
                    arrayOf(RunningSession.SINGLETON_ID.toString()),
                )
                if (rows != 1) {
                    throw SQLiteException("Could not initialize the running step baseline.")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "initializeStepBaseline failed", e)
            OperationResult.error("Could not update the run. Please try again.")
        }
    }

    /**
     * Saves exactly one Running workout and deletes the session in one
     * transaction. An absent session is treated as already finished.
     */
    fun finish(nowElapsedMs: Long): OperationResult = finishInternal(nowElapsedMs, null)

    /**
     * Finish with the latest in-memory step count so the last partial sensor
     * interval is saved atomically with the workout.
     */
    fun finish(nowElapsedMs: Long, stepCount: Int): OperationResult {
        if (stepCount < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }
        return finishInternal(nowElapsedMs, stepCount)
    }

    private fun finishInternal(nowElapsedMs: Long, liveStepCount: Int?): OperationResult {
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val session = readSession(db)
                if (session == null) {
                    return OperationResult.error("This run has already finished.")
                }
                if (!isValidStartedAt(session.startedAt)) {
                    return OperationResult.error("The run start time is invalid.")
                }
                val startedAt = session.startedAt!!

                val workoutDate = startedAt.substring(0, 10)
                val finalClock = RunningSessionClock.finish(toClockState(session), nowElapsedMs)
                val durationSeconds = WorkoutDuration.seconds(finalClock.durationMs)
                val durationMinutes = WorkoutDuration.minutes(durationSeconds)
                val steps = if (session.startRawSteps == null) {
                    null
                } else {
                    Math.max(
                        0,
                        if (liveStepCount == null) session.stepCount else liveStepCount,
                    )
                }

                val now = DateUtils.nowTimestamp()
                val workout = ContentValues()
                workout.put(DatabaseContract.COL_W_TYPE, RUNNING_TYPE)
                workout.put(DatabaseContract.COL_W_DATE, workoutDate)
                workout.put(DatabaseContract.COL_W_DURATION, durationMinutes)
                workout.put(DatabaseContract.COL_W_DURATION_SECONDS, durationSeconds)
                putNullableInteger(workout, DatabaseContract.COL_W_STEP_COUNT, steps)
                workout.putNull(DatabaseContract.COL_W_NOTES)
                workout.put(DatabaseContract.COL_W_CREATED_AT, now)
                workout.put(DatabaseContract.COL_W_UPDATED_AT, now)

                val workoutId = db.insert(
                    DatabaseContract.TABLE_WORKOUTS,
                    SQLiteDatabase.CONFLICT_ABORT,
                    workout,
                )
                if (workoutId <= 0L) {
                    throw SQLiteException("Could not insert the finished workout.")
                }

                val deleted = db.delete(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    DatabaseContract.COL_RS_ID + " = ?",
                    arrayOf(RunningSession.SINGLETON_ID.toString()),
                )
                if (deleted != 1) {
                    throw SQLiteException("Could not delete the finished running session.")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "finish failed; session kept", e)
            OperationResult.error("Could not save the run. Please try again.")
        }
    }

    /** Deletes the session without creating a workout. */
    fun discard(): OperationResult {
        return try {
            database.openHelper.writableDatabase.delete(
                DatabaseContract.TABLE_RUNNING_SESSIONS,
                DatabaseContract.COL_RS_ID + " = ?",
                arrayOf(RunningSession.SINGLETON_ID.toString()),
            )
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "discard failed", e)
            OperationResult.error("Could not discard the run. Please try again.")
        }
    }

    private fun transitionClock(nowElapsedMs: Long, pause: Boolean): OperationResult {
        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val session = readSession(db)
                if (session == null) {
                    return OperationResult.error("No run is in progress.")
                }

                val before = toClockState(session)
                val after = if (pause) {
                    RunningSessionClock.pause(before, nowElapsedMs)
                } else {
                    RunningSessionClock.resume(before, nowElapsedMs)
                }

                val values = clockValues(after)
                if (!pause) {
                    values.put(DatabaseContract.COL_RS_INTERRUPTED, 0)
                }
                values.put(DatabaseContract.COL_RS_UPDATED_AT, DateUtils.nowTimestamp())

                val rows = db.update(
                    DatabaseContract.TABLE_RUNNING_SESSIONS,
                    SQLiteDatabase.CONFLICT_NONE,
                    values,
                    DatabaseContract.COL_RS_ID + " = ?",
                    arrayOf(RunningSession.SINGLETON_ID.toString()),
                )
                if (rows != 1) {
                    throw SQLiteException("Could not update the running clock.")
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, if (pause) "pause failed" else "resume failed", e)
            OperationResult.error("Could not update the run. Please try again.")
        }
    }

    private fun readSession(db: SupportSQLiteDatabase): RunningSession? {
        db.query(
            "SELECT * FROM " + DatabaseContract.TABLE_RUNNING_SESSIONS +
                " WHERE " + DatabaseContract.COL_RS_ID + " = ?",
            arrayOf(RunningSession.SINGLETON_ID.toString()),
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return mapCursor(cursor)
            }
        }
        return null
    }

    private companion object {
        private const val TAG = "RunningSessionRepo"
        private const val RUNNING_TYPE = "Running"
        private const val STATUS_ACTIVE = "active"
        private const val STATUS_PAUSED = "paused"

        private fun clockValues(clock: RunningClockState): ContentValues {
            val values = ContentValues()
            values.put(DatabaseContract.COL_RS_STATUS, writeStatus(clock.status))
            values.put(
                DatabaseContract.COL_RS_ACCUMULATED_MS,
                clock.accumulatedMs.coerceAtLeast(0L),
            )
            values.put(DatabaseContract.COL_RS_DURATION_MS, clock.durationMs.coerceAtLeast(0L))
            putNullableLong(
                values,
                DatabaseContract.COL_RS_LAST_RESUMED_ELAPSED_MS,
                clock.lastResumedElapsedMs,
            )
            return values
        }

        private fun mapCursor(cursor: Cursor): RunningSession {
            val session = RunningSession()
            session.id = cursor.getLong(cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_ID))
            session.status = readStatus(
                cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_STATUS))
            )
            session.startedAt = cursor.getString(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_STARTED_AT)
            )
            session.startedElapsedMs = cursor.getLong(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_STARTED_ELAPSED_MS)
            )
            session.accumulatedMs = cursor.getLong(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_ACCUMULATED_MS)
            )
            session.durationMs = cursor.getLong(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_DURATION_MS)
            )
            session.lastResumedElapsedMs = nullableLong(
                cursor,
                DatabaseContract.COL_RS_LAST_RESUMED_ELAPSED_MS,
            )
            session.stepCount = cursor.getInt(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_STEP_COUNT)
            )
            session.startRawSteps = nullableLong(cursor, DatabaseContract.COL_RS_START_RAW_STEPS)
            session.lastRawSteps = nullableLong(cursor, DatabaseContract.COL_RS_LAST_RAW_STEPS)
            session.bootCount = cursor.getInt(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_BOOT_COUNT)
            )
            session.isInterrupted = cursor.getInt(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_INTERRUPTED)
            ) != 0
            session.createdAt = cursor.getString(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_CREATED_AT)
            )
            session.updatedAt = cursor.getString(
                cursor.getColumnIndexOrThrow(DatabaseContract.COL_RS_UPDATED_AT)
            )
            return session
        }

        private fun toClockState(session: RunningSession): RunningClockState =
            RunningClockState(
                session.status!!,
                session.startedElapsedMs,
                session.accumulatedMs,
                session.lastResumedElapsedMs,
                session.durationMs,
            )

        private fun readStatus(value: String?): RunningStatus =
            if (STATUS_ACTIVE.equals(value, ignoreCase = true)) {
                RunningStatus.ACTIVE
            } else {
                RunningStatus.PAUSED
            }

        private fun writeStatus(status: RunningStatus): String =
            if (status == RunningStatus.ACTIVE) STATUS_ACTIVE else STATUS_PAUSED

        private fun nullableLong(cursor: Cursor, column: String): Long? {
            val index = cursor.getColumnIndexOrThrow(column)
            return if (cursor.isNull(index)) null else cursor.getLong(index)
        }

        private fun putNullableLong(values: ContentValues, column: String, value: Long?) {
            if (value == null) {
                values.putNull(column)
            } else {
                values.put(column, value)
            }
        }

        private fun putNullableInteger(values: ContentValues, column: String, value: Int?) {
            if (value == null) {
                values.putNull(column)
            } else {
                values.put(column, value)
            }
        }

        private fun isValidStartedAt(value: String?): Boolean {
            if (value == null || value.length < 10 ||
                !DateUtils.isValidIsoDate(value.substring(0, 10))
            ) {
                return false
            }
            return try {
                LocalDateTime.parse(value, DateUtils.TIMESTAMP)
                true
            } catch (e: DateTimeParseException) {
                false
            }
        }
    }
}
