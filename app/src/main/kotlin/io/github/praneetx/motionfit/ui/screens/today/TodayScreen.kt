package io.github.praneetx.motionfit.ui.screens.today

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.logic.GoalProgressCalculator
import io.github.praneetx.motionfit.models.DashboardData
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.ui.components.GoalProgressBar
import io.github.praneetx.motionfit.ui.components.StepRing
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WorkoutRow
import io.github.praneetx.motionfit.ui.navigation.FloatingNavBar
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WisePillShape
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils
import io.github.praneetx.motionfit.viewmodels.DashboardViewModel
import kotlin.math.roundToInt

/**
 * Today route: owns the selected day and reloads whenever the screen becomes
 * visible again, mirroring the old Activity's onResume refresh. The rendering
 * itself lives in the stateless [TodayContent] so previews and UI tests can
 * drive deterministic states.
 */
@Composable
fun TodayRouteScreen(
    onOnboardingRequired: () -> Unit,
    onAddWorkout: (String) -> Unit,
    onOpenWorkout: (Long) -> Unit,
    onOpenSteps: (String) -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    viewModel: DashboardViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    var selectedDate by rememberSaveable { mutableStateOf(DateUtils.todayIso()) }
    var started by rememberSaveable { mutableStateOf(false) }
    val latestDate by rememberUpdatedState(selectedDate)

    LaunchedEffect(Unit) {
        if (!started) {
            started = true
            viewModel.start(selectedDate)
        }
    }

    LaunchedEffect(state.dateIso) {
        state.dateIso?.let { if (it != selectedDate) selectedDate = it }
    }

    LaunchedEffect(state.onboardingCompleted) {
        if (state.onboardingCompleted == false) {
            onOnboardingRequired()
        }
    }

    // First resume is already covered by start(); later resumes re-read Room so
    // edits made on pushed screens are visible immediately.
    val lifecycleOwner = LocalLifecycleOwner.current
    val skipFirstResume = remember { mutableStateOf(true) }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME) {
                if (skipFirstResume.value) {
                    skipFirstResume.value = false
                } else if (started) {
                    viewModel.load(latestDate)
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    TodayContent(
        state = state,
        selectedDate = selectedDate,
        onShiftDate = { days ->
            val next = DateUtils.parseIsoDate(selectedDate)
                .plusDays(days)
                .format(DateUtils.ISO_DATE)
            selectedDate = next
            viewModel.load(next)
        },
        onRetry = { viewModel.load(selectedDate) },
        onAddWorkout = { onAddWorkout(selectedDate) },
        onLogSteps = { onOpenSteps(selectedDate) },
        onOpenWorkout = onOpenWorkout,
        onSelectTab = onSelectTab,
    )
}

@Composable
fun TodayContent(
    state: DashboardViewModel.UiState,
    selectedDate: String,
    onShiftDate: (Long) -> Unit,
    onRetry: () -> Unit,
    onAddWorkout: () -> Unit,
    onLogSteps: () -> Unit,
    onOpenWorkout: (Long) -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    modifier: Modifier = Modifier,
) {
    val navBottomInset = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft),
    ) {
        Column(
            Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceXl,
                    bottom = WiseDimens.NavContentPadding + navBottomInset,
                ),
        ) {
            DashboardHeader(
                selectedDate = selectedDate,
                onShiftDate = onShiftDate,
                onAddWorkout = onAddWorkout,
            )
            Spacer(Modifier.height(WiseDimens.SpaceXl))

            val data = state.data
            when {
                state.errorMessage != null -> LoadErrorCard(
                    message = state.errorMessage,
                    onRetry = onRetry,
                )
                data == null -> LoadingBox()
                else -> DayContent(
                    data = data,
                    selectedDate = selectedDate,
                    onLogSteps = onLogSteps,
                    onOpenWorkout = onOpenWorkout,
                )
            }
        }

        FloatingNavBar(
            selected = TopDestination.TODAY,
            onSelect = onSelectTab,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(
                    start = WiseDimens.NavMarginSide,
                    end = WiseDimens.NavMarginSide,
                    bottom = WiseDimens.NavMarginBottom,
                ),
        )
    }
}

@Composable
private fun DashboardHeader(
    selectedDate: String,
    onShiftDate: (Long) -> Unit,
    onAddWorkout: () -> Unit,
) {
    val displayDate = DateUtils.formatForDisplay(selectedDate)
    val dateDescription = stringResource(R.string.dashboard_date_description, displayDate)

    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                IconButton(onClick = { onShiftDate(-1) }) {
                    Icon(
                        painter = painterResource(R.drawable.ic_chevron_left),
                        contentDescription = stringResource(R.string.content_desc_previous_day),
                        tint = WiseColors.Ink,
                    )
                }
                Text(
                    text = displayDate,
                    style = MaterialTheme.typography.bodySmall,
                    modifier = Modifier
                        .weight(1f)
                        .semantics { contentDescription = dateDescription },
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    textAlign = TextAlign.Center,
                )
                IconButton(onClick = { onShiftDate(1) }) {
                    Icon(
                        painter = painterResource(R.drawable.ic_chevron_right),
                        contentDescription = stringResource(R.string.content_desc_next_day),
                        tint = WiseColors.Ink,
                    )
                }
            }
            Text(
                text = stringResource(R.string.title_today),
                style = MaterialTheme.typography.headlineLarge,
            )
        }
        IconButton(
            onClick = onAddWorkout,
            modifier = Modifier.testTag("today_add_workout"),
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_add),
                contentDescription = stringResource(R.string.content_desc_add),
                tint = WiseColors.Ink,
            )
        }
    }
}

@Composable
private fun DayContent(
    data: DashboardData,
    selectedDate: String,
    onLogSteps: () -> Unit,
    onOpenWorkout: (Long) -> Unit,
) {
    StepsHeroCard(
        data = data,
        selectedDate = selectedDate,
        onLogSteps = onLogSteps,
    )
    Spacer(Modifier.height(WiseDimens.SpaceLg))
    WorkoutSummaryCard(data)
    Spacer(Modifier.height(WiseDimens.SpaceLg))

    val emptyDay = data.steps == 0 && data.workoutCount == 0 && data.recentWorkouts.isEmpty()
    if (emptyDay) {
        EmptyDayCard(onLogSteps)
    } else {
        RecentCard(data.recentWorkouts, onOpenWorkout)
    }
}

@Composable
private fun StepsHeroCard(
    data: DashboardData,
    selectedDate: String,
    onLogSteps: () -> Unit,
) {
    WiseCard(containerColor = WiseColors.Ink) {
        Column(
            modifier = Modifier.fillMaxWidth(),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            StepRing(progress = GoalProgressCalculator.fraction(data.steps, data.stepGoal)) {
                HeroStepsValue(data)
            }
            Text(
                text = stringResource(R.string.of_steps_goal, FormatUtils.intText(data.stepGoal)),
                style = MaterialTheme.typography.bodySmall.copy(
                    color = WiseColors.CanvasSoft.copy(alpha = 0.8f),
                ),
                modifier = Modifier.padding(top = WiseDimens.SpaceLg),
            )
            if (GoalProgressCalculator.isReached(data.steps, data.stepGoal)) {
                Spacer(Modifier.height(WiseDimens.SpaceMd))
                GoalMetBadge()
            }
            Spacer(Modifier.height(WiseDimens.SpaceMd))
            LogStepsButton(selectedDate, onLogSteps, Modifier.testTag("today_log_steps"))
        }
    }
}

@Composable
private fun HeroStepsValue(data: DashboardData) {
    val animated = remember { Animatable(0f) }
    LaunchedEffect(data.steps) {
        animated.animateTo(
            targetValue = data.steps.toFloat(),
            animationSpec = tween(durationMillis = 800, easing = FastOutSlowInEasing),
        )
    }
    val percent = GoalProgressCalculator.formatPercent(data.steps, data.stepGoal)
    val description = stringResource(
        R.string.dashboard_steps_value_description,
        FormatUtils.intText(data.steps),
        percent,
        FormatUtils.intText(data.stepGoal),
    )
    Text(
        text = FormatUtils.intText(animated.value.roundToInt()),
        style = WiseType.Hero.copy(color = WiseColors.Primary),
        autoSize = TextAutoSize.StepBased(
            minFontSize = 24.sp,
            maxFontSize = 64.sp,
            stepSize = 2.sp,
        ),
        maxLines = 1,
        textAlign = TextAlign.Center,
        modifier = Modifier
            .width(WiseDimens.RingValueWidth)
            .semantics { contentDescription = description }
            .testTag("today_steps_value"),
    )
}

@Composable
private fun GoalMetBadge() {
    Text(
        text = stringResource(R.string.goal_met),
        style = MaterialTheme.typography.labelSmall.copy(color = WiseColors.PositiveDeep),
        modifier = Modifier
            .clip(WisePillShape)
            .background(WiseColors.PrimaryPale)
            .padding(horizontal = WiseDimens.SpaceMd, vertical = WiseDimens.SpaceXs),
    )
}

@Composable
private fun LogStepsButton(
    selectedDate: String,
    onLogSteps: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val description = stringResource(
        R.string.dashboard_edit_steps_on_date,
        DateUtils.formatForDisplay(selectedDate),
    )
    Button(
        onClick = onLogSteps,
        modifier = modifier
            .heightIn(min = WiseDimens.TouchMin)
            .semantics { contentDescription = description },
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.CanvasSoft,
            contentColor = WiseColors.Ink,
        ),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        Text(
            text = stringResource(R.string.dashboard_edit_steps),
            style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
        )
    }
}

@Composable
private fun WorkoutSummaryCard(data: DashboardData) {
    WiseCard {
        Row(Modifier.fillMaxWidth()) {
            Column(Modifier.weight(1f)) {
                Text(
                    text = stringResource(R.string.label_workout_time),
                    style = MaterialTheme.typography.bodyMedium,
                )
                Row(
                    modifier = Modifier.padding(top = WiseDimens.SpaceXs),
                    verticalAlignment = Alignment.Bottom,
                ) {
                    Text(
                        text = FormatUtils.intText(data.workoutMinutes),
                        style = WiseType.MetricLarge,
                    )
                    Text(
                        text = stringResource(R.string.label_min),
                        style = MaterialTheme.typography.bodySmall,
                        modifier = Modifier.padding(
                            start = WiseDimens.SpaceXs,
                            bottom = WiseDimens.SpaceXxs,
                        ),
                    )
                }
            }
            Column(horizontalAlignment = Alignment.End) {
                Text(
                    text = stringResource(R.string.label_workouts_count),
                    style = MaterialTheme.typography.bodyMedium,
                )
                Text(
                    text = FormatUtils.intText(data.workoutCount),
                    style = WiseType.MetricLarge,
                    modifier = Modifier.padding(top = WiseDimens.SpaceXs),
                )
            }
        }
        GoalProgressBar(
            progress = GoalProgressCalculator.fraction(data.workoutMinutes, data.workoutMinutesGoal),
            modifier = Modifier.padding(top = WiseDimens.SpaceLg),
        )
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceSm),
        ) {
            Text(
                text = stringResource(
                    R.string.workout_time_ratio,
                    FormatUtils.intText(data.workoutMinutes),
                    FormatUtils.intText(data.workoutMinutesGoal),
                ),
                style = MaterialTheme.typography.bodySmall,
                modifier = Modifier.weight(1f),
            )
            Text(
                text = GoalProgressCalculator.formatPercent(
                    data.workoutMinutes,
                    data.workoutMinutesGoal,
                ),
                style = MaterialTheme.typography.bodySmall,
            )
        }
    }
}

@Composable
private fun RecentCard(
    workouts: List<Workout>,
    onOpenWorkout: (Long) -> Unit,
) {
    WiseCard {
        Text(
            text = stringResource(R.string.recent_title),
            style = MaterialTheme.typography.titleLarge,
        )
        if (workouts.isEmpty()) {
            Text(
                text = stringResource(R.string.dashboard_empty_recent),
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.padding(top = WiseDimens.SpaceSm),
            )
        } else {
            Column(
                modifier = Modifier.padding(top = WiseDimens.SpaceSm),
                verticalArrangement = Arrangement.spacedBy(WiseDimens.SpaceSm),
            ) {
                workouts.forEach { workout ->
                    WorkoutRow(
                        workout = workout,
                        onClick = { onOpenWorkout(workout.id) },
                    )
                }
            }
        }
    }
}

@Composable
private fun EmptyDayCard(onLogSteps: () -> Unit) {
    WiseCard {
        Text(
            text = stringResource(R.string.dashboard_empty_title),
            style = MaterialTheme.typography.titleLarge,
        )
        Text(
            text = stringResource(R.string.dashboard_no_steps_yet),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        Button(
            onClick = onLogSteps,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg)
                .heightIn(min = WiseDimens.TouchMin)
                .testTag("today_empty_log_steps"),
            shape = RoundedCornerShape(WiseDimens.RadiusXl),
            colors = ButtonDefaults.buttonColors(
                containerColor = WiseColors.Primary,
                contentColor = WiseColors.Ink,
            ),
            contentPadding = PaddingValues(
                horizontal = WiseDimens.SpaceXl,
                vertical = WiseDimens.SpaceMd,
            ),
        ) {
            Text(
                text = stringResource(R.string.action_log_steps),
                style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
            )
        }
    }
}

@Composable
private fun LoadErrorCard(message: String, onRetry: () -> Unit) {
    WiseCard {
        Text(
            text = stringResource(R.string.dashboard_error_title),
            style = MaterialTheme.typography.titleLarge,
        )
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        Button(
            onClick = onRetry,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg)
                .heightIn(min = WiseDimens.TouchMin)
                .testTag("today_retry"),
            shape = RoundedCornerShape(WiseDimens.RadiusXl),
            colors = ButtonDefaults.buttonColors(
                containerColor = WiseColors.Primary,
                contentColor = WiseColors.Ink,
            ),
            contentPadding = PaddingValues(
                horizontal = WiseDimens.SpaceXl,
                vertical = WiseDimens.SpaceMd,
            ),
        ) {
            Text(
                text = stringResource(R.string.action_retry),
                style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
            )
        }
    }
}

@Composable
private fun LoadingBox() {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(240.dp),
        contentAlignment = Alignment.Center,
    ) {
        CircularProgressIndicator(
            color = WiseColors.Ink,
            strokeWidth = 3.dp,
        )
    }
}

private fun previewWorkouts(): List<Workout> = listOf(
    Workout("Running", "2026-11-20", 32, null).apply {
        durationSeconds = 1945
        stepCount = 4321
    },
    Workout("Yoga", "2026-11-19", 45, "Evening flow"),
)

private fun previewData(steps: Int, workouts: List<Workout>): DashboardData =
    DashboardData(
        dateIso = "2026-11-21",
        steps = steps,
        workoutCount = workouts.size,
        workoutMinutes = workouts.sumOf { it.durationMinutes },
        stepGoal = 8000,
        workoutMinutesGoal = 60,
        recentWorkouts = workouts,
    )

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun TodayLoadedPreview() {
    MotionfitTheme {
        TodayContent(
            state = DashboardViewModel.UiState(
                loading = false,
                onboardingCompleted = true,
                dateIso = "2026-11-21",
                data = previewData(8240, previewWorkouts()),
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

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun TodayEmptyPreview() {
    MotionfitTheme {
        TodayContent(
            state = DashboardViewModel.UiState(
                loading = false,
                onboardingCompleted = true,
                dateIso = "2026-11-21",
                data = previewData(0, emptyList()),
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

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun TodayErrorPreview() {
    MotionfitTheme {
        TodayContent(
            state = DashboardViewModel.UiState(
                loading = false,
                onboardingCompleted = true,
                dateIso = "2026-11-21",
                errorMessage = "Could not load your activity data. Please try again.",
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
