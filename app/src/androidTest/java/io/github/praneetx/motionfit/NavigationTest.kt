package io.github.praneetx.motionfit

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithContentDescription
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.Espresso.pressBack
import androidx.test.espresso.action.ViewActions.click
import androidx.test.espresso.assertion.ViewAssertions.doesNotExist
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.isDisplayed
import androidx.test.espresso.matcher.ViewMatchers.withId
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import org.junit.After
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Checks the five-destination navigation and the Steps detail screen. Steps is
 * reached from Today and Progress, and must never become a bottom-bar tab.
 */
@RunWith(AndroidJUnit4::class)
class NavigationTest {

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

    @After
    fun stopTracking() {
        ActivityTrackingService.stop(context)
        assertTrue(settingsRepository.setAutoStepsEnabled(false).isSuccess())
    }

    @Test
    fun navHasTodayWorkoutsRunProgressSettingsAndNoStepsTab() {
        ActivityScenario.launch(MainActivity::class.java).use {
            TopDestination.entries.forEach { destination ->
                composeRule.onNodeWithTag(destination.testTag).assertIsDisplayed()
            }
            composeRule.onNodeWithContentDescription("Steps").assertDoesNotExist()
        }
    }

    @Test
    fun runTabOpensRunningScreen() {
        ActivityScenario.launch(MainActivity::class.java).use {
            composeRule.onNodeWithTag("nav_run").performClick()
            composeRule.waitUntil(timeoutMillis = 5_000) {
                composeRule.onAllNodesWithTag("running_timer").fetchSemanticsNodes().isNotEmpty()
            }
            composeRule.onNodeWithTag("running_timer").assertIsDisplayed()
            pressBack()
        }
    }

    @Test
    fun stepsDetailHasVisibleBackAndNoFloatingNav() {
        ActivityScenario.launch(MainActivity::class.java).use {
            composeRule.waitUntil(timeoutMillis = 5_000) {
                composeRule.onAllNodesWithTag("today_log_steps").fetchSemanticsNodes().isNotEmpty()
            }
            composeRule.onNodeWithTag("today_log_steps").performClick()

            onView(withId(R.id.btnBack)).check(matches(isDisplayed()))
            onView(withId(R.id.floatingNav)).check(doesNotExist())
            onView(withId(R.id.stepsSelectedValue)).check(matches(isDisplayed()))

            onView(withId(R.id.btnBack)).perform(click())
            composeRule.waitForIdle()
            composeRule.onNodeWithTag("nav_today").assertIsDisplayed()
        }
    }

    @Test
    fun progressCanReachStepsDetail() {
        val intent = android.content.Intent(context, MainActivity::class.java)
            .putExtra(MainActivity.EXTRA_OPEN_PROGRESS, true)
        ActivityScenario.launch<MainActivity>(intent).use {
            composeRule.waitUntil(timeoutMillis = 10_000) {
                composeRule.onAllNodesWithTag("progress_history_view_all")
                    .fetchSemanticsNodes().isNotEmpty()
            }
            composeRule.onNodeWithTag("progress_history_view_all").performClick()

            onView(withId(R.id.stepsSelectedValue)).check(matches(isDisplayed()))
            onView(withId(R.id.btnBack)).check(matches(isDisplayed()))
            onView(withId(R.id.floatingNav)).check(doesNotExist())
            pressBack()
        }
    }
}
