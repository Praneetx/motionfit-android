package io.github.praneetx.motionfit

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.dp
import androidx.test.ext.junit.runners.AndroidJUnit4
import io.github.praneetx.motionfit.models.DashboardData
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.screens.today.TodayContent
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.viewmodels.DashboardViewModel
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Renders Today at the 360dp / 1.3x font-scale worst case. The hero total uses
 * Compose autosize and the nav labels autosize between 12sp and 11sp, so every
 * node must still lay out and remain visible.
 */
@RunWith(AndroidJUnit4::class)
class TodayLayoutTest {

    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun todayAndNavFitAt360dpAnd13xFontScale() {
        val workouts = listOf(
            Workout("Running", "2026-11-20", 32, null).apply {
                durationSeconds = 1945
                stepCount = 4321
            },
        )
        val data = DashboardData(
            "2026-11-21",
            9_999_999,
            workouts.size,
            32,
            8_000,
            60,
            workouts,
        )

        composeRule.setContent {
            val density = Density(LocalDensity.current.density, fontScale = 1.3f)
            CompositionLocalProvider(LocalDensity provides density) {
                MotionfitTheme {
                    Box(Modifier.width(360.dp)) {
                        TodayContent(
                            state = DashboardViewModel.UiState(
                                loading = false,
                                onboardingCompleted = true,
                                dateIso = "2026-11-21",
                                data = data,
                            ),
                            selectedDate = "2026-11-21",
                            onShiftDate = {},
                            onRetry = {},
                            onAddWorkout = {},
                            onLogSteps = {},
                            onOpenWorkout = {},
                            onSelectTab = {},
                        )
                    }
                }
            }
        }

        composeRule.onNodeWithTag("today_steps_value").assertIsDisplayed()
        TopDestination.entries.forEach { destination ->
            composeRule.onNodeWithTag(destination.testTag).assertIsDisplayed()
        }
    }
}
