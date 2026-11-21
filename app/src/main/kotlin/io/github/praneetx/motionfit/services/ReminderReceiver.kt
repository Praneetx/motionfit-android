package io.github.praneetx.motionfit.services

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

import io.github.praneetx.motionfit.di.AppRepositoriesEntryPoint

/**
 * Fires at the scheduled reminder time: shows the notification and immediately
 * schedules the next day's reminder (a single self-rescheduling alarm is more
 * predictable than a repeating alarm that Android may drift).
 */
class ReminderReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent?) {
        val settings = AppRepositoriesEntryPoint.from(context)
            .settingsRepository().getSettings()
        if (!settings.isReminderEnabled) {
            // The user turned reminders off between scheduling and delivery.
            return
        }
        NotificationHelper.showReminder(context, false)
        ReminderScheduler.schedule(context, settings.reminderHour, settings.reminderMinute)
    }
}
