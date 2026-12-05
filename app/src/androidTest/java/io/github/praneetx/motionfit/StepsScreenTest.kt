package io.github.praneetx.motionfit

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextClearance
import androidx.compose.ui.test.performTextInput
import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** The Compose Steps detail: total, history, tracking card and manual dialog. */
@RunWith(AndroidJUnit4::class)
class StepsScreenTest {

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
    }

    @Test
    fun showsSelectedTotalAndHistoryRow() {
        val today = DateUtils.todayIso()
        assertTrue(ActivityTrackingService.calibrate(context, today, 4321).isSuccess())

        launchSteps().use {
            composeRule.onNodeWithTag("steps_value")
                .assertTextEquals(FormatUtils.intText(4321))
            composeRule.onNodeWithTag("steps_date").assertIsDisplayed()
            composeRule.onNodeWithTag("steps_history_list").assertIsDisplayed()
            composeRule.onNodeWithTag("steps_history_empty").assertDoesNotExist()
            composeRule.onNodeWithTag("steps_tracking_status").assertIsDisplayed()
            composeRule.onNodeWithTag("steps_manage_tracking").assertIsDisplayed()
        }
    }

    @Test
    fun emptyHistoryExplainsHowToLogSteps() {
        launchSteps().use {
            composeRule.onNodeWithTag("steps_history_empty").assertIsDisplayed()
            composeRule.onNodeWithTag("steps_history_list").assertDoesNotExist()
        }
    }

    @Test
    fun dialogRejectsEmptyValueAndSavesAValidTotal() {
        launchSteps().use {
            composeRule.onNodeWithTag("steps_add").performClick()
            composeRule.onNodeWithTag("steps_dialog_input").performTextClearance()
            composeRule.onNodeWithTag("steps_dialog_save").performClick()

            composeRule.onNodeWithText(
                context.getString(R.string.steps_error_empty),
            ).assertIsDisplayed()
            composeRule.onNodeWithTag("steps_dialog_save").assertIsDisplayed()

            composeRule.onNodeWithTag("steps_dialog_input").performTextInput("777")
            composeRule.onNodeWithTag("steps_dialog_save").performClick()

            waitForTagGone("steps_dialog_save")
            val saved = FormatUtils.intText(777)
            composeRule.waitUntil(timeoutMillis = 5_000) {
                composeRule.onAllNodes(hasTestTag("steps_value") and hasText(saved))
                    .fetchSemanticsNodes()
                    .isNotEmpty()
            }
            composeRule.onNodeWithTag("steps_value").assertTextEquals(saved)
        }
    }

    private fun launchSteps(): ActivityScenario<MainActivity> {
        val scenario = ActivityScenario.launch(MainActivity::class.java)
        waitForTag("today_log_steps")
        composeRule.onNodeWithTag("today_log_steps").performClick()
        waitForTag("steps_value")
        return scenario
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }

    private fun waitForTagGone(tag: String) {
        composeRule.waitUntil(timeoutMillis = 5_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isEmpty()
        }
    }
}
