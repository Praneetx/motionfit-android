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
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.toRoute
import dagger.hilt.android.AndroidEntryPoint
import io.github.praneetx.motionfit.ui.navigation.RunRoute
import io.github.praneetx.motionfit.ui.navigation.TodayRoute
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.screens.running.RunRouteScreen
import io.github.praneetx.motionfit.ui.screens.today.TodayRouteScreen
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.utils.UiAnimations
import kotlinx.coroutines.flow.MutableStateFlow

/**
 * The single Compose host. Today and Run are Navigation Compose destinations;
 * the screens still being migrated are launched by Intent until their phase
 * lands, so every existing flow keeps working.
 */
@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    private val runRequests = MutableStateFlow<RunRequest?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        // Only a fresh start follows the launch intent; a recreation must keep
        // the restored back stack so an open run is not restarted.
        if (savedInstanceState == null) {
            readRunRequest(intent)
        }
        setContent {
            MotionfitTheme {
                MotionfitApp()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        readRunRequest(intent)
    }

    private fun readRunRequest(intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_OPEN_RUN, false) == true) {
            runRequests.value = RunRequest(
                confirmStop = intent.getBooleanExtra(EXTRA_CONFIRM_STOP, false),
            )
        }
    }

    @Composable
    private fun MotionfitApp() {
        val navController = rememberNavController()
        val runRequest by runRequests.collectAsState()

        LaunchedEffect(runRequest) {
            runRequest?.let { request ->
                navController.navigate(RunRoute(confirmStop = request.confirmStop)) {
                    popUpTo<RunRoute> { inclusive = true }
                    launchSingleTop = true
                }
                runRequests.value = null
            }
        }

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
                    onSelectTab = { selectTab(navController, it) },
                )
            }
            composable<RunRoute> { entry ->
                val route = entry.toRoute<RunRoute>()
                RunRouteScreen(
                    confirmStop = route.confirmStop,
                    onClose = {
                        if (!navController.popBackStack()) {
                            finish()
                        }
                    },
                )
            }
        }
    }

    private fun selectTab(navController: NavHostController, destination: TopDestination) {
        when (destination) {
            TopDestination.TODAY -> return
            TopDestination.RUN -> navController.navigate(RunRoute()) {
                launchSingleTop = true
            }
            TopDestination.WORKOUTS -> openLegacy(WorkoutListActivity::class.java)
            TopDestination.PROGRESS -> openLegacy(SummaryActivity::class.java)
            TopDestination.SETTINGS -> openLegacy(SettingsActivity::class.java)
        }
    }

    private fun openLegacy(target: Class<*>) {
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

    private data class RunRequest(val confirmStop: Boolean)

    companion object {
        /** Opens the Run destination, used by notifications and legacy screens. */
        const val EXTRA_OPEN_RUN = "io.github.praneetx.motionfit.extra.OPEN_RUN"

        /** Opens Run with the Stop confirmation, used by the notification action. */
        const val EXTRA_CONFIRM_STOP = "io.github.praneetx.motionfit.extra.CONFIRM_STOP"
    }
}
