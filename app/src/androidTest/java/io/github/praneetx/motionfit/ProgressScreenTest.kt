package io.github.praneetx.motionfit

import android.content.Context
import android.content.Intent

import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.unit.dp

import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.isDisplayed
import androidx.test.espresso.matcher.ViewMatchers.withId
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry

import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.StepsRepository
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.utils.DateUtils

import org.junit.After
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

import java.util.Locale

/**
 * Progress on the Compose route: a real empty state distinct from a load
 * error, chart TalkBack text naming the actual metric, seven-day step history
 * and 48dp mode segments.
 */
@RunWith(AndroidJUnit4::class)
class ProgressScreenTest {

    @get:Rule
    val composeRule = createEmptyComposeRule()

    private lateinit var context: Context
    private lateinit var stepsRepository: StepsRepository
    private lateinit var settingsRepository: SettingsRepository

    @Before
    fun resetData() {
        context = InstrumentationRegistry.getInstrumentation().targetContext
        assertTrue(DataResetRepository(context).clearAllData().isSuccess())
        settingsRepository = SettingsRepository(context)
        assertTrue(settingsRepository.setOnboardingCompleted(true).isSuccess())
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
        stepsRepository = StepsRepository(context)
    }

    @After
    fun stopTracking() {
        ActivityTrackingService.stop(context)
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
    }

    @Test
    fun emptyPeriodShowsEmptyCardNotAnError() {
        launchProgress().use {
            waitForTag("progress_empty_card")

            composeRule.onNodeWithTag("progress_empty_card").assertIsDisplayed()
            composeRule.onNodeWithTag("progress_error_card").assertDoesNotExist()
            composeRule.onNodeWithTag("progress_hero_card").assertDoesNotExist()
        }
    }

    @Test
    fun chartSummaryNamesStepsTotalAndBestDay() {
        assertTrue(stepsRepository.saveDailySteps(
            DateUtils.todayIso(), 1234, DailySteps.SOURCE_MANUAL).isSuccess())

        launchProgress().use {
            waitForTag("progress_steps_chart")

            val description = composeRule
                .onNodeWithTag("progress_steps_chart")
                .fetchSemanticsNode()
                .config[SemanticsProperties.ContentDescription]
                .joinToString(" ")
            assertTrue("chart summary must name the steps metric: $description",
                description.lowercase(Locale.ROOT).contains("steps chart"))
            assertTrue("chart summary must name the best day: $description",
                description.contains("Best day"))
            assertTrue("chart summary must include the total and best value: $description",
                description.contains("1,234"))
        }
    }

    @Test
    fun progressIsARootDestinationWithoutBackControl() {
        launchProgress().use {
            waitForTag("progress_period_label")

            composeRule.onNodeWithTag("progress_period_label").assertIsDisplayed()
            composeRule.onNodeWithTag("workout_edit_back").assertDoesNotExist()
        }
    }

    @Test
    fun modeSegmentsMeetMinimumTouchTarget() {
        launchProgress().use {
            waitForTag("progress_mode_daily")

            composeRule.onNodeWithTag("progress_mode_daily")
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
            composeRule.onNodeWithTag("progress_mode_weekly")
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
            composeRule.onNodeWithTag("progress_mode_monthly")
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
        }
    }

    @Test
    fun historyShowsSevenNewestRecordedDays() {
        val today = DateUtils.parseIsoDate(DateUtils.todayIso())
        for (daysAgo in 0 until 8) {
            val date = today.minusDays(daysAgo.toLong()).format(DateUtils.ISO_DATE)
            assertTrue(stepsRepository.saveDailySteps(
                date, 100 + daysAgo, DailySteps.SOURCE_MANUAL).isSuccess())
        }

        launchProgress().use {
            waitForTag("progress_history_list")

            composeRule.onAllNodesWithTag("progress_history_row").assertCountEquals(7)
            composeRule.onNodeWithTag("progress_history_empty").assertDoesNotExist()
            val newest = DateUtils.formatForDisplay(today.format(DateUtils.ISO_DATE))
            val newestDescription = context.getString(
                R.string.steps_history_row_description,
                newest,
                context.getString(R.string.steps_source_manual),
                "100",
            )
            composeRule.onNodeWithContentDescription(newestDescription).assertIsDisplayed()
        }
    }

    @Test
    fun emptyHistoryKeepsOneLogActionAndViewAll() {
        launchProgress().use {
            waitForTag("progress_history_empty")

            composeRule.onNodeWithTag("progress_history_empty").assertIsDisplayed()
            composeRule.onNodeWithTag("progress_history_list").assertDoesNotExist()
            composeRule.onNodeWithTag("progress_empty_steps")
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
            composeRule.onNodeWithTag("progress_history_view_all")
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
        }
    }

    @Test
    fun viewAllOpensStepsDetail() {
        launchProgress().use {
            waitForTag("progress_history_view_all")

            composeRule.onNodeWithTag("progress_history_view_all").performClick()

            onView(withId(R.id.stepsSelectedValue)).check(matches(isDisplayed()))
            onView(withId(R.id.btnBack)).check(matches(isDisplayed()))
        }
    }

    private fun launchProgress(): ActivityScenario<MainActivity> {
        val intent = Intent(context, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_OPEN_PROGRESS, true)
        return ActivityScenario.launch(intent)
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
