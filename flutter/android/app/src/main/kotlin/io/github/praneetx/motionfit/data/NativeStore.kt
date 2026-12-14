package io.github.praneetx.motionfit.data

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log

import io.github.praneetx.motionfit.logic.RunningClockState
import io.github.praneetx.motionfit.logic.RunningSessionClock
import io.github.praneetx.motionfit.logic.RunningStatus
import io.github.praneetx.motionfit.logic.StepCountEngine
import io.github.praneetx.motionfit.logic.StepDayState
import io.github.praneetx.motionfit.logic.StepSource
import io.github.praneetx.motionfit.logic.StepUpdate
import io.github.praneetx.motionfit.logic.StepWriteMode
import io.github.praneetx.motionfit.logic.WorkoutDuration
import io.github.praneetx.motionfit.models.RunningSession
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

import java.time.LocalDateTime
import java.time.format.DateTimeParseException

/**
 * Self-contained SQLite access to the shared v3 `fitness_tracker.db` file.
 *
 * The background tracking service, reminder and boot receivers can run while
 * the Flutter isolate is not alive, so they cannot use the drift database.
 * This store mirrors the v3 tables and the repository write semantics exactly
 * and never changes the schema version or identity of an existing file.
 */
class NativeSettings(
    var isReminderEnabled: Boolean = false,
    var reminderHour: Int = 18,
    var reminderMinute: Int = 0,
    var isAutoStepsEnabled: Boolean = false,
    var isOnboardingCompleted: Boolean = false,
)

data class DailyStepsRecord(
    val date: String,
    val steps: Int,
    val lastRawSensor: Long?,
    val source: String,
)

class NativeStore private constructor(private val db: SQLiteDatabase) {

    fun getSettings(): NativeSettings {
        val settings = NativeSettings()
        try {
            db.rawQuery("SELECT setting_key, setting_value FROM app_settings", null).use { cursor ->
                while (cursor.moveToNext()) {
                    val key = cursor.getString(0) ?: continue
                    val value = if (cursor.isNull(1)) null else cursor.getString(1)
                    applySetting(settings, key, value)
                }
            }
        } catch (e: SQLiteException) {
            Log.e(TAG, "getSettings failed", e)
        }
        return settings
    }

    fun isReminderEnabled(): Boolean = getSettings().isReminderEnabled

    fun isAutoStepsEnabled(): Boolean = getSettings().isAutoStepsEnabled

    fun getForDate(dateIso: String?): DailyStepsRecord? {
        if (!DateUtils.isValidIsoDate(dateIso)) return null
        return try {
            readForDate(dateIso!!)
        } catch (e: SQLiteException) {
            Log.e(TAG, "getForDate failed", e)
            null
        }
    }

    fun applySensorReading(dateIso: String?, raw: Long): OperationResult {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        val date = dateIso!!
        return try {
            var current = readForDate(date)
            for (attempt in 0 until MAX_CONFLICT_ATTEMPTS) {
                val update = StepCountEngine.applyReading(toStepDayState(current), raw, date)
                if (!update.writeRequired) {
                    return OperationResult.ok()
                }
                val rows = writeSensorUpdate(date, current, update)
                if (rows > 0) {
                    return OperationResult.ok()
                }
                current = readForDate(date)
            }
            OperationResult.error("The step record changed while saving. Please try again.")
        } catch (e: SQLiteException) {
            Log.e(TAG, "applySensorReading failed", e)
            OperationResult.error("Could not apply the step reading. Please try again.")
        }
    }

    fun applyContinuousSensorReading(
        dateIso: String?,
        raw: Long,
        previousDateIso: String?,
        previousCheckpoint: Long?,
    ): OperationResult {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        val date = dateIso!!
        if (previousDateIso == null || previousCheckpoint == null ||
            !DateUtils.isValidIsoDate(previousDateIso) ||
            previousDateIso >= date
        ) {
            return applySensorReading(date, raw)
        }
        return try {
            val current = readForDate(date)
            if (current != null) {
                return applySensorReading(date, raw, current)
            }
            val previous = StepDayState(previousDateIso, 0, previousCheckpoint, StepSource.SENSOR)
            val update = StepCountEngine.applyReading(previous, raw, date, true)
            val rows = writeSensorUpdate(date, null, update)
            if (rows > 0) {
                OperationResult.ok()
            } else {
                applySensorReading(date, raw)
            }
        } catch (e: SQLiteException) {
            Log.e(TAG, "applyContinuousSensorReading failed", e)
            OperationResult.error("Could not apply the step reading. Please try again.")
        }
    }

    private fun applySensorReading(dateIso: String, raw: Long, loaded: DailyStepsRecord?): OperationResult {
        return try {
            var current = loaded
            for (attempt in 0 until MAX_CONFLICT_ATTEMPTS) {
                val update = StepCountEngine.applyReading(toStepDayState(current), raw, dateIso)
                if (!update.writeRequired) {
                    return OperationResult.ok()
                }
                val rows = writeSensorUpdate(dateIso, current, update)
                if (rows > 0) {
                    return OperationResult.ok()
                }
                current = readForDate(dateIso)
            }
            OperationResult.error("The step record changed while saving. Please try again.")
        } catch (e: SQLiteException) {
            Log.e(TAG, "applySensorReading failed", e)
            OperationResult.error("Could not apply the step reading. Please try again.")
        }
    }

    fun calibrate(dateIso: String?, total: Int, rawNow: Long?): OperationResult {
        if (total < 0) {
            return OperationResult.error("Step total cannot be negative.")
        }
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        val date = dateIso!!
        return try {
            var current = readForDate(date)
            for (attempt in 0 until MAX_CONFLICT_ATTEMPTS) {
                val update = StepCountEngine.calibrate(toStepDayState(current), total, rawNow, date)
                val rows = writeCalibrationUpdate(date, current, update)
                if (rows > 0) {
                    return OperationResult.ok()
                }
                current = readForDate(date)
            }
            OperationResult.error("The step record changed while saving. Please try again.")
        } catch (e: SQLiteException) {
            Log.e(TAG, "calibrate failed", e)
            OperationResult.error("Could not save the step total. Please try again.")
        }
    }

    // ------------------------------------------------------------------
    // Running session
    // ------------------------------------------------------------------

    fun getSession(): RunningSession? {
        return try {
            readSession()
        } catch (e: SQLiteException) {
            Log.e(TAG, "getSession failed", e)
            null
        }
    }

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
            db.beginTransaction()
            try {
                if (readSession() != null) {
                    return OperationResult.error("A run is already in progress.")
                }
                val now = DateUtils.nowTimestamp()
                val values = ContentValues()
                values.put("id", RunningSession.SINGLETON_ID)
                values.put("status", STATUS_ACTIVE)
                values.put("started_at", startedAt)
                values.put("started_elapsed_ms", clock.startedElapsedMs)
                values.put("accumulated_ms", 0L)
                values.put("duration_ms", 0L)
                putNullableLong(values, "last_resumed_elapsed_ms", clock.lastResumedElapsedMs)
                values.put("step_count", 0)
                putNullableLong(values, "start_raw_steps", startRawSteps)
                putNullableLong(values, "last_raw_steps", startRawSteps)
                values.put("boot_count", bootCount)
                values.put("interrupted", 0)
                values.put("created_at", now)
                values.put("updated_at", now)
                val rowId = db.insertOrThrow("running_sessions", null, values)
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

    fun pause(nowElapsedMs: Long): OperationResult = transitionClock(nowElapsedMs, true)

    fun resume(nowElapsedMs: Long): OperationResult = transitionClock(nowElapsedMs, false)

    fun update(nowElapsedMs: Long, stepCount: Int, lastRawSteps: Long?): OperationResult {
        if (stepCount < 0) return OperationResult.error("Step count cannot be negative.")
        if (lastRawSteps != null && lastRawSteps < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }
        return try {
            db.beginTransaction()
            try {
                val session = readSession()
                if (session == null) return OperationResult.error("No run is in progress.")
                val snapshot = RunningSessionClock.snapshot(toClockState(session), nowElapsedMs)
                val values = ContentValues()
                values.put("duration_ms", snapshot.durationMs.coerceAtLeast(0L))
                values.put("step_count", stepCount)
                putNullableLong(values, "last_raw_steps", lastRawSteps)
                values.put("updated_at", DateUtils.nowTimestamp())
                val rows = db.update("running_sessions", values, "id = ?", arrayOf("1"))
                if (rows != 1) throw SQLiteException("Could not update the running session.")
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

    fun markInterrupted(nowElapsedMs: Long): OperationResult {
        return try {
            db.beginTransaction()
            try {
                val session = readSession()
                if (session == null) return OperationResult.error("No run is in progress.")
                val frozen = RunningSessionClock.pause(toClockState(session), nowElapsedMs)
                val values = clockValues(frozen)
                values.put("interrupted", 1)
                values.put("updated_at", DateUtils.nowTimestamp())
                val rows = db.update("running_sessions", values, "id = ?", arrayOf("1"))
                if (rows != 1) throw SQLiteException("Could not mark the running session interrupted.")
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

    fun markInterruptedAfterReboot(): OperationResult {
        return try {
            db.beginTransaction()
            try {
                val session = readSession()
                if (session == null) return OperationResult.error("No run is in progress.")
                val frozen = RunningSessionClock.recover(toClockState(session), 0L, false)
                val values = clockValues(frozen)
                values.put("interrupted", 1)
                values.put("updated_at", DateUtils.nowTimestamp())
                val rows = db.update("running_sessions", values, "id = ?", arrayOf("1"))
                if (rows != 1) throw SQLiteException("Could not mark the running session interrupted.")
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

    fun initializeStepBaseline(startRawSteps: Long): OperationResult {
        if (startRawSteps < 0) return OperationResult.error("Step count cannot be negative.")
        return try {
            db.beginTransaction()
            try {
                val session = readSession()
                if (session == null) return OperationResult.error("No run is in progress.")
                if (session.startRawSteps != null) {
                    db.setTransactionSuccessful()
                    return OperationResult.ok()
                }
                val values = ContentValues()
                putNullableLong(values, "start_raw_steps", startRawSteps)
                putNullableLong(values, "last_raw_steps", startRawSteps)
                values.put("step_count", 0)
                values.put("updated_at", DateUtils.nowTimestamp())
                val rows = db.update("running_sessions", values, "id = ?", arrayOf("1"))
                if (rows != 1) throw SQLiteException("Could not initialize the running step baseline.")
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

    fun finish(nowElapsedMs: Long, liveStepCount: Int?): OperationResult {
        if (liveStepCount != null && liveStepCount < 0) {
            return OperationResult.error("Step count cannot be negative.")
        }
        return try {
            db.beginTransaction()
            try {
                val session = readSession()
                if (session == null) return OperationResult.error("This run has already finished.")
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
                    Math.max(0, liveStepCount ?: session.stepCount)
                }
                val now = DateUtils.nowTimestamp()
                val workout = ContentValues()
                workout.put("workout_type", RUNNING_TYPE)
                workout.put("workout_date", workoutDate)
                workout.put("duration_minutes", durationMinutes)
                workout.put("duration_seconds", durationSeconds)
                if (steps == null) workout.putNull("step_count") else workout.put("step_count", steps)
                workout.putNull("notes")
                workout.put("created_at", now)
                workout.put("updated_at", now)
                val workoutId = db.insertOrThrow("workouts", null, workout)
                if (workoutId <= 0L) throw SQLiteException("Could not insert the finished workout.")
                val deleted = db.delete("running_sessions", "id = ?", arrayOf("1"))
                if (deleted != 1) throw SQLiteException("Could not delete the finished running session.")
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

    fun discard(): OperationResult {
        return try {
            db.delete("running_sessions", "id = ?", arrayOf("1"))
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "discard failed", e)
            OperationResult.error("Could not discard the run. Please try again.")
        }
    }

    private fun transitionClock(nowElapsedMs: Long, pause: Boolean): OperationResult {
        return try {
            db.beginTransaction()
            try {
                val session = readSession()
                if (session == null) return OperationResult.error("No run is in progress.")
                val before = toClockState(session)
                val after = if (pause) {
                    RunningSessionClock.pause(before, nowElapsedMs)
                } else {
                    RunningSessionClock.resume(before, nowElapsedMs)
                }
                val values = clockValues(after)
                if (!pause) values.put("interrupted", 0)
                values.put("updated_at", DateUtils.nowTimestamp())
                val rows = db.update("running_sessions", values, "id = ?", arrayOf("1"))
                if (rows != 1) throw SQLiteException("Could not update the running clock.")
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

    // ------------------------------------------------------------------
    // Internal helpers
    // ------------------------------------------------------------------

    private fun readForDate(dateIso: String): DailyStepsRecord? {
        db.rawQuery(
            "SELECT activity_date, steps, last_raw_sensor, source FROM daily_steps " +
                "WHERE activity_date = ?",
            arrayOf(dateIso),
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return DailyStepsRecord(
                    cursor.getString(0),
                    cursor.getInt(1),
                    if (cursor.isNull(2)) null else cursor.getLong(2),
                    cursor.getString(3) ?: "manual",
                )
            }
        }
        return null
    }

    private fun writeSensorUpdate(dateIso: String, current: DailyStepsRecord?, update: StepUpdate): Int {
        db.beginTransaction()
        try {
            val rows = if (current == null) {
                insertState(dateIso, update)
            } else if (update.writeMode == StepWriteMode.ABSOLUTE) {
                updateAbsolute(dateIso, update)
            } else {
                updateDelta(dateIso, update)
            }
            db.setTransactionSuccessful()
            return rows
        } finally {
            db.endTransaction()
        }
    }

    private fun writeCalibrationUpdate(dateIso: String, current: DailyStepsRecord?, update: StepUpdate): Int {
        db.beginTransaction()
        try {
            val rows = if (current == null) insertState(dateIso, update) else updateAbsolute(dateIso, update)
            db.setTransactionSuccessful()
            return rows
        } finally {
            db.endTransaction()
        }
    }

    private fun insertState(dateIso: String, update: StepUpdate): Int {
        val state = update.state
        val now = DateUtils.nowTimestamp()
        val values = ContentValues()
        values.put("activity_date", dateIso)
        values.put("steps", Math.max(0, state.steps))
        if (state.lastRawSensor == null) values.putNull("last_raw_sensor")
        else values.put("last_raw_sensor", state.lastRawSensor)
        values.put("source", state.source.wireValue)
        values.put("created_at", now)
        values.put("updated_at", now)
        val rowId = db.insertWithOnConflict("daily_steps", null, values, SQLiteDatabase.CONFLICT_IGNORE)
        return if (rowId == -1L) 0 else 1
    }

    private fun updateDelta(dateIso: String, update: StepUpdate): Int {
        val state = update.state
        val expected = update.expectedLastRawSensor
        val sql = "UPDATE daily_steps SET steps = steps + ?, last_raw_sensor = ?, source = ?, " +
            "updated_at = ? WHERE activity_date = ? AND last_raw_sensor" +
            (if (expected == null) " IS NULL" else " = ?")
        val statement = db.compileStatement(sql)
        try {
            statement.bindLong(1, Math.max(0, update.stepsDelta).toLong())
            if (state.lastRawSensor == null) statement.bindNull(2) else statement.bindLong(2, state.lastRawSensor)
            statement.bindString(3, state.source.wireValue)
            statement.bindString(4, DateUtils.nowTimestamp())
            statement.bindString(5, dateIso)
            if (expected != null) statement.bindLong(6, expected)
            return statement.executeUpdateDelete()
        } finally {
            statement.close()
        }
    }

    private fun updateAbsolute(dateIso: String, update: StepUpdate): Int {
        val state = update.state
        val values = ContentValues()
        values.put("steps", Math.max(0, state.steps))
        if (state.lastRawSensor == null) values.putNull("last_raw_sensor")
        else values.put("last_raw_sensor", state.lastRawSensor)
        values.put("source", state.source.wireValue)
        values.put("updated_at", DateUtils.nowTimestamp())
        val expected = update.expectedLastRawSensor
        val selection = "activity_date = ? AND last_raw_sensor" +
            (if (expected == null) " IS NULL" else " = ?")
        val args = if (expected == null) arrayOf(dateIso) else arrayOf(dateIso, expected.toString())
        return db.update("daily_steps", values, selection, args)
    }

    private fun readSession(): RunningSession? {
        db.rawQuery("SELECT * FROM running_sessions WHERE id = ?", arrayOf("1")).use { cursor ->
            if (cursor.moveToFirst()) return mapSession(cursor)
        }
        return null
    }

    private fun mapSession(cursor: Cursor): RunningSession {
        val session = RunningSession()
        session.id = cursor.getLong(cursor.getColumnIndexOrThrow("id"))
        session.status = readStatus(cursor.getString(cursor.getColumnIndexOrThrow("status")))
        session.startedAt = cursor.getString(cursor.getColumnIndexOrThrow("started_at"))
        session.startedElapsedMs = cursor.getLong(cursor.getColumnIndexOrThrow("started_elapsed_ms"))
        session.accumulatedMs = cursor.getLong(cursor.getColumnIndexOrThrow("accumulated_ms"))
        session.durationMs = cursor.getLong(cursor.getColumnIndexOrThrow("duration_ms"))
        session.lastResumedElapsedMs = nullableLong(cursor, "last_resumed_elapsed_ms")
        session.stepCount = cursor.getInt(cursor.getColumnIndexOrThrow("step_count"))
        session.startRawSteps = nullableLong(cursor, "start_raw_steps")
        session.lastRawSteps = nullableLong(cursor, "last_raw_steps")
        session.bootCount = cursor.getInt(cursor.getColumnIndexOrThrow("boot_count"))
        session.isInterrupted = cursor.getInt(cursor.getColumnIndexOrThrow("interrupted")) != 0
        session.createdAt = cursor.getString(cursor.getColumnIndexOrThrow("created_at"))
        session.updatedAt = cursor.getString(cursor.getColumnIndexOrThrow("updated_at"))
        return session
    }

    private fun nullableLong(cursor: Cursor, column: String): Long? {
        val index = cursor.getColumnIndexOrThrow(column)
        return if (cursor.isNull(index)) null else cursor.getLong(index)
    }

    private fun putNullableLong(values: ContentValues, column: String, value: Long?) {
        if (value == null) values.putNull(column) else values.put(column, value)
    }

    private fun clockValues(clock: RunningClockState): ContentValues {
        val values = ContentValues()
        values.put("status", if (clock.status == RunningStatus.ACTIVE) STATUS_ACTIVE else STATUS_PAUSED)
        values.put("accumulated_ms", clock.accumulatedMs.coerceAtLeast(0L))
        values.put("duration_ms", clock.durationMs.coerceAtLeast(0L))
        putNullableLong(values, "last_resumed_elapsed_ms", clock.lastResumedElapsedMs)
        return values
    }

    private fun toClockState(session: RunningSession): RunningClockState = RunningClockState(
        session.status!!,
        session.startedElapsedMs,
        session.accumulatedMs,
        session.lastResumedElapsedMs,
        session.durationMs,
    )

    private fun readStatus(value: String?): RunningStatus =
        if (STATUS_ACTIVE.equals(value, ignoreCase = true)) RunningStatus.ACTIVE else RunningStatus.PAUSED

    private fun toStepDayState(row: DailyStepsRecord?): StepDayState? {
        if (row == null) return null
        return StepDayState(row.date, row.steps, row.lastRawSensor, StepSource.fromWireValue(row.source))
    }

    private fun applySetting(settings: NativeSettings, key: String, value: String?) {
        try {
            when (key) {
                "reminder_enabled" -> settings.isReminderEnabled = "true".equals(value, ignoreCase = true)
                "reminder_hour" -> settings.reminderHour = (value ?: "").toInt().coerceIn(0, 23)
                "reminder_minute" -> settings.reminderMinute = (value ?: "").toInt().coerceIn(0, 59)
                "auto_steps_enabled" -> settings.isAutoStepsEnabled = "true".equals(value, ignoreCase = true)
                "onboarding_completed" -> settings.isOnboardingCompleted = "true".equals(value, ignoreCase = true)
            }
        } catch (e: NumberFormatException) {
            Log.w(TAG, "Ignoring malformed setting value for key $key")
        }
    }

    companion object {
        private const val TAG = "NativeStore"
        private const val MAX_CONFLICT_ATTEMPTS = 5
        private const val RUNNING_TYPE = "Running"
        private const val STATUS_ACTIVE = "active"
        private const val STATUS_PAUSED = "paused"
        private const val DB_NAME = "fitness_tracker.db"

        @Volatile
        private var instance: NativeStore? = null

        @JvmStatic
        fun get(context: Context): NativeStore {
            val existing = instance
            if (existing != null) return existing
            synchronized(NativeStore::class.java) {
                val current = instance
                if (current != null) return current
                val app = context.applicationContext
                val file = app.getDatabasePath(DB_NAME)
                file.parentFile?.mkdirs()
                val db = SQLiteDatabase.openOrCreateDatabase(file, null)
                try {
                    db.rawQuery("PRAGMA busy_timeout = 5000", null).use { it.moveToFirst() }
                } catch (e: SQLiteException) {
                    Log.w(TAG, "Could not set busy_timeout", e)
                }
                ensureSchema(db)
                val store = NativeStore(db)
                instance = store
                return store
            }
        }

        private fun ensureSchema(db: SQLiteDatabase) {
            try {
                val hasAny = db.rawQuery(
                    "SELECT COUNT(*) FROM sqlite_master WHERE type = 'table' AND name IN " +
                        "('daily_steps','workouts','fitness_goals','app_settings','running_sessions')",
                    null,
                ).use { c -> if (c.moveToFirst()) c.getInt(0) else 0 }
                if (hasAny == 5) return
                db.beginTransaction()
                try {
                    db.execSQL(
                        "CREATE TABLE IF NOT EXISTS daily_steps (" +
                            "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                            "activity_date TEXT NOT NULL UNIQUE, " +
                            "steps INTEGER NOT NULL DEFAULT 0 CHECK (steps >= 0), " +
                            "source TEXT NOT NULL DEFAULT 'manual', " +
                            "last_raw_sensor INTEGER, " +
                            "created_at TEXT NOT NULL, " +
                            "updated_at TEXT NOT NULL)",
                    )
                    db.execSQL(
                        "CREATE UNIQUE INDEX IF NOT EXISTS index_daily_steps_activity_date " +
                            "ON daily_steps (activity_date)",
                    )
                    db.execSQL(
                        "CREATE TABLE IF NOT EXISTS workouts (" +
                            "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                            "workout_type TEXT NOT NULL, " +
                            "workout_date TEXT NOT NULL, " +
                            "duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0), " +
                            "duration_seconds INTEGER, " +
                            "step_count INTEGER, " +
                            "notes TEXT, " +
                            "created_at TEXT NOT NULL, " +
                            "updated_at TEXT NOT NULL)",
                    )
                    db.execSQL(
                        "CREATE INDEX IF NOT EXISTS index_workouts_workout_date ON workouts (workout_date)",
                    )
                    db.execSQL(
                        "CREATE INDEX IF NOT EXISTS index_workouts_workout_type ON workouts (workout_type)",
                    )
                    db.execSQL(
                        "CREATE TABLE IF NOT EXISTS fitness_goals (" +
                            "id INTEGER PRIMARY KEY CHECK (id = 1), " +
                            "daily_step_goal INTEGER NOT NULL CHECK (daily_step_goal > 0), " +
                            "daily_workout_minutes_goal INTEGER NOT NULL CHECK (daily_workout_minutes_goal > 0), " +
                            "updated_at TEXT NOT NULL)",
                    )
                    db.execSQL(
                        "CREATE TABLE IF NOT EXISTS app_settings (" +
                            "setting_key TEXT PRIMARY KEY, " +
                            "setting_value TEXT)",
                    )
                    db.execSQL(
                        "CREATE TABLE IF NOT EXISTS running_sessions (" +
                            "id INTEGER PRIMARY KEY CHECK (id = 1), " +
                            "status TEXT NOT NULL CHECK (status IN ('active', 'paused')), " +
                            "started_at TEXT NOT NULL, " +
                            "started_elapsed_ms INTEGER NOT NULL, " +
                            "accumulated_ms INTEGER NOT NULL DEFAULT 0 CHECK (accumulated_ms >= 0), " +
                            "duration_ms INTEGER NOT NULL DEFAULT 0 CHECK (duration_ms >= 0), " +
                            "last_resumed_elapsed_ms INTEGER, " +
                            "step_count INTEGER NOT NULL DEFAULT 0 CHECK (step_count >= 0), " +
                            "start_raw_steps INTEGER, " +
                            "last_raw_steps INTEGER, " +
                            "boot_count INTEGER NOT NULL DEFAULT -1, " +
                            "interrupted INTEGER NOT NULL DEFAULT 0 CHECK (interrupted IN (0, 1)), " +
                            "created_at TEXT NOT NULL, " +
                            "updated_at TEXT NOT NULL)",
                    )
                    db.execSQL(
                        "CREATE TABLE IF NOT EXISTS room_master_table (id INTEGER PRIMARY KEY, identity_hash TEXT)",
                    )
                    db.execSQL(
                        "INSERT OR REPLACE INTO room_master_table (id, identity_hash) " +
                            "VALUES (42, '7a04fc733095f299376a3ae782a034f5')",
                    )
                    val now = DateUtils.nowTimestamp()
                    db.execSQL(
                        "INSERT OR IGNORE INTO fitness_goals " +
                            "(id, daily_step_goal, daily_workout_minutes_goal, updated_at) VALUES (1, 8000, 30, ?)",
                        arrayOf(now),
                    )
                    val defaults = listOf(
                        "reminder_enabled" to "false",
                        "reminder_hour" to "18",
                        "reminder_minute" to "0",
                        "auto_steps_enabled" to "false",
                        "onboarding_completed" to "false",
                    )
                    for ((key, value) in defaults) {
                        db.execSQL(
                            "INSERT OR IGNORE INTO app_settings (setting_key, setting_value) VALUES (?, ?)",
                            arrayOf(key, value),
                        )
                    }
                    db.version = 3
                    db.setTransactionSuccessful()
                } finally {
                    db.endTransaction()
                }
            } catch (e: SQLiteException) {
                Log.e(TAG, "ensureSchema failed", e)
            }
        }

        private fun isValidStartedAt(value: String?): Boolean {
            if (value == null || value.length < 10 || !DateUtils.isValidIsoDate(value.substring(0, 10))) {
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
