package io.github.praneetx.motionfit.repositories

import android.content.Context
import android.database.sqlite.SQLiteException
import android.util.Log

import io.github.praneetx.motionfit.database.DailyStepsDao
import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.database.WorkoutDao
import io.github.praneetx.motionfit.logic.ActivitySummaryCalculator
import io.github.praneetx.motionfit.logic.DayActivity
import io.github.praneetx.motionfit.models.DaySummary
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.LoadResult

import java.time.LocalDate
import java.util.HashMap
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Builds aggregated day/week/month activity data from Room.
 *
 * SQL does the grouping per calendar day; the Kotlin
 * [ActivitySummaryCalculator] then fills in zero-activity days and calculates
 * totals/averages. This keeps the "one row per day" grouping in SQL (fast) and
 * the presentation maths in testable Kotlin.
 */
@Singleton
open class SummaryRepository @Inject constructor(
    private val dailyStepsDao: DailyStepsDao,
    private val workoutDao: WorkoutDao,
) {

    /** Source-compatible constructor for tests and legacy call sites. */
    constructor(context: Context) : this(
        MotionfitDatabase.getInstance(context).dailyStepsDao(),
        MotionfitDatabase.getInstance(context).workoutDao(),
    )

    /** Steps + workout totals for a single calendar day. */
    fun getDaySummary(dateIso: String?): DaySummary {
        return try {
            loadDaySummary(dateIso)
        } catch (e: SQLiteException) {
            Log.e(TAG, "getDaySummary failed for $dateIso", e)
            DaySummary(dateIso, 0, 0, 0)
        }
    }

    /**
     * Strict variant for screens that must tell a failed read apart from a real
     * zero. Kept open and public so a test can substitute a failing read without
     * a corrupt database.
     */
    open fun loadDaySummary(dateIso: String?): DaySummary {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return DaySummary(dateIso, 0, 0, 0)
        }
        val date = dateIso!!

        val steps = dailyStepsDao.getSteps(date) ?: 0
        val totals = workoutDao.totalsForDate(date)
        return DaySummary(
            dateIso,
            steps,
            totals?.workoutCount ?: 0,
            totals?.workoutMinutes ?: 0,
        )
    }

    /**
     * Returns one [DayActivity] per calendar date from [start] to [end]
     * inclusive. Days without activity are filled with zeros.
     *
     * This best-effort method keeps its historical behaviour: a failed read is
     * presented as an all-zero series. Screens that must tell a failed read
     * apart from a real empty period use [loadDailySeriesResult].
     */
    fun getDailySeries(start: LocalDate, end: LocalDate): List<DayActivity> {
        val dates = DateUtils.isoDatesBetween(start, end)
        if (dates.isEmpty()) {
            return ArrayList()
        }
        return try {
            ActivitySummaryCalculator.zeroFill(dates, loadRecorded(start, end))
        } catch (e: SQLiteException) {
            Log.e(TAG, "getDailySeries failed", e)
            ActivitySummaryCalculator.zeroFill(dates, ArrayList())
        }
    }

    /**
     * Strict variant for screens that must distinguish a failed read from a
     * real empty period. A successful empty period is still zero-filled.
     */
    fun loadDailySeriesResult(start: LocalDate, end: LocalDate): LoadResult<List<DayActivity>> {
        val dates = DateUtils.isoDatesBetween(start, end)
        if (dates.isEmpty()) {
            return LoadResult.success(ArrayList())
        }
        return try {
            LoadResult.success(ActivitySummaryCalculator.zeroFill(dates, loadRecorded(start, end)))
        } catch (e: SQLiteException) {
            Log.e(TAG, "loadDailySeriesResult failed", e)
            LoadResult.error("Could not load progress data. Please try again.")
        }
    }

    /** Aggregated totals for the given range (convenience wrapper). */
    fun getWeekSeries(anyDayInWeek: LocalDate): List<DayActivity> =
        getDailySeries(DateUtils.startOfWeek(anyDayInWeek), DateUtils.endOfWeek(anyDayInWeek))

    fun getMonthSeries(anyDayInMonth: LocalDate): List<DayActivity> =
        getDailySeries(DateUtils.startOfMonth(anyDayInMonth), DateUtils.endOfMonth(anyDayInMonth))

    /**
     * Loads the per-day rows that actually exist inside the range.
     *
     * Kept open and public so tests can exercise the strict result path without
     * needing a corrupt database.
     */
    open fun loadRecorded(start: LocalDate, end: LocalDate): List<DayActivity> {
        val startIso = start.format(DateUtils.ISO_DATE)
        val endIso = end.format(DateUtils.ISO_DATE)
        // index 0 = steps, index 1 = workoutMinutes, index 2 = workoutCount
        val perDay = HashMap<String, IntArray>()

        for (row in dailyStepsDao.getStepsInRange(startIso, endIso)) {
            val slot = perDay.getOrPut(row.date) { IntArray(3) }
            slot[0] = row.steps
        }
        for (row in workoutDao.totalsInRange(startIso, endIso)) {
            val slot = perDay.getOrPut(row.date) { IntArray(3) }
            slot[2] = row.workoutCount
            slot[1] = row.workoutMinutes
        }

        val recorded = ArrayList<DayActivity>(perDay.size)
        for ((date, values) in perDay) {
            recorded.add(DayActivity(date, values[0], values[1], values[2]))
        }
        return recorded
    }

    private companion object {
        private const val TAG = "SummaryRepository"
    }
}
