package io.github.praneetx.motionfit.activities

import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import dagger.hilt.android.AndroidEntryPoint
import io.github.praneetx.motionfit.ui.navigation.TodayRoute
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.screens.today.TodayRouteScreen
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.utils.UiAnimations

/**
 * The single Compose host. Today is a Navigation Compose destination; the
 * screens still being migrated are launched by Intent until their phase lands,
 * so every existing flow keeps working.
 */
@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        setContent {
            MotionfitTheme {
                MotionfitApp()
            }
        }
    }

    @Composable
    private fun MotionfitApp() {
        val navController = rememberNavController()
        NavHost(
            navController = navController,
            startDestination = TodayRoute,
            modifier = Modifier.fillMaxSize(),
        ) {
            composable<TodayRoute> {
                TodayRouteScreen(
                    onOnboardingRequired = ::openOnboarding,
                    onAddWorkout = ::openNewWorkoutEditor,
                    onOpenWorkout = ::openWorkoutEditor,
                    onOpenSteps = ::openSteps,
                    onSelectTab = ::selectTab,
                )
            }
        }
    }

    private fun selectTab(destination: TopDestination) {
        val target = when (destination) {
            TopDestination.TODAY -> return
            TopDestination.RUN -> RunningActivity::class.java
            TopDestination.WORKOUTS -> WorkoutListActivity::class.java
            TopDestination.PROGRESS -> SummaryActivity::class.java
            TopDestination.SETTINGS -> SettingsActivity::class.java
        }
        startActivity(Intent(this, target))
        UiAnimations.fadeTransition(this)
    }

    private fun openOnboarding() {
        startActivity(Intent(this, OnboardingActivity::class.java))
        finish()
    }

    private fun openSteps(dateIso: String) {
        val intent = Intent(this, StepsActivity::class.java)
            .putExtra(StepsActivity.EXTRA_DATE, dateIso)
        startActivity(intent)
        UiAnimations.fadeTransition(this)
    }

    private fun openNewWorkoutEditor(dateIso: String) {
        val intent = Intent(this, WorkoutEditActivity::class.java)
            .putExtra(WorkoutEditActivity.EXTRA_DATE, dateIso)
        startActivity(intent)
        UiAnimations.fadeTransition(this)
    }

    private fun openWorkoutEditor(workoutId: Long) {
        val intent = Intent(this, WorkoutEditActivity::class.java)
            .putExtra(WorkoutEditActivity.EXTRA_WORKOUT_ID, workoutId)
        startActivity(intent)
        UiAnimations.fadeTransition(this)
    }
}
