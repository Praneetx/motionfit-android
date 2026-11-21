package io.github.praneetx.motionfit.repositories

import android.content.Context
import android.database.sqlite.SQLiteException
import android.util.Log

import dagger.hilt.android.qualifiers.ApplicationContext

import io.github.praneetx.motionfit.database.AppSettingEntity
import io.github.praneetx.motionfit.database.AppSettingsDao
import io.github.praneetx.motionfit.database.DatabaseContract
import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.models.AppSettings
import io.github.praneetx.motionfit.utils.OperationResult

import javax.inject.Inject
import javax.inject.Singleton

/**
 * Read/write access to the key/value `app_settings` table. Missing keys simply
 * fall back to the documented default values.
 */
@Singleton
class SettingsRepository @Inject constructor(
    @ApplicationContext context: Context,
    private val settingsDao: AppSettingsDao,
) {

    /** Source-compatible constructor for tests and legacy call sites. */
    constructor(context: Context) : this(
        context.applicationContext,
        MotionfitDatabase.getInstance(context).appSettingsDao(),
    )

    fun getSettings(): AppSettings {
        val settings = AppSettings(
            DatabaseContract.DEFAULT_REMINDER_ENABLED,
            DatabaseContract.DEFAULT_REMINDER_HOUR,
            DatabaseContract.DEFAULT_REMINDER_MINUTE,
        )
        try {
            for (entity in settingsDao.getAll()) {
                applySetting(settings, entity.key, entity.value)
            }
        } catch (e: SQLiteException) {
            Log.e(TAG, "getSettings failed", e)
        }
        return settings
    }

    /** Saves the reminder preference set in a single transaction. */
    fun saveReminder(enabled: Boolean, hour: Int, minute: Int): OperationResult {
        if (hour < 0 || hour > 23) {
            return OperationResult.error("Reminder hour must be between 0 and 23.")
        }
        if (minute < 0 || minute > 59) {
            return OperationResult.error("Reminder minute must be between 0 and 59.")
        }
        return try {
            settingsDao.upsertAll(
                listOf(
                    setting(DatabaseContract.SETTING_REMINDER_ENABLED, enabled.toString()),
                    setting(DatabaseContract.SETTING_REMINDER_HOUR, hour.toString()),
                    setting(DatabaseContract.SETTING_REMINDER_MINUTE, minute.toString()),
                )
            )
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "saveReminder failed", e)
            OperationResult.error("Could not save reminder settings. Please try again.")
        }
    }

    fun isAutoStepsEnabled(): Boolean = getSettings().isAutoStepsEnabled

    /** Opts the user into or out of automatic daily step counting. */
    fun setAutoStepsEnabled(enabled: Boolean): OperationResult =
        saveBooleanSetting(DatabaseContract.SETTING_AUTO_STEPS_ENABLED, enabled)

    fun isOnboardingCompleted(): Boolean = getSettings().isOnboardingCompleted

    /** Records whether the one-time V2 onboarding has been shown/finished. */
    fun setOnboardingCompleted(completed: Boolean): OperationResult =
        saveBooleanSetting(DatabaseContract.SETTING_ONBOARDING_COMPLETED, completed)

    private fun saveBooleanSetting(key: String, value: Boolean): OperationResult {
        return try {
            settingsDao.upsertAll(listOf(setting(key, value.toString())))
            OperationResult.ok()
        } catch (e: SQLiteException) {
            Log.e(TAG, "Saving setting $key failed", e)
            OperationResult.error("Could not save settings. Please try again.")
        }
    }

    private companion object {
        private const val TAG = "SettingsRepository"

        private fun setting(key: String, value: String): AppSettingEntity =
            AppSettingEntity(key, value)

        private fun applySetting(settings: AppSettings, key: String?, value: String?) {
            if (key == null) {
                return
            }
            try {
                when (key) {
                    DatabaseContract.SETTING_REMINDER_ENABLED ->
                        settings.isReminderEnabled = "true".equals(value, ignoreCase = true)

                    DatabaseContract.SETTING_REMINDER_HOUR ->
                        settings.reminderHour = clamp(Integer.parseInt(value.orEmpty()), 0, 23)

                    DatabaseContract.SETTING_REMINDER_MINUTE ->
                        settings.reminderMinute = clamp(Integer.parseInt(value.orEmpty()), 0, 59)

                    DatabaseContract.SETTING_AUTO_STEPS_ENABLED ->
                        settings.isAutoStepsEnabled = "true".equals(value, ignoreCase = true)

                    DatabaseContract.SETTING_ONBOARDING_COMPLETED ->
                        settings.isOnboardingCompleted = "true".equals(value, ignoreCase = true)

                    else -> Unit
                }
            } catch (e: NumberFormatException) {
                Log.w(TAG, "Ignoring malformed setting value for key $key")
            }
        }

        private fun clamp(value: Int, min: Int, max: Int): Int = Math.max(min, Math.min(max, value))
    }
}
