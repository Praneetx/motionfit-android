package io.github.praneetx.motionfit

import android.content.Context
import android.content.Intent

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertHeightIsAtLeast
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.compose.ui.unit.dp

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
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Workouts history checks on the Compose route: the empty state is not a load
 * error, the row actions stay reachable and a delete really removes the row.
 */
@RunWith(AndroidJUnit4::class)
class WorkoutsScreenTest {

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
    fun emptyStateIsDistinctFromLoadError() {
        launchWorkouts().use {
            waitForTag("workouts_empty")

            composeRule.onNodeWithTag("workouts_empty").assertIsDisplayed()
            composeRule.onNodeWithTag("workouts_list_card").assertIsDisplayed()
            composeRule.onNodeWithTag("workouts_error_card").assertDoesNotExist()
        }
    }

    @Test
    fun emptyStateOffersOneAddAction() {
        launchWorkouts().use {
            waitForTag("workouts_empty")

            composeRule.onNodeWithTag("workouts_empty_add").assertIsDisplayed().performClick()

            composeRule.onNodeWithText(context.getString(R.string.title_add_workout))
                .assertIsDisplayed()
        }
    }

    @Test
    fun rowsShowBuiltMetaAndReachableDeleteAction() {
        val date = DateUtils.todayIso()
        assertTrue(workoutRepository.insert(Workout("Running", date, 30, null)).isSuccess())

        launchWorkouts().use {
            waitForTag("workouts_list_card")

            val displayDate = DateUtils.formatForDisplay(date)
            val expectedMeta = context.getString(
                R.string.workout_row_meta,
                displayDate,
                context.getString(R.string.workout_duration_value, 30),
            )
            composeRule.onNodeWithText(expectedMeta).performScrollTo().assertIsDisplayed()

            composeRule
                .onNodeWithContentDescription(
                    context.getString(
                        R.string.workout_delete_action_description,
                        "Running",
                        displayDate,
                    ),
                )
                .performScrollTo()
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
        }
    }

    @Test
    fun deleteActionRemovesTheWorkout() {
        val date = DateUtils.todayIso()
        val workout = Workout("Running", date, 30, null)
        assertTrue(workoutRepository.insert(workout).isSuccess())

        launchWorkouts().use {
            waitForTag("workouts_list_card")

            composeRule
                .onNodeWithContentDescription(
                    context.getString(
                        R.string.workout_delete_action_description,
                        "Running",
                        DateUtils.formatForDisplay(date),
                    ),
                )
                .performScrollTo()
                .performClick()

            composeRule.onNodeWithText(context.getString(R.string.workout_delete_title))
                .assertIsDisplayed()
            composeRule.onNodeWithTag("workouts_delete_confirm").performClick()

            composeRule.waitUntil(timeoutMillis = 10_000) {
                workoutRepository.getAll().isEmpty()
            }
            assertTrue(workoutRepository.getAll().isEmpty())
        }
    }

    @Test
    fun workoutsIsARootDestinationWithoutBackControl() {
        launchWorkouts().use {
            waitForTag("workouts_title")

            composeRule.onNodeWithTag("workouts_title").assertIsDisplayed()
            composeRule.onNodeWithTag("workout_edit_back").assertDoesNotExist()
        }
    }

    @Test
    fun editorKeepsLabelledInputsAndA48dpBackAction() {
        launchEditor(0L).use {
            waitForTag("workout_edit_save")

            composeRule.onNodeWithText(context.getString(R.string.workout_duration_label))
                .assertIsDisplayed()
            composeRule.onNodeWithText(context.getString(R.string.workout_notes_field))
                .assertIsDisplayed()
            composeRule.onNodeWithTag("workout_edit_duration").assertIsDisplayed()
            composeRule.onNodeWithTag("workout_edit_notes").assertIsDisplayed()
            composeRule.onNodeWithTag("workout_edit_back")
                .assertIsDisplayed()
                .assertHeightIsAtLeast(48.dp)
        }
    }

    private fun launchWorkouts(): ActivityScenario<MainActivity> {
        val intent = Intent(context, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_OPEN_WORKOUTS, true)
        return ActivityScenario.launch(intent)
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
