package io.github.praneetx.motionfit.repositories

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log

import androidx.sqlite.db.SupportSQLiteDatabase
import androidx.sqlite.db.SupportSQLiteStatement

import io.github.praneetx.motionfit.database.DatabaseContract
import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.logic.StepCountEngine
import io.github.praneetx.motionfit.logic.StepDayState
import io.github.praneetx.motionfit.logic.StepSource
import io.github.praneetx.motionfit.logic.StepUpdate
import io.github.praneetx.motionfit.logic.StepWriteMode
import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

/**
 * Read/write access to the `daily_steps` table.
 *
 * The table stores one consolidated total and, for automatic tracking, the
 * latest raw `TYPE_STEP_COUNTER` checkpoint. Sensor writes are conditional on
 * the checkpoint that was read; if another writer changed it, the row is
 * reloaded and the reading is recomputed instead of overwriting a correction.
 *
 * Saving a manual total uses the "update, and only insert when nothing was
 * updated" pattern inside a transaction. Combined with the UNIQUE constraint on
 * `activity_date`, this guarantees exactly one row per calendar day.
 */
class StepsRepository(context: Context) {

    private val database: MotionfitDatabase = MotionfitDatabase.getInstance(context)

    /**
     * Creates or updates the consolidated step total for one date.
     *
     * This is the legacy public save method. It remains source-compatible but
     * now always clears the sensor checkpoint, because a typed total must not be
     * undone by the next sensor reading.
     *
     * @param dateIso date in `YYYY-MM-DD` form
     * @param steps   non-negative step total
     * @param source  usually [DailySteps.SOURCE_MANUAL]
     */
    fun saveDailySteps(dateIso: String?, steps: Int, source: String?): OperationResult {
        if (steps < 0) {
            return OperationResult.error("Step total cannot be negative.")
        }
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        val safeSource = if (source.isNullOrBlank()) DailySteps.SOURCE_MANUAL else source.trim()
        val date = dateIso!!

        return try {
            val db = database.openHelper.writableDatabase
            db.beginTransaction()
            try {
                val update = ContentValues()
                update.put(DatabaseContract.COL_DS_STEPS, steps)
                update.put(DatabaseContract.COL_DS_SOURCE, safeSource)
                update.putNull(DatabaseContract.COL_DS_LAST_RAW_SENSOR)
                update.put(DatabaseContract.COL_DS_UPDATED_AT, DateUtils.nowTimestamp())

                val rowsUpdated = db.update(
                    DatabaseContract.TABLE_DAILY_STEPS,
                    SQLiteDatabase.CONFLICT_NONE,
                    update,
                    DatabaseContract.COL_DS_DATE + " = ?",
                    arrayOf(date),
                )

                if (rowsUpdated == 0) {
                    // No row for this date yet, so create one.
                    val insert = ContentValues(update)
                    val now = DateUtils.nowTimestamp()
                    insert.put(DatabaseContract.COL_DS_DATE, date)
                    insert.put(DatabaseContract.COL_DS_CREATED_AT, now)
                    insert.put(DatabaseContract.COL_DS_UPDATED_AT, now)
                    // CONFLICT_IGNORE protects against a race with another insert.
                    db.insert(
                        DatabaseContract.TABLE_DAILY_STEPS,
                        SQLiteDatabase.CONFLICT_IGNORE,
                        insert,
                    )
                }

                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
            }
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "saveDailySteps failed for $dateIso", e)
            OperationResult.error("Could not save the step total. Please try again.")
        }
    }

    /**
     * Saves an absolute manual total with automatic tracking off. The sensor
     * checkpoint is cleared and the source becomes `manual`.
     */
    fun saveManualTotal(dateIso: String?, total: Int): OperationResult =
        saveDailySteps(dateIso, total, DailySteps.SOURCE_MANUAL)

    /**
     * Applies one raw `TYPE_STEP_COUNTER` reading to a date.
     *
     * Reads the current row, asks [StepCountEngine] for the next state, and
     * writes it conditionally on the old checkpoint. On a checkpoint conflict
     * it reloads and retries; it never overwrites a newer correction.
     */
    fun applySensorReading(dateIso: String?, raw: Long): OperationResult {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        return applySensorReading(dateIso, raw, getForDate(dateIso))
    }

    /**
     * Applies a reading from an already-loaded row snapshot. The public path
     * always supplies a fresh row; if the snapshot is stale, the conditional
     * write detects it, reloads and retries.
     */
    fun applySensorReading(dateIso: String?, raw: Long, loaded: DailySteps?): OperationResult {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        val date = dateIso!!
        return try {
            var current = loaded
            for (attempt in 0 until MAX_CONFLICT_ATTEMPTS) {
                val update = StepCountEngine.applyReading(toStepDayState(current), raw, date)
                if (!update.writeRequired) {
                    return OperationResult.ok()
                }

                val rows = writeSensorUpdate(date, current, update)
                if (rows > 0) {
                    return OperationResult.ok()
                }

                // Another writer changed the checkpoint (or created/deleted the
                // row) after it was read. Reload and recompute from current data.
                current = readForDate(date)
            }
            OperationResult.error("The step record changed while saving. Please try again.")
        } catch (e: SQLiteException) {
            Log.e(TAG, "applySensorReading failed for $dateIso raw=$raw", e)
            OperationResult.error("Could not apply the step reading. Please try again.")
        }
    }

    /**
     * Applies a reading across a midnight boundary observed continuously by the
     * same service. Only the gap since the previous day's checkpoint is credited
     * to the new day; the previous day's row is never modified.
     *
     * If the new day already has a row (for example a manual total), that total
     * is preserved and the reading becomes its checkpoint. A backwards or
     * same-day date falls back to the conservative single-day rule.
     */
    fun applyContinuousSensorReading(
        dateIso: String?,
        raw: Long,
        previousDateIso: String?,
        previousCheckpoint: Long?,
    ): OperationResult {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        if (previousDateIso == null || previousCheckpoint == null ||
            !DateUtils.isValidIsoDate(previousDateIso) ||
            previousDateIso >= dateIso!!
        ) {
            return applySensorReading(dateIso, raw)
        }
        val date = dateIso!!
        return try {
            val current = readForDate(date)
            if (current != null) {
                return applySensorReading(date, raw, current)
            }

            val previous = StepDayState(
                previousDateIso,
                0,
                previousCheckpoint,
                StepSource.SENSOR,
            )
            val update = StepCountEngine.applyReading(previous, raw, date, true)
            val rows = writeSensorUpdate(date, null, update)
            if (rows > 0) {
                return OperationResult.ok()
            }
            // Another writer created the row between the read and insert.
            applySensorReading(date, raw)
        } catch (e: SQLiteException) {
            Log.e(TAG, "applyContinuousSensorReading failed for $dateIso", e)
            OperationResult.error("Could not apply the step reading. Please try again.")
        }
    }

    /**
     * Sets an absolute user total. When [rawNow] is available it becomes the new
     * checkpoint and the source becomes `sensor_adjusted`; when it is `null` the
     * checkpoint is cleared and the source is `manual`.
     */
    fun calibrate(dateIso: String?, total: Int, rawNow: Long?): OperationResult {
        if (total < 0) {
            return OperationResult.error("Step total cannot be negative.")
        }
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        return calibrate(dateIso, total, rawNow, getForDate(dateIso))
    }

    /**
     * Applies a calibration from an already-loaded row snapshot. The public path
     * starts from a fresh row; a conflict reloads and retries.
     */
    fun calibrate(dateIso: String?, total: Int, rawNow: Long?, loaded: DailySteps?): OperationResult {
        if (total < 0) {
            return OperationResult.error("Step total cannot be negative.")
        }
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return OperationResult.error("The selected date is not valid.")
        }
        val date = dateIso!!
        return try {
            var current = loaded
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
            Log.e(TAG, "calibrate failed for $dateIso", e)
            OperationResult.error("Could not save the step total. Please try again.")
        }
    }

    /** Returns the step row for a date, or `null` when nothing is recorded. */
    fun getForDate(dateIso: String?): DailySteps? {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return null
        }
        return try {
            readForDate(dateIso!!)
        } catch (e: SQLiteException) {
            Log.e(TAG, "getForDate failed for $dateIso", e)
            null
        }
    }

    /** All step records, newest calendar date first. */
    fun getAll(): List<DailySteps> {
        val results = ArrayList<DailySteps>()
        try {
            val db = database.openHelper.readableDatabase
            val cursor = db.query(
                "SELECT * FROM " + DatabaseContract.TABLE_DAILY_STEPS +
                    " ORDER BY " + DatabaseContract.COL_DS_DATE + " DESC",
            )
            cursor.use {
                while (it.moveToNext()) {
                    results.add(mapCursor(it))
                }
            }
        } catch (e: SQLiteException) {
            Log.e(TAG, "getAll failed", e)
        }
        return results
    }

    /** Deletes every step record (used by "clear all data"). */
    fun deleteAll(): OperationResult {
        return try {
            database.openHelper.writableDatabase.delete(DatabaseContract.TABLE_DAILY_STEPS, null, null)
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "deleteAll failed", e)
            OperationResult.error("Could not delete step records.")
        }
    }

    private fun writeSensorUpdate(dateIso: String, current: DailySteps?, update: StepUpdate): Int {
        val db = database.openHelper.writableDatabase
        db.beginTransaction()
        try {
            val rows = if (current == null) {
                insertState(db, dateIso, update)
            } else if (update.writeMode == StepWriteMode.ABSOLUTE) {
                updateAbsolute(db, dateIso, update)
            } else {
                updateDelta(db, dateIso, update)
            }
            db.setTransactionSuccessful()
            return rows
        } finally {
            db.endTransaction()
        }
    }

    private fun writeCalibrationUpdate(dateIso: String, current: DailySteps?, update: StepUpdate): Int {
        val db = database.openHelper.writableDatabase
        db.beginTransaction()
        try {
            val rows = if (current == null) {
                insertState(db, dateIso, update)
            } else {
                updateAbsolute(db, dateIso, update)
            }
            db.setTransactionSuccessful()
            return rows
        } finally {
            db.endTransaction()
        }
    }

    private fun readForDate(dateIso: String): DailySteps? {
        val db = database.openHelper.readableDatabase
        db.query(
            "SELECT * FROM " + DatabaseContract.TABLE_DAILY_STEPS +
                " WHERE " + DatabaseContract.COL_DS_DATE + " = ?",
            arrayOf(dateIso),
        ).use { cursor ->
            if (cursor.moveToFirst()) {
                return mapCursor(cursor)
            }
        }
        return null
    }

    private companion object {
        private const val TAG = "StepsRepository"

        /** Bound retries for a genuine concurrent writer changing the checkpoint. */
        private const val MAX_CONFLICT_ATTEMPTS = 5

        private fun insertState(db: SupportSQLiteDatabase, dateIso: String, update: StepUpdate): Int {
            val values = stateValues(update)
            val now = DateUtils.nowTimestamp()
            values.put(DatabaseContract.COL_DS_DATE, dateIso)
            values.put(DatabaseContract.COL_DS_CREATED_AT, now)
            values.put(DatabaseContract.COL_DS_UPDATED_AT, now)
            val rowId = db.insert(
                DatabaseContract.TABLE_DAILY_STEPS,
                SQLiteDatabase.CONFLICT_IGNORE,
                values,
            )
            return if (rowId == -1L) 0 else 1
        }

        private fun updateDelta(db: SupportSQLiteDatabase, dateIso: String, update: StepUpdate): Int {
            val state = update.state
            val expected = update.expectedLastRawSensor
            val sql = "UPDATE " + DatabaseContract.TABLE_DAILY_STEPS +
                " SET " + DatabaseContract.COL_DS_STEPS + " = " +
                DatabaseContract.COL_DS_STEPS + " + ?, " +
                DatabaseContract.COL_DS_LAST_RAW_SENSOR + " = ?, " +
                DatabaseContract.COL_DS_SOURCE + " = ?, " +
                DatabaseContract.COL_DS_UPDATED_AT + " = ?" +
                " WHERE " + DatabaseContract.COL_DS_DATE + " = ?" +
                " AND " + DatabaseContract.COL_DS_LAST_RAW_SENSOR +
                (if (expected == null) " IS NULL" else " = ?")

            val statement = db.compileStatement(sql)
            try {
                statement.bindLong(1, Math.max(0, update.stepsDelta).toLong())
                bindNullableLong(statement, 2, state.lastRawSensor)
                statement.bindString(3, state.source.wireValue)
                statement.bindString(4, DateUtils.nowTimestamp())
                statement.bindString(5, dateIso)
                if (expected != null) {
                    statement.bindLong(6, expected)
                }
                return statement.executeUpdateDelete()
            } finally {
                statement.close()
            }
        }

        private fun updateAbsolute(db: SupportSQLiteDatabase, dateIso: String, update: StepUpdate): Int {
            val values = stateValues(update)
            values.put(DatabaseContract.COL_DS_UPDATED_AT, DateUtils.nowTimestamp())

            val expected = update.expectedLastRawSensor
            val selection = DatabaseContract.COL_DS_DATE + " = ? AND " +
                DatabaseContract.COL_DS_LAST_RAW_SENSOR +
                (if (expected == null) " IS NULL" else " = ?")
            val args = if (expected == null) {
                arrayOf(dateIso)
            } else {
                arrayOf(dateIso, expected.toString())
            }
            return db.update(
                DatabaseContract.TABLE_DAILY_STEPS,
                SQLiteDatabase.CONFLICT_NONE,
                values,
                selection,
                args,
            )
        }

        private fun stateValues(update: StepUpdate): ContentValues {
            val state = update.state
            val values = ContentValues()
            values.put(DatabaseContract.COL_DS_STEPS, Math.max(0, state.steps))
            if (state.lastRawSensor == null) {
                values.putNull(DatabaseContract.COL_DS_LAST_RAW_SENSOR)
            } else {
                values.put(DatabaseContract.COL_DS_LAST_RAW_SENSOR, state.lastRawSensor)
            }
            values.put(DatabaseContract.COL_DS_SOURCE, state.source.wireValue)
            return values
        }

        private fun bindNullableLong(statement: SupportSQLiteStatement, index: Int, value: Long?) {
            if (value == null) {
                statement.bindNull(index)
            } else {
                statement.bindLong(index, value)
            }
        }

        private fun toStepDayState(row: DailySteps?): StepDayState? {
            if (row == null) {
                return null
            }
            return StepDayState(
                row.activityDate!!,
                row.steps,
                row.lastRawSensor,
                StepSource.fromWireValue(row.source),
            )
        }

        private fun mapCursor(cursor: Cursor): DailySteps {
            val item = DailySteps()
            item.id = cursor.getLong(cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_ID))
            item.activityDate = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_DATE))
            item.steps = cursor.getInt(cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_STEPS))
            item.source = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_SOURCE))
            val checkpointIndex = cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_LAST_RAW_SENSOR)
            item.lastRawSensor = if (cursor.isNull(checkpointIndex)) null else cursor.getLong(checkpointIndex)
            item.createdAt = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_CREATED_AT))
            item.updatedAt = cursor.getString(cursor.getColumnIndexOrThrow(DatabaseContract.COL_DS_UPDATED_AT))
            return item
        }
    }
}
