package io.github.praneetx.motionfit

import androidx.compose.ui.test.assert
import androidx.compose.ui.test.assertIsDisplayed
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
import io.github.praneetx.motionfit.repositories.GoalRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Task 11 first-run checks.
 *
 * <p>The permission dialogs themselves are intentionally not automated: they
 * depend on system UI and are reported as manual/NOT RUN. These tests cover the
 * skippable flow, persistence and the no-data-loss guarantee.</p>
 */
@RunWith(AndroidJUnit4::class)
class OnboardingTest {

    @get:Rule
    val composeRule = createEmptyComposeRule()

    private lateinit var settingsRepository: SettingsRepository
    private lateinit var goalRepository: GoalRepository

    @Before
    fun resetData() {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        assertTrue(DataResetRepository(context).clearAllData().isSuccess())
        settingsRepository = SettingsRepository(context)
        goalRepository = GoalRepository(context)
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
    }

    @Test
    fun firstRunShowsExplanationThenSkipReachesMain() {
        assertFalse(
            "A fresh install must start with onboarding incomplete",
            settingsRepository.isOnboardingCompleted(),
        )

        ActivityScenario.launch(MainActivity::class.java).use {
            waitForTag("onboarding_title")
            composeRule.onNodeWithTag("onboarding_title").assertIsDisplayed()
            composeRule.onNodeWithText(
                InstrumentationRegistry.getInstrumentation()
                    .targetContext.getString(R.string.onboarding_welcome_title),
            ).assertIsDisplayed()

            composeRule.onNodeWithTag("onboarding_skip").performClick()

            waitForTagGone("onboarding_title")
            waitForTag("today_log_steps")
        }

        composeRule.waitUntil(timeoutMillis = 5_000) {
            settingsRepository.isOnboardingCompleted()
        }
    }

    @Test
    fun existingV1GoalValuesAreShownAndSkipDoesNotResetThem() {
        assertTrue(goalRepository.saveGoal(4321, 17).isSuccess())

        ActivityScenario.launch(MainActivity::class.java).use {
            waitForTag("onboarding_step_input")
            composeRule.waitUntil(timeoutMillis = 10_000) {
                composeRule.onAllNodes(
                    hasTestTag("onboarding_step_input") and hasText("4321"),
                ).fetchSemanticsNodes().isNotEmpty()
            }
            composeRule.onNodeWithTag("onboarding_step_input").assert(hasText("4321"))
            composeRule.onNodeWithTag("onboarding_minutes_input").assert(hasText("17"))

            composeRule.onNodeWithTag("onboarding_skip").performClick()
            waitForTagGone("onboarding_title")
        }

        val goal = goalRepository.getGoal()
        assertEquals("Existing V1 goals must survive onboarding", 4321, goal.dailyStepGoal)
        assertEquals(
            "Existing V1 goals must survive onboarding",
            17,
            goal.dailyWorkoutMinutesGoal,
        )
        assertTrue(settingsRepository.isOnboardingCompleted())
    }

    @Test
    fun finishSavesTheShownGoalsAndReturnsToToday() {
        ActivityScenario.launch(MainActivity::class.java).use {
            waitForPopulated("onboarding_step_input", "8000")
            composeRule.onNodeWithTag("onboarding_step_input").performTextClearance()
            composeRule.onNodeWithTag("onboarding_step_input").performTextInput("6000")
            composeRule.onNodeWithTag("onboarding_minutes_input").performTextClearance()
            composeRule.onNodeWithTag("onboarding_minutes_input").performTextInput("45")

            composeRule.onNodeWithTag("onboarding_finish").performClick()
            waitForTagGone("onboarding_title")
            waitForTag("today_log_steps")
        }

        val goal = goalRepository.getGoal()
        assertEquals(6000, goal.dailyStepGoal)
        assertEquals(45, goal.dailyWorkoutMinutesGoal)
        assertTrue(settingsRepository.isOnboardingCompleted())
    }

    @Test
    fun invalidValueBlocksFinishAndKeepsOnboardingOpen() {
        ActivityScenario.launch(MainActivity::class.java).use {
            waitForPopulated("onboarding_step_input", "8000")
            composeRule.onNodeWithTag("onboarding_step_input").performTextClearance()
            composeRule.onNodeWithTag("onboarding_step_input").performTextInput("0")

            composeRule.onNodeWithTag("onboarding_finish").performClick()

            composeRule.onNodeWithTag("onboarding_title").assertIsDisplayed()
            composeRule.onNodeWithText(
                InstrumentationRegistry.getInstrumentation()
                    .targetContext.getString(R.string.goals_invalid),
            ).assertIsDisplayed()
            assertFalse(
                "A rejected finish must not mark onboarding complete",
                settingsRepository.isOnboardingCompleted(),
            )
        }
    }

    private fun waitForPopulated(tag: String, text: String) {
        waitForTag(tag)
        composeRule.waitUntil(timeoutMillis = 10_000) {
            composeRule.onAllNodes(hasTestTag(tag) and hasText(text))
                .fetchSemanticsNodes()
                .isNotEmpty()
        }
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
