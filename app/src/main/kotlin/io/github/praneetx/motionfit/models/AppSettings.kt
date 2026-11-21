package io.github.praneetx.motionfit.models

/**
 * Local reminder preferences, stored in the `app_settings` table.
 */
class AppSettings @JvmOverloads constructor(
    var isReminderEnabled: Boolean = false,
    var reminderHour: Int = 0,
    var reminderMinute: Int = 0,
    var isAutoStepsEnabled: Boolean = false,
    var isOnboardingCompleted: Boolean = false,
)
