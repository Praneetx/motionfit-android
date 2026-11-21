package io.github.praneetx.motionfit.services

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

import io.github.praneetx.motionfit.di.AppRepositoriesEntryPoint

/**
 * Restores work that Android alarms/services cannot preserve across a reboot.
 *
 * The reminder is re-scheduled when enabled. Any in-progress run is frozen and
 * marked interrupted so the UI can offer Resume / Finish / Discard with the last
 * recorded duration. Automatic daily tracking is started best-effort only when
 * the user enabled it and all foreground requirements are already present; a
 * blocked background start is caught and reported through the normal status.
 */
class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null || Intent.ACTION_BOOT_COMPLETED != intent.action) {
            return
        }
        val repositories = AppRepositoriesEntryPoint.from(context)
        val settings = repositories.settingsRepository().getSettings()
        if (settings.isReminderEnabled) {
            ReminderScheduler.schedule(context, settings.reminderHour, settings.reminderMinute)
        }

        // No live process can own a session after a reboot; freeze the persisted
        // duration so the new boot's uptime is never added to the run.
        repositories.runningSessionRepository().markInterruptedAfterReboot()

        if (settings.isAutoStepsEnabled) {
            ActivityTrackingService.startFromBoot(context)
        }
    }
}
