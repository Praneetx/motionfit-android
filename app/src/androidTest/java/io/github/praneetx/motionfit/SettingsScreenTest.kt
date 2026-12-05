package io.github.praneetx.motionfit

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsOff
import androidx.compose.ui.test.assertIsOn
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.StepsRepository
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.services.ReminderScheduler
import io.github.praneetx.motionfit.utils.DateUtils
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** The Compose Settings destination: values, safe toggles and clear-data. */
@RunWith(AndroidJUnit4::class)
class SettingsScreenTest {

    @get:Rule
    val composeRule = createEmptyComposeRule()

    private lateinit var context: android.content.Context
    private lateinit var settingsRepository: SettingsRepository

    @Before
    fun resetData() {
        context = InstrumentationRegistry.getInstrumentation().targetContext
        assertTrue(DataResetRepository(context).clearAllData().isSuccess())
        settingsRepository = SettingsRepository(context)
        assertTrue(settingsRepository.setOnboardingCompleted(true).isSuccess())
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
        assertTrue(settingsRepository.saveReminder(false, 8, 0).isSuccess())
        ReminderScheduler.cancel(context)
    }

    @Test
    fun settingsTabShowsVersionAndNoBackControl() {
        launchSettings().use {
            composeRule.onNodeWithTag("settings_title").assertIsDisplayed()
            composeRule.onNodeWithTag("settings_version")
                .assertTextEquals("Version ${BuildConfig.VERSION_NAME}")
            composeRule.onNodeWithTag("settings_version").assertIsDisplayed()
            composeRule.onNodeWithTag("settings_auto_switch").assertIsOff()
            composeRule.onNodeWithTag("settings_reminder_switch").assertIsOff()
            composeRule.onNodeWithContentDescription(
                context.getString(R.string.action_back),
            ).assertDoesNotExist()
        }
    }

    @Test
    fun reminderToggleDisablesSafelyAndPersists() {
        assertTrue(settingsRepository.saveReminder(true, 8, 30).isSuccess())

        launchSettings().use {
            composeRule.onNodeWithTag("settings_reminder_switch").assertIsOn()
            composeRule.onNodeWithTag("settings_reminder_time").assertTextEquals("08:30")

            composeRule.onNodeWithTag("settings_reminder_toggle").performClick()

            composeRule.waitUntil(timeoutMillis = 5_000) {
                !settingsRepository.getSettings().isReminderEnabled
            }
            composeRule.onNodeWithTag("settings_reminder_switch").assertIsOff()
        }
    }

    @Test
    fun clearDataAsksBeforeDeletingAndCancelKeepsRows() {
        val today = DateUtils.todayIso()
        assertTrue(ActivityTrackingService.calibrate(context, today, 1234).isSuccess())

        launchSettings().use {
            composeRule.onNodeWithTag("settings_clear_data").performClick()
            composeRule.onNodeWithText(context.getString(R.string.settings_clear_title))
                .assertIsDisplayed()
            composeRule.onNodeWithTag("settings_clear_cancel").performClick()

            composeRule.onNodeWithTag("settings_clear_confirm").assertDoesNotExist()
            assertTrue(StepsRepository(context).getForDate(today) != null)
        }
    }

    @Test
    fun clearDataConfirmDeletesStepRows() {
        val today = DateUtils.todayIso()
        assertTrue(ActivityTrackingService.calibrate(context, today, 4321).isSuccess())

        launchSettings().use {
            composeRule.onNodeWithTag("settings_clear_data").performClick()
            composeRule.onNodeWithTag("settings_clear_confirm").performClick()

            composeRule.waitUntil(timeoutMillis = 10_000) {
                StepsRepository(context).getForDate(today) == null
            }
        }
    }

    private fun launchSettings(): ActivityScenario<MainActivity> {
        val scenario = ActivityScenario.launch(MainActivity::class.java)
        waitForTag("nav_settings")
        composeRule.onNodeWithTag("nav_settings").performClick()
        waitForTag("settings_version")
        return scenario
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
