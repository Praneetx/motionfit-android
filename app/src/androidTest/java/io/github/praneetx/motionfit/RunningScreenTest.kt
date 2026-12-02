package io.github.praneetx.motionfit

import android.content.Context
import android.content.Intent
import android.os.SystemClock

import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo

import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry

import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.RunningSessionRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.WorkoutRepository
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.utils.DateUtils

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Task 13 Running screen checks on the Compose route.
 *
 * <p>The emulator has no step counter, so these tests exercise the legal
 * timer-only path. Real sensor readings, notification appearance, process death
 * and reboot recovery remain manual/physical-device rows.</p>
 */
@RunWith(AndroidJUnit4::class)
class RunningScreenTest {

    @get:Rule
    val composeRule = createEmptyComposeRule()

    private lateinit var context: Context
    private lateinit var settingsRepository: SettingsRepository
    private lateinit var sessionRepository: RunningSessionRepository
    private lateinit var workoutRepository: WorkoutRepository

    @Before
    fun resetData() {
        context = InstrumentationRegistry.getInstrumentation().targetContext
        assertTrue(DataResetRepository(context).clearAllData().isSuccess())
        settingsRepository = SettingsRepository(context)
        sessionRepository = RunningSessionRepository(context)
        workoutRepository = WorkoutRepository(context)
        assertTrue(settingsRepository.setOnboardingCompleted(true).isSuccess())
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
    }

    @After
    fun stopTracking() {
        ActivityTrackingService.stop(context)
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
    }

    @Test
    fun readyScreenShowsTimerStartPlaceholdersAndStatusCard() {
        launchRun().use {
            waitForEnabled("running_start")

            composeRule.onNodeWithTag("running_timer").assertTextEquals("00:00")
            composeRule.onNodeWithTag("running_steps").assertTextEquals("-")
            composeRule.onNodeWithTag("running_cadence").assertTextEquals("-")
            composeRule.onNodeWithTag("running_status_card")
                .performScrollTo()
                .assertIsDisplayed()

            // Explanatory copy may mention why these metrics do not exist, but
            // there must be no actual distance, pace or calorie field.
            composeRule.onNodeWithText("Distance").assertDoesNotExist()
            composeRule.onNodeWithText("Pace").assertDoesNotExist()
            composeRule.onNodeWithText("Calories").assertDoesNotExist()
        }
    }

    @Test
    fun stopConfirmationSavesExactlyOneRunningWorkout() {
        launchRun().use {
            waitForEnabled("running_start")
            composeRule.onNodeWithTag("running_start").performClick()
            waitForEnabled("running_pause_resume")

            composeRule.onNodeWithTag("running_stop").performClick()
            composeRule.onNodeWithText(context.getString(R.string.running_stop_confirm_title))
                .assertIsDisplayed()
            composeRule.onNodeWithText(context.getString(R.string.running_confirm_button))
                .performClick()

            waitForTag("running_summary_card")
            composeRule.onNodeWithText(context.getString(R.string.running_saved_title))
                .assertIsDisplayed()

            val workouts: List<Workout> = workoutRepository.getForDate(DateUtils.todayIso())
            assertEquals("Stop must save exactly one Running workout", 1, workouts.size)
            assertEquals("Running", workouts[0].workoutType)
            assertNull(
                "The durable session must be removed after saving",
                sessionRepository.getSession(),
            )
        }
    }

    @Test
    fun interruptedSessionShowsRecoveryActionsInsteadOfAutoResume() {
        val startedElapsed = (SystemClock.elapsedRealtime() - 60_000L).coerceAtLeast(0L)
        assertTrue(
            sessionRepository.start(
                DateUtils.nowTimestamp(),
                startedElapsed,
                -1,
                200L,
            ).isSuccess(),
        )
        assertTrue(sessionRepository.update(startedElapsed + 30_000L, 20, 220L).isSuccess())
        assertTrue(sessionRepository.markInterruptedAfterReboot().isSuccess())

        launchRun().use {
            waitForEnabled("running_recovery_resume")

            composeRule.onNodeWithTag("running_recovery_card")
                .performScrollTo()
                .assertIsDisplayed()
            composeRule.onNodeWithTag("running_recovery_resume")
                .performScrollTo()
                .assertIsDisplayed()
            composeRule.onNodeWithTag("running_recovery_finish")
                .performScrollTo()
                .assertIsDisplayed()
            composeRule.onNodeWithTag("running_recovery_discard")
                .performScrollTo()
                .assertIsDisplayed()
            composeRule.onNodeWithTag("running_start").assertDoesNotExist()
        }
    }

    private fun launchRun(): ActivityScenario<MainActivity> {
        val intent = Intent(context, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_OPEN_RUN, true)
        return ActivityScenario.launch(intent)
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }

    private fun waitForEnabled(tag: String) {
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().any { node ->
                node.config.getOrNull(SemanticsProperties.Disabled) == null
            }
        }
    }
}
