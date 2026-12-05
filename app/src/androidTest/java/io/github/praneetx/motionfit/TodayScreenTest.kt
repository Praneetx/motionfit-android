package io.github.praneetx.motionfit

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.utils.DateUtils
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** Today's two step entry points both land on the Compose Steps detail. */
@RunWith(AndroidJUnit4::class)
class TodayScreenTest {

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
    fun editStepsButtonOpensStepsForSelectedDate() {
        ActivityScenario.launch(MainActivity::class.java).use {
            waitForTag("today_log_steps")
            composeRule.onNodeWithTag("today_log_steps").assertIsDisplayed().performClick()

            waitForTag("steps_value")
            composeRule.onNodeWithTag("steps_date").assertTextEquals(
                DateUtils.formatForDisplay(DateUtils.todayIso()),
            )
            composeRule.onNodeWithTag("steps_value").assertIsDisplayed()
        }
    }

    @Test
    fun emptyDayOffersLogStepsAction() {
        ActivityScenario.launch(MainActivity::class.java).use {
            waitForTag("today_empty_log_steps")
            composeRule.onNodeWithTag("today_empty_log_steps").assertIsDisplayed().performClick()
            waitForTag("steps_value")
            composeRule.onNodeWithTag("steps_value").assertIsDisplayed()
        }
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 5_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
