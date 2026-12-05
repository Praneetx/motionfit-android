package io.github.praneetx.motionfit

import android.content.Context
import android.content.Intent

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextReplacement

import androidx.test.core.app.ActivityScenario
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry

import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.WorkoutRepository
import io.github.praneetx.motionfit.utils.DateUtils

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Task 15 checks exact Running metadata without changing manual workout
 * display, now on the Compose editor route.
 */
@RunWith(AndroidJUnit4::class)
class WorkoutRunningMetadataTest {

    @get:Rule
    val composeRule = createEmptyComposeRule()

    private lateinit var context: Context
    private lateinit var workoutRepository: WorkoutRepository

    @Before
    fun resetData() {
        context = InstrumentationRegistry.getInstrumentation().targetContext
        assertTrue(DataResetRepository(context).clearAllData().isSuccess())
        assertTrue(SettingsRepository(context).setOnboardingCompleted(true).isSuccess())
        workoutRepository = WorkoutRepository(context)
    }

    @Test
    fun detailsShowReadOnlyRunMetrics() {
        val running = insertRunningWorkout()

        launchEditor(running.id).use {
            waitForTag("workout_edit_recorded_card")

            composeRule.onNodeWithTag("workout_edit_recorded_card").assertIsDisplayed()
            composeRule.onNodeWithTag("workout_edit_recorded_duration")
                .assertTextEquals("02:05")
            composeRule.onNodeWithTag("workout_edit_recorded_steps")
                .assertTextEquals("1,234")
        }
    }

    @Test
    fun editingOtherFieldsPreservesExactRunMetrics() {
        val running = insertRunningWorkout()

        launchEditor(running.id).use {
            waitForTag("workout_edit_notes")

            composeRule.onNodeWithTag("workout_edit_notes")
                .performTextReplacement("Evening run")
            composeRule.onNodeWithTag("workout_edit_save").performClick()

            composeRule.waitUntil(timeoutMillis = 10_000) {
                workoutRepository.getById(running.id)?.notes == "Evening run"
            }
            val saved = workoutRepository.getById(running.id)
            assertNotNull(saved)
            assertEquals(Integer.valueOf(125), saved!!.durationSeconds)
            assertEquals(Integer.valueOf(1234), saved.stepCount)
            assertEquals("Evening run", saved.notes)
        }
    }

    @Test
    fun changingWholeMinutesResetsSecondsButPreservesSteps() {
        val running = insertRunningWorkout()

        launchEditor(running.id).use {
            waitForTag("workout_edit_duration")

            composeRule.onNodeWithTag("workout_edit_duration")
                .performTextReplacement("4")
            composeRule.onNodeWithTag("workout_edit_save").performClick()

            composeRule.waitUntil(timeoutMillis = 10_000) {
                workoutRepository.getById(running.id)?.durationMinutes == 4
            }
            val saved = workoutRepository.getById(running.id)
            assertNotNull(saved)
            assertEquals(4, saved!!.durationMinutes)
            assertEquals(
                "A manual whole-minute change becomes the new exact duration",
                Integer.valueOf(240),
                saved.durationSeconds,
            )
            assertEquals(
                "Steps stay read-only until an explicit edit feature exists",
                Integer.valueOf(1234),
                saved.stepCount,
            )
        }
    }

    @Test
    fun manualWorkoutDetailsDoNotShowRunMetrics() {
        val manual = Workout("Yoga", DateUtils.todayIso(), 30, null)
        assertTrue(workoutRepository.insert(manual).isSuccess())

        launchEditor(manual.id).use {
            waitForTag("workout_edit_save")

            composeRule.onNodeWithTag("workout_edit_recorded_card").assertDoesNotExist()
        }
    }

    private fun insertRunningWorkout(): Workout {
        val running = Workout("Running", DateUtils.todayIso(), 3, null)
        running.durationSeconds = 125
        running.stepCount = 1234
        assertTrue(workoutRepository.insert(running).isSuccess())
        val saved = workoutRepository.getById(running.id)
        assertNotNull(saved)
        return saved!!
    }

    private fun launchEditor(workoutId: Long): ActivityScenario<MainActivity> {
        val intent = Intent(context, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_OPEN_WORKOUT, workoutId)
        return ActivityScenario.launch(intent)
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
