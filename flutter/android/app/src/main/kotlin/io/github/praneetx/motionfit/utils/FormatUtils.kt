package io.github.praneetx.motionfit.utils

import java.text.NumberFormat
import java.util.Locale

/**
 * Small formatting helpers so numbers look friendly (for example `8,000`
 * instead of `8000`) without repeating NumberFormat code everywhere.
 */
object FormatUtils {

    @JvmStatic
    fun intText(value: Int): String =
        NumberFormat.getIntegerInstance(Locale.getDefault()).format(value)

    @JvmStatic
    fun longText(value: Long): String =
        NumberFormat.getIntegerInstance(Locale.getDefault()).format(value)

    /** Formats a 24-hour time such as `18:05`. */
    @JvmStatic
    fun timeText(hour: Int, minute: Int): String =
        String.format(Locale.getDefault(), "%02d:%02d", hour, minute)

    /**
     * Formats an elapsed duration as `mm:ss`, or `h:mm:ss` after an hour. Only
     * complete seconds are shown; a negative duration becomes zero.
     */
    @JvmStatic
    fun clockText(durationMs: Long): String {
        val totalSeconds = durationMs.coerceAtLeast(0L) / 1000L
        val hours = totalSeconds / 3600L
        val minutes = (totalSeconds % 3600L) / 60L
        val seconds = totalSeconds % 60L
        if (hours > 0L) {
            return String.format(Locale.getDefault(), "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String.format(Locale.getDefault(), "%02d:%02d", minutes, seconds)
    }

    /** A TalkBack-friendly duration such as `12 minutes 5 seconds`. */
    @JvmStatic
    fun durationSpokenText(durationMs: Long): String {
        val totalSeconds = durationMs.coerceAtLeast(0L) / 1000L
        val hours = totalSeconds / 3600L
        val minutes = (totalSeconds % 3600L) / 60L
        val seconds = totalSeconds % 60L
        val text = StringBuilder()
        if (hours > 0L) {
            text.append(hours).append(if (hours == 1L) " hour " else " hours ")
        }
        if (minutes > 0L || hours > 0L) {
            text.append(minutes).append(if (minutes == 1L) " minute " else " minutes ")
        }
        text.append(seconds).append(if (seconds == 1L) " second" else " seconds")
        return text.toString()
    }
}
