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
import io.github.praneetx.motionfit.ui.navigation.OnboardingRoute
import io.github.praneetx.motionfit.ui.navigation.ProgressRoute
import io.github.praneetx.motionfit.ui.navigation.RunRoute
import io.github.praneetx.motionfit.ui.navigation.SettingsRoute
import io.github.praneetx.motionfit.ui.navigation.StepsRoute
import io.github.praneetx.motionfit.ui.navigation.TodayRoute
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.navigation.WorkoutEditRoute
import io.github.praneetx.motionfit.ui.navigation.WorkoutsRoute
import io.github.praneetx.motionfit.ui.screens.onboarding.OnboardingRouteScreen
import io.github.praneetx.motionfit.ui.screens.progress.ProgressRouteScreen
import io.github.praneetx.motionfit.ui.screens.running.RunRouteScreen
import io.github.praneetx.motionfit.ui.screens.settings.SettingsRouteScreen
import io.github.praneetx.motionfit.ui.screens.steps.StepsRouteScreen
import io.github.praneetx.motionfit.ui.screens.today.TodayRouteScreen
import io.github.praneetx.motionfit.ui.screens.workouts.WorkoutEditRouteScreen
import io.github.praneetx.motionfit.ui.screens.workouts.WorkoutsRouteScreen
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.UiAnimations
import kotlinx.coroutines.flow.MutableStateFlow

/**
 * The single Compose host. Today, Run and Workouts are Navigation Compose
 * destinations; the screens still being migrated are launched by Intent until
 * their phase lands, so every existing flow keeps working.
 */
@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    private val hostRequests = MutableStateFlow<HostRequest?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        // Only a fresh start follows the launch intent; a recreation must keep
        // the restored back stack so an open run is not restarted.
        if (savedInstanceState == null) {
            readRequest(intent)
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
        readRequest(intent)
    }

    private fun readRequest(intent: Intent?) {
        if (intent == null) {
            return
        }
        when {
            intent.getBooleanExtra(EXTRA_OPEN_RUN, false) -> hostRequests.value = HostRequest.Run(
                confirmStop = intent.getBooleanExtra(EXTRA_CONFIRM_STOP, false),
            )
            intent.getBooleanExtra(EXTRA_OPEN_WORKOUTS, false) ->
                hostRequests.value = HostRequest.Workouts
            intent.getBooleanExtra(EXTRA_OPEN_PROGRESS, false) ->
                hostRequests.value = HostRequest.Progress
            intent.hasExtra(EXTRA_OPEN_WORKOUT) -> hostRequests.value = HostRequest.Workout(
                workoutId = intent.getLongExtra(EXTRA_OPEN_WORKOUT, 0L),
            )
        }
    }

    @Composable
    private fun MotionfitApp() {
        val navController = rememberNavController()
        val request by hostRequests.collectAsState()

        LaunchedEffect(request) {
            val current = request
            when (current) {
                is HostRequest.Run -> navController.navigate(RunRoute(confirmStop = current.confirmStop)) {
                    popUpTo<RunRoute> { inclusive = true }
                    launchSingleTop = true
                }
                HostRequest.Workouts -> navController.navigate(WorkoutsRoute) {
                    popUpTo<WorkoutsRoute> { inclusive = true }
                    launchSingleTop = true
                }
                HostRequest.Progress -> navController.navigate(ProgressRoute) {
                    popUpTo<ProgressRoute> { inclusive = true }
                    launchSingleTop = true
                }
                is HostRequest.Workout -> navController.navigate(
                    WorkoutEditRoute(workoutId = current.workoutId),
                ) {
                    launchSingleTop = true
                }
                null -> Unit
            }
            hostRequests.value = null
        }

        NavHost(
            navController = navController,
            startDestination = TodayRoute,
            modifier = Modifier.fillMaxSize(),
        ) {
            composable<TodayRoute> {
                TodayRouteScreen(
                    onOnboardingRequired = {
                        navController.navigate(OnboardingRoute) { launchSingleTop = true }
                    },
                    onAddWorkout = { dateIso ->
                        navController.navigate(WorkoutEditRoute(dateIso = dateIso))
                    },
                    onOpenWorkout = { workoutId ->
                        navController.navigate(WorkoutEditRoute(workoutId = workoutId))
                    },
                    onOpenSteps = { dateIso -> navController.navigate(StepsRoute(dateIso)) },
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
            composable<WorkoutsRoute> {
                WorkoutsRouteScreen(
                    onAddWorkout = {
                        navController.navigate(
                            WorkoutEditRoute(dateIso = DateUtils.todayIso()),
                        )
                    },
                    onOpenWorkout = { workoutId ->
                        navController.navigate(WorkoutEditRoute(workoutId = workoutId))
                    },
                    onSelectTab = { selectTab(navController, it) },
                )
            }
            composable<WorkoutEditRoute> { entry ->
                val route = entry.toRoute<WorkoutEditRoute>()
                WorkoutEditRouteScreen(
                    workoutId = route.workoutId,
                    dateIso = route.dateIso,
                    onDone = {
                        if (!navController.popBackStack()) {
                            finish()
                        }
                    },
                )
            }
            composable<ProgressRoute> {
                ProgressRouteScreen(
                    onOpenSteps = { dateIso -> navController.navigate(StepsRoute(dateIso)) },
                    onSelectTab = { selectTab(navController, it) },
                )
            }
            composable<StepsRoute> { entry ->
                val route = entry.toRoute<StepsRoute>()
                StepsRouteScreen(
                    dateIso = route.dateIso,
                    onBack = {
                        if (!navController.popBackStack()) {
                            finish()
                        }
                    },
                    onManageTracking = {
                        navController.navigate(SettingsRoute) { launchSingleTop = true }
                    },
                )
            }
            composable<SettingsRoute> {
                SettingsRouteScreen(
                    onEditGoals = { openLegacy(GoalsActivity::class.java) },
                    onSelectTab = { selectTab(navController, it) },
                )
            }
            composable<OnboardingRoute> {
                OnboardingRouteScreen(
                    onDone = {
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
            TopDestination.TODAY -> navController.popBackStack(TodayRoute, inclusive = false)
            TopDestination.RUN -> navController.navigate(RunRoute()) {
                popUpTo<TodayRoute> { inclusive = false }
                launchSingleTop = true
            }
            TopDestination.WORKOUTS -> navController.navigate(WorkoutsRoute) {
                popUpTo<TodayRoute> { inclusive = false }
                launchSingleTop = true
            }
            TopDestination.PROGRESS -> navController.navigate(ProgressRoute) {
                popUpTo<TodayRoute> { inclusive = false }
                launchSingleTop = true
            }
            TopDestination.SETTINGS -> navController.navigate(SettingsRoute) {
                popUpTo<TodayRoute> { inclusive = false }
                launchSingleTop = true
            }
        }
    }

    private fun openLegacy(target: Class<*>) {
        startActivity(Intent(this, target))
        UiAnimations.fadeTransition(this)
    }

    /** A request that arrives through an Intent from a screen not migrated yet. */
    private sealed interface HostRequest {
        data class Run(val confirmStop: Boolean) : HostRequest
        data object Workouts : HostRequest
        data object Progress : HostRequest
        data class Workout(val workoutId: Long) : HostRequest
    }

    companion object {
        /** Opens the Run destination, used by notifications and legacy screens. */
        const val EXTRA_OPEN_RUN = "io.github.praneetx.motionfit.extra.OPEN_RUN"

        /** Opens Run with the Stop confirmation, used by the notification action. */
        const val EXTRA_CONFIRM_STOP = "io.github.praneetx.motionfit.extra.CONFIRM_STOP"

        /** Opens the Workouts destination, used by legacy screens. */
        const val EXTRA_OPEN_WORKOUTS = "io.github.praneetx.motionfit.extra.OPEN_WORKOUTS"

        /** Opens the Progress destination, used by legacy screens. */
        const val EXTRA_OPEN_PROGRESS = "io.github.praneetx.motionfit.extra.OPEN_PROGRESS"

        /** Opens one workout in the editor, used by legacy screens. */
        const val EXTRA_OPEN_WORKOUT = "io.github.praneetx.motionfit.extra.OPEN_WORKOUT"
    }
}
