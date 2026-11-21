package io.github.praneetx.motionfit.services

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.util.Log

import java.util.Calendar

/**
 * Schedules the single daily reminder alarm.
 *
 * An **inexact** alarm is used on purpose: it needs no special exact-alarm
 * permission and is friendlier to battery life. The trade-off (the notification
 * can be delivered a little late) is documented in docs/limitations.md.
 */
object ReminderScheduler {

    const val ACTION_REMINDER = "io.github.praneetx.motionfit.action.REMINDER"

    private const val REQUEST_CODE = 2001
    private const val TAG = "ReminderScheduler"

    /** Schedules the next occurrence of the daily reminder. */
    @JvmStatic
    fun schedule(context: Context, hour: Int, minute: Int) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager?
        if (alarmManager == null) {
            Log.w(TAG, "AlarmManager unavailable")
            return
        }
        val operation = buildPendingIntent(context)
        val triggerAt = nextTriggerMillis(hour, minute)
        // setAndAllowWhileIdle survives Doze; it is inexact, so no permission needed.
        alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, operation)
        Log.i(TAG, "Next reminder scheduled for $triggerAt")
    }

    /** Cancels any pending reminder. */
    @JvmStatic
    fun cancel(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager?
        if (alarmManager == null) {
            return
        }
        val operation = buildPendingIntent(context)
        alarmManager.cancel(operation)
        operation.cancel()
    }

    private fun buildPendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, ReminderReceiver::class.java)
        intent.action = ACTION_REMINDER
        return PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /** Epoch millis for the next time-of-day occurrence (today or tomorrow). */
    private fun nextTriggerMillis(hour: Int, minute: Int): Long {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, hour)
        calendar.set(Calendar.MINUTE, minute)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        if (calendar.timeInMillis <= System.currentTimeMillis()) {
            calendar.add(Calendar.DAY_OF_YEAR, 1)
        }
        return calendar.timeInMillis
    }
}
