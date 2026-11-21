package io.github.praneetx.motionfit.utils

import java.time.DayOfWeek
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeParseException
import java.time.format.ResolverStyle
import java.time.temporal.TemporalAdjusters
import java.util.Locale

/**
 * Central date/time helpers.
 *
 * Dates that identify a calendar day are always stored as ISO-8601 text
 * (`YYYY-MM-DD`, for example `2026-07-11`). Timestamps are stored as
 * `YYYY-MM-DDTHH:mm:ss`. Using fixed-width ISO strings means the SQLite
 * `BETWEEN` / `ORDER BY` comparisons work correctly as plain text.
 *
 * The app uses the device's default time zone (local calendar dates).
 */
object DateUtils {

    /**
     * Storage format for a calendar date, e.g. `2026-07-11`.
     *
     * `uuuu` (proleptic year) plus [ResolverStyle.STRICT] is used on purpose:
     * the default SMART resolver would quietly turn an impossible date such as
     * `2026-02-30` into `2026-02-28` instead of rejecting it.
     */
    @JvmField
    val ISO_DATE: DateTimeFormatter = DateTimeFormatter
        .ofPattern("uuuu-MM-dd", Locale.US)
        .withResolverStyle(ResolverStyle.STRICT)

    /** Storage format for a timestamp, e.g. `2026-07-11T14:30:05`. */
    @JvmField
    val TIMESTAMP: DateTimeFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss", Locale.US)

    private val DISPLAY_DATE = DateTimeFormatter.ofPattern("EEE, dd MMM yyyy", Locale.ENGLISH)
    private val MONTH_LABEL = DateTimeFormatter.ofPattern("MMMM yyyy", Locale.ENGLISH)
    private val SHORT_DAY = DateTimeFormatter.ofPattern("dd MMM", Locale.ENGLISH)
    private val WEEKDAY_SHORT = DateTimeFormatter.ofPattern("EEE", Locale.ENGLISH)

    @JvmStatic
    fun todayIso(): String = LocalDate.now().format(ISO_DATE)

    @JvmStatic
    fun nowTimestamp(): String = LocalDateTime.now().format(TIMESTAMP)

    /** True when [raw] is a real calendar date in `YYYY-MM-DD` form. */
    @JvmStatic
    fun isValidIsoDate(raw: String?): Boolean {
        if (raw.isNullOrBlank()) {
            return false
        }
        return try {
            LocalDate.parse(raw.trim(), ISO_DATE)
            true
        } catch (e: DateTimeParseException) {
            false
        }
    }

    @JvmStatic
    fun parseIsoDate(raw: String): LocalDate = LocalDate.parse(raw.trim(), ISO_DATE)

    /** Converts `2026-07-11` to something like `Sat, 11 Jul 2026`. */
    @JvmStatic
    fun formatForDisplay(isoDate: String?): String = try {
        parseIsoDate(isoDate!!).format(DISPLAY_DATE)
    } catch (e: RuntimeException) {
        isoDate ?: ""
    }

    /** Short label such as `11 Jul` used by chart axes. */
    @JvmStatic
    fun shortDay(isoDate: String?): String = try {
        parseIsoDate(isoDate!!).format(SHORT_DAY)
    } catch (e: RuntimeException) {
        isoDate ?: ""
    }

    /** Weekday label such as `Sat`. */
    @JvmStatic
    fun weekdayShort(isoDate: String?): String = try {
        parseIsoDate(isoDate!!).format(WEEKDAY_SHORT)
    } catch (e: RuntimeException) {
        ""
    }

    /** Monday of the week that contains [date]. */
    @JvmStatic
    fun startOfWeek(date: LocalDate): LocalDate =
        date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY))

    /** Sunday of the week that contains [date]. */
    @JvmStatic
    fun endOfWeek(date: LocalDate): LocalDate =
        date.with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY))

    @JvmStatic
    fun startOfMonth(date: LocalDate): LocalDate = date.withDayOfMonth(1)

    @JvmStatic
    fun endOfMonth(date: LocalDate): LocalDate = date.withDayOfMonth(date.lengthOfMonth())

    /** Every ISO date from [start] to [end] inclusive (both must be valid). */
    @JvmStatic
    fun isoDatesBetween(start: LocalDate, end: LocalDate): List<String> {
        val dates = ArrayList<String>()
        var cursor = start
        while (!cursor.isAfter(end)) {
            dates.add(cursor.format(ISO_DATE))
            cursor = cursor.plusDays(1)
        }
        return dates
    }

    /** Label such as `05 Jul - 11 Jul, 2026`. */
    @JvmStatic
    fun formatRange(start: LocalDate, end: LocalDate): String =
        start.format(SHORT_DAY) + " - " + end.format(SHORT_DAY) + ", " + end.year

    /** Label such as `July 2026`. */
    @JvmStatic
    fun formatMonth(date: LocalDate): String = date.format(MONTH_LABEL)
}
