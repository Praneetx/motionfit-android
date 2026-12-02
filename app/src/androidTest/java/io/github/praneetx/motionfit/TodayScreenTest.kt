package io.github.praneetx.motionfit

import android.view.ContextThemeWrapper
import android.view.LayoutInflater
import android.widget.TextView
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.isDisplayed
import androidx.test.espresso.matcher.ViewMatchers.withId
import androidx.test.espresso.matcher.ViewMatchers.withText
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import io.github.praneetx.motionfit.activities.MainActivity
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.utils.DateUtils
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Today is the first Compose screen: these checks cover its two step entry
 * points. The Steps detail screen is still View-based until its Compose phase,
 * so its large-number autosize assertion is kept here.
 */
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

            onView(withId(R.id.stepsSelectedDate)).check(
                matches(withText(DateUtils.formatForDisplay(DateUtils.todayIso()))),
            )
            onView(withId(R.id.stepsSelectedValue)).check(matches(isDisplayed()))
        }
    }

    @Test
    fun emptyDayOffersLogStepsAction() {
        ActivityScenario.launch(MainActivity::class.java).use {
            waitForTag("today_empty_log_steps")
            composeRule.onNodeWithTag("today_empty_log_steps").assertIsDisplayed().performClick()
            onView(withId(R.id.stepsSelectedValue)).check(matches(isDisplayed()))
        }
    }

    @Test
    fun stepsDetailTotalKeepsAutosize() {
        val themed = ContextThemeWrapper(context, R.style.Theme_Motionfit)
        val steps = LayoutInflater.from(themed).inflate(R.layout.activity_steps, null, false)
        val selectedValue = steps.findViewById<TextView>(R.id.stepsSelectedValue)
        assertEquals(
            "Steps selected total must autosize",
            TextView.AUTO_SIZE_TEXT_TYPE_UNIFORM,
            selectedValue.autoSizeTextType,
        )
        assertTrue(
            "Steps selected autosize range must be usable",
            selectedValue.autoSizeMaxTextSize > selectedValue.autoSizeMinTextSize,
        )
    }

    private fun waitForTag(tag: String) {
        composeRule.waitUntil(timeoutMillis = 5_000) {
            composeRule.onAllNodesWithTag(tag).fetchSemanticsNodes().isNotEmpty()
        }
    }
}
