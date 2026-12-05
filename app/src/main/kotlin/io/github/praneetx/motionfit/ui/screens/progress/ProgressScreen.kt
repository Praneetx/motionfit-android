package io.github.praneetx.motionfit.ui.screens.progress

import androidx.annotation.StringRes
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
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
import io.github.praneetx.motionfit.logic.ActivitySummaryCalculator
import io.github.praneetx.motionfit.logic.DayActivity
import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.ui.components.WiseBarChart
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WisePrimaryButton
import io.github.praneetx.motionfit.ui.navigation.FloatingNavBar
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils
import io.github.praneetx.motionfit.viewmodels.SummaryViewModel
import java.time.LocalDate

/** The Day / Week / Month control above the charts. */
private enum class ProgressMode(@StringRes val labelRes: Int) {
    Daily(R.string.progress_tab_daily),
    Weekly(R.string.progress_tab_weekly),
    Monthly(R.string.progress_tab_monthly),
    ;

    fun start(anchor: LocalDate): LocalDate = when (this) {
        Daily -> anchor
        Weekly -> DateUtils.startOfWeek(anchor)
        Monthly -> DateUtils.startOfMonth(anchor)
    }

    fun end(anchor: LocalDate): LocalDate = when (this) {
        Daily -> anchor
        Weekly -> DateUtils.endOfWeek(anchor)
        Monthly -> DateUtils.endOfMonth(anchor)
    }

    fun shift(anchor: LocalDate, delta: Long): LocalDate = when (this) {
        Daily -> anchor.plusDays(delta)
        Weekly -> anchor.plusWeeks(delta)
        Monthly -> anchor.plusMonths(delta)
    }

    fun periodLabel(anchor: LocalDate, start: LocalDate, end: LocalDate): String = when (this) {
        Daily -> DateUtils.formatForDisplay(start.format(DateUtils.ISO_DATE))
        Weekly -> DateUtils.formatRange(start, end)
        Monthly -> DateUtils.formatMonth(anchor)
    }
}

/**
 * Progress route: owns the selected mode and period anchor and re-reads Room
 * whenever the screen becomes visible again, mirroring the old Activity's
 * onResume refresh. All numbers still come from [SummaryViewModel] and the
 * Kotlin [ActivitySummaryCalculator]; only presentation moved to Compose.
 */
@Composable
fun ProgressRouteScreen(
    onOpenSteps: (String) -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    viewModel: SummaryViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    var mode by rememberSaveable { mutableStateOf(ProgressMode.Daily) }
    var anchorIso by rememberSaveable { mutableStateOf(DateUtils.todayIso()) }
    var started by rememberSaveable { mutableStateOf(false) }
    val anchor = remember(anchorIso) { DateUtils.parseIsoDate(anchorIso) }

    fun refresh(forMode: ProgressMode, forAnchor: LocalDate) {
        viewModel.load(forMode.start(forAnchor), forMode.end(forAnchor))
    }

    LaunchedEffect(Unit) {
        if (!started) {
            started = true
            refresh(mode, anchor)
        }
    }

    // First resume is already covered by the initial load; later resumes re-read
    // Room so step edits made on pushed screens are visible immediately.
    val lifecycleOwner = LocalLifecycleOwner.current
    val latestMode by rememberUpdatedState(mode)
    val latestAnchor by rememberUpdatedState(anchor)
    val skipFirstResume = remember { mutableStateOf(true) }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME) {
                if (skipFirstResume.value) {
                    skipFirstResume.value = false
                } else if (started) {
                    refresh(latestMode, latestAnchor)
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    ProgressContent(
        state = state,
        mode = mode,
        periodLabel = mode.periodLabel(anchor, mode.start(anchor), mode.end(anchor)),
        onModeChange = { next ->
            if (next != mode) {
                mode = next
                anchorIso = DateUtils.todayIso()
                refresh(next, DateUtils.parseIsoDate(anchorIso))
            }
        },
        onShiftPeriod = { delta ->
            val next = mode.shift(anchor, delta.toLong())
            anchorIso = next.format(DateUtils.ISO_DATE)
            refresh(mode, next)
        },
        onRetry = { refresh(mode, anchor) },
        onLogSteps = { onOpenSteps(anchorIso) },
        onOpenHistory = { onOpenSteps(DateUtils.todayIso()) },
        onOpenStep = { dateIso -> onOpenSteps(dateIso) },
        onSelectTab = onSelectTab,
    )
}

@Composable
private fun ProgressContent(
    state: SummaryViewModel.UiState,
    mode: ProgressMode,
    periodLabel: String,
    onModeChange: (ProgressMode) -> Unit,
    onShiftPeriod: (Int) -> Unit,
    onRetry: () -> Unit,
    onLogSteps: () -> Unit,
    onOpenHistory: () -> Unit,
    onOpenStep: (String) -> Unit,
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
            Text(
                text = stringResource(R.string.title_progress),
                style = WiseType.ScreenTitle,
                modifier = Modifier.semantics { heading() },
            )
            Spacer(Modifier.height(WiseDimens.SpaceLg))

            ModeToggle(mode = mode, onModeChange = onModeChange)
            Spacer(Modifier.height(WiseDimens.SpaceMd))
            PeriodNav(periodLabel = periodLabel, onShiftPeriod = onShiftPeriod)
            Spacer(Modifier.height(WiseDimens.SpaceLg))

            val goal = state.goal
            val failed = state.errorMessage != null || (!state.loading && goal == null)
            when {
                state.loading && state.series.isEmpty() -> LoadingBox()
                failed -> ErrorCard(onRetry)
                goal != null -> {
                    val series = state.series
                    val steps = ActivitySummaryCalculator.totalSteps(series)
                    val workouts = ActivitySummaryCalculator.totalWorkouts(series)
                    if (steps == 0 && workouts == 0) {
                        EmptyCard(onLogSteps)
                    } else {
                        StepsHeroCard(series, goal, mode, periodLabel)
                        Spacer(Modifier.height(WiseDimens.SpaceLg))
                        WorkoutChartsRow(series, mode, periodLabel)
                        Spacer(Modifier.height(WiseDimens.SpaceLg))
                        DetailsCard(series)
                    }
                    Spacer(Modifier.height(WiseDimens.SpaceLg))
                    HistoryCard(state.stepHistory, onOpenHistory, onOpenStep)
                }
            }
        }

        FloatingNavBar(
            selected = TopDestination.PROGRESS,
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
private fun ModeToggle(mode: ProgressMode, onModeChange: (ProgressMode) -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(WiseDimens.RadiusPill))
            .background(WiseColors.Canvas)
            .padding(WiseDimens.SpaceXs),
    ) {
        ProgressMode.entries.forEach { candidate ->
            val selected = candidate == mode
            Box(
                modifier = Modifier
                    .weight(1f)
                    .heightIn(min = WiseDimens.TouchMin)
                    .clip(RoundedCornerShape(WiseDimens.RadiusXl))
                    .background(if (selected) WiseColors.Ink else Color.Transparent)
                    .selectable(
                        selected = selected,
                        role = Role.Tab,
                        onClick = { onModeChange(candidate) },
                    )
                    .testTag("progress_mode_${candidate.name.lowercase()}"),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = stringResource(candidate.labelRes),
                    style = MaterialTheme.typography.labelLarge.copy(
                        fontSize = 14.sp,
                        color = if (selected) WiseColors.Canvas else WiseColors.Ink,
                    ),
                    maxLines = 1,
                )
            }
        }
    }
}

@Composable
private fun PeriodNav(periodLabel: String, onShiftPeriod: (Int) -> Unit) {
    val description = stringResource(R.string.progress_period_description, periodLabel)
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconButton(onClick = { onShiftPeriod(-1) }) {
            Icon(
                painter = painterResource(R.drawable.ic_chevron_left),
                contentDescription = stringResource(R.string.progress_prev),
                tint = WiseColors.Ink,
            )
        }
        Text(
            text = periodLabel,
            style = WiseType.SectionTitle,
            autoSize = TextAutoSize.StepBased(
                minFontSize = 14.sp,
                maxFontSize = 24.sp,
                stepSize = 1.sp,
            ),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
            modifier = Modifier
                .weight(1f)
                .semantics { contentDescription = description }
                .testTag("progress_period_label"),
        )
        IconButton(onClick = { onShiftPeriod(1) }) {
            Icon(
                painter = painterResource(R.drawable.ic_chevron_right),
                contentDescription = stringResource(R.string.progress_next),
                tint = WiseColors.Ink,
            )
        }
    }
}

@Composable
private fun StepsHeroCard(
    series: List<DayActivity>,
    goal: FitnessGoal,
    mode: ProgressMode,
    periodLabel: String,
) {
    val labels = chartLabels(series, mode)
    val steps = ActivitySummaryCalculator.totalSteps(series)
    val average = ActivitySummaryCalculator.averageSteps(series)
    val best = ActivitySummaryCalculator.bestStepDay(series)
    val bestDisplay = best?.takeIf { it.steps > 0 }?.let { DateUtils.formatForDisplay(it.dateIso) }
    val summary = if (bestDisplay != null && best != null) {
        stringResource(
            R.string.chart_steps_accessibility_summary,
            FormatUtils.intText(steps),
            FormatUtils.intText(average),
            bestDisplay,
            FormatUtils.intText(best.steps),
            periodLabel,
        )
    } else {
        stringResource(R.string.chart_steps_accessibility_summary_empty, periodLabel)
    }

    WiseCard(containerColor = WiseColors.Ink, modifier = Modifier.testTag("progress_hero_card")) {
        Text(
            text = stringResource(R.string.progress_steps_this_period),
            style = MaterialTheme.typography.bodySmall.copy(
                color = WiseColors.CanvasSoft.copy(alpha = 0.8f),
            ),
        )
        Text(
            text = FormatUtils.intText(steps),
            style = WiseType.Hero.copy(color = WiseColors.Primary),
            autoSize = TextAutoSize.StepBased(
                minFontSize = 28.sp,
                maxFontSize = 64.sp,
                stepSize = 2.sp,
            ),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceXs)
                .testTag("progress_total_steps"),
        )
        Row(
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = stringResource(R.string.progress_average),
                style = MaterialTheme.typography.bodySmall.copy(
                    color = WiseColors.CanvasSoft.copy(alpha = 0.8f),
                ),
            )
            Text(
                text = FormatUtils.intText(average),
                style = MaterialTheme.typography.bodySmall.copy(color = WiseColors.Primary),
                modifier = Modifier.padding(start = WiseDimens.SpaceSm),
            )
        }
        WiseBarChart(
            values = series.map { it.steps.toFloat() },
            labels = labels,
            goalValue = goal.dailyStepGoal.toFloat(),
            highlightIndex = indexOfToday(series),
            barColor = WiseColors.Primary,
            dimmedBarColor = WiseColors.Primary.copy(alpha = 0.5f),
            goalLineColor = WiseColors.PrimaryActive,
            labelColor = WiseColors.CanvasSoft,
            chartHeight = WiseDimens.ChartHeight,
            contentDescription = summary,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg)
                .testTag("progress_steps_chart"),
        )
    }
}

@Composable
private fun WorkoutChartsRow(
    series: List<DayActivity>,
    mode: ProgressMode,
    periodLabel: String,
) {
    val labels = chartLabels(series, mode)
    val minutes = ActivitySummaryCalculator.totalMinutes(series)
    val workouts = ActivitySummaryCalculator.totalWorkouts(series)
    val activeDays = ActivitySummaryCalculator.activeDays(series)
    val minutesSummary = stringResource(
        R.string.chart_minutes_accessibility_summary,
        FormatUtils.intText(minutes),
        periodLabel,
    )
    val workoutsSummary = stringResource(
        R.string.chart_workouts_accessibility_summary,
        FormatUtils.intText(workouts),
        FormatUtils.intText(activeDays),
        periodLabel,
    )

    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(WiseDimens.SpaceSm),
    ) {
        WiseCard(
            modifier = Modifier.weight(1f),
            contentPadding = PaddingValues(WiseDimens.SpaceLg),
        ) {
            Text(
                text = stringResource(R.string.chart_minutes_title),
                style = MaterialTheme.typography.bodySmall,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = FormatUtils.intText(minutes),
                style = WiseType.MetricLarge,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("progress_total_minutes"),
            )
            WiseBarChart(
                values = series.map { it.workoutMinutes.toFloat() },
                labels = labels,
                barColor = WiseColors.AccentCyan,
                labelColor = WiseColors.Mute,
                chartHeight = WiseDimens.ChartHeightSmall,
                contentDescription = minutesSummary,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceSm)
                    .testTag("progress_minutes_chart"),
            )
        }
        WiseCard(
            modifier = Modifier.weight(1f),
            contentPadding = PaddingValues(WiseDimens.SpaceLg),
        ) {
            Text(
                text = stringResource(R.string.chart_workouts_title),
                style = MaterialTheme.typography.bodySmall,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = FormatUtils.intText(workouts),
                style = WiseType.MetricLarge,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("progress_total_workouts"),
            )
            WiseBarChart(
                values = series.map { it.workoutCount.toFloat() },
                labels = labels,
                barColor = WiseColors.AccentOrange,
                labelColor = WiseColors.Mute,
                chartHeight = WiseDimens.ChartHeightSmall,
                contentDescription = workoutsSummary,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceSm)
                    .testTag("progress_workouts_chart"),
            )
        }
    }
}

@Composable
private fun DetailsCard(series: List<DayActivity>) {
    val activeDays = ActivitySummaryCalculator.activeDays(series)
    val best = ActivitySummaryCalculator.bestStepDay(series)
    val bestText = if (best == null || best.steps == 0) {
        "-"
    } else {
        DateUtils.formatForDisplay(best.dateIso)
    }

    WiseCard(modifier = Modifier.testTag("progress_details_card")) {
        DetailRow(
            label = stringResource(R.string.progress_best_day),
            value = bestText,
            valueTag = "progress_best_day",
        )
        Box(
            Modifier
                .fillMaxWidth()
                .padding(vertical = WiseDimens.SpaceXs)
                .height(WiseDimens.Hairline)
                .background(WiseColors.CanvasSoft),
        )
        DetailRow(
            label = stringResource(R.string.progress_active_days),
            value = FormatUtils.intText(activeDays),
            valueTag = "progress_active_days",
        )
    }
}

@Composable
private fun DetailRow(label: String, value: String, valueTag: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = WiseDimens.SpaceXs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.weight(1f),
        )
        Text(
            text = value,
            style = WiseType.Metric,
            modifier = Modifier.testTag(valueTag),
        )
    }
}

@Composable
private fun HistoryCard(
    history: List<DailySteps>,
    onOpenHistory: () -> Unit,
    onOpenStep: (String) -> Unit,
) {
    WiseCard(modifier = Modifier.testTag("progress_history_card")) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = stringResource(R.string.progress_step_history_title),
                style = WiseType.SectionTitle,
                modifier = Modifier.weight(1f),
            )
            TextButton(
                onClick = onOpenHistory,
                modifier = Modifier
                    .heightIn(min = WiseDimens.TouchMin)
                    .testTag("progress_history_view_all"),
                colors = ButtonDefaults.textButtonColors(
                    contentColor = WiseColors.Ink,
                ),
            ) {
                Text(
                    text = stringResource(R.string.progress_step_history_action),
                    style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
                )
            }
        }
        if (history.isEmpty()) {
            Text(
                text = stringResource(R.string.progress_step_history_empty),
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceMd)
                    .testTag("progress_history_empty"),
            )
        } else {
            Column(modifier = Modifier.testTag("progress_history_list")) {
                history.forEachIndexed { index, record ->
                    HistoryRow(record = record, onClick = { onOpenStep(record.activityDate.orEmpty()) })
                    if (index != history.lastIndex) {
                        Box(
                            Modifier
                                .fillMaxWidth()
                                .height(WiseDimens.Hairline)
                                .background(WiseColors.CanvasSoft),
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun HistoryRow(record: DailySteps, onClick: () -> Unit) {
    val date = DateUtils.formatForDisplay(record.activityDate)
    val source = stringResource(sourceLabel(record.source))
    val steps = FormatUtils.intText(record.steps)
    val description = stringResource(
        R.string.steps_history_row_description,
        date,
        source,
        steps,
    )

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .heightIn(min = WiseDimens.RowHeight)
            .clickable(role = Role.Button, onClick = onClick)
            .semantics { contentDescription = description }
            .testTag("progress_history_row")
            .padding(vertical = WiseDimens.SpaceMd),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Text(text = date, style = WiseType.BodyStrong)
            Text(
                text = source,
                style = MaterialTheme.typography.bodySmall,
                modifier = Modifier.padding(top = WiseDimens.SpaceXxs),
            )
        }
        Text(text = steps, style = WiseType.MetricLarge)
    }
}

private fun sourceLabel(source: String?): Int = when (source) {
    DailySteps.SOURCE_SENSOR -> R.string.steps_source_sensor
    DailySteps.SOURCE_SENSOR_ADJUSTED -> R.string.steps_source_adjusted
    else -> R.string.steps_source_manual
}

private fun chartLabels(series: List<DayActivity>, mode: ProgressMode): List<String> =
    series.map { day ->
        if (mode == ProgressMode.Weekly) {
            DateUtils.weekdayShort(day.dateIso)
        } else {
            DateUtils.shortDay(day.dateIso)
        }
    }

private fun indexOfToday(series: List<DayActivity>): Int {
    val today = DateUtils.todayIso()
    return series.indexOfFirst { today == it.dateIso }
}

@Composable
private fun EmptyCard(onLogSteps: () -> Unit) {
    WiseCard(modifier = Modifier.testTag("progress_empty_card")) {
        Text(
            text = stringResource(R.string.progress_empty_title),
            style = WiseType.SectionTitle,
        )
        Text(
            text = stringResource(R.string.progress_empty),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        WisePrimaryButton(
            text = stringResource(R.string.action_log_steps),
            onClick = onLogSteps,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg)
                .testTag("progress_empty_steps"),
        )
    }
}

@Composable
private fun ErrorCard(onRetry: () -> Unit) {
    WiseCard(modifier = Modifier.testTag("progress_error_card")) {
        Text(
            text = stringResource(R.string.progress_error_title),
            style = WiseType.SectionTitle,
        )
        Text(
            text = stringResource(R.string.progress_error),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        WisePrimaryButton(
            text = stringResource(R.string.action_retry),
            onClick = onRetry,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceLg)
                .testTag("progress_retry"),
        )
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

private fun previewSeries(): List<DayActivity> = listOf(
    DayActivity("2026-11-16", 4200, 30, 1),
    DayActivity("2026-11-17", 7800, 25, 1),
    DayActivity("2026-11-18", 3100, 0, 0),
    DayActivity("2026-11-19", 9600, 60, 2),
    DayActivity("2026-11-20", 5400, 45, 1),
    DayActivity("2026-11-21", 8200, 40, 1),
    DayActivity("2026-11-22", 6100, 0, 0),
)

private fun previewHistory(): List<DailySteps> = listOf(
    DailySteps("2026-11-22", 6100, DailySteps.SOURCE_MANUAL),
    DailySteps("2026-11-21", 8200, DailySteps.SOURCE_SENSOR),
    DailySteps("2026-11-20", 5400, DailySteps.SOURCE_SENSOR_ADJUSTED),
)

@Preview(widthDp = 360, heightDp = 900, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun ProgressLoadedPreview() {
    MotionfitTheme {
        ProgressContent(
            state = SummaryViewModel.UiState(
                loading = false,
                series = previewSeries(),
                goal = FitnessGoal(8000, 60),
                stepHistory = previewHistory(),
            ),
            mode = ProgressMode.Weekly,
            periodLabel = "16 Nov – 22 Nov",
            onModeChange = {},
            onShiftPeriod = {},
            onRetry = {},
            onLogSteps = {},
            onOpenHistory = {},
            onOpenStep = {},
            onSelectTab = {},
        )
    }
}

@Preview(widthDp = 360, heightDp = 900, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun ProgressEmptyPreview() {
    MotionfitTheme {
        ProgressContent(
            state = SummaryViewModel.UiState(
                loading = false,
                series = listOf(DayActivity("2026-11-22", 0, 0, 0)),
                goal = FitnessGoal(8000, 60),
                stepHistory = emptyList(),
            ),
            mode = ProgressMode.Daily,
            periodLabel = "22 Nov 2026",
            onModeChange = {},
            onShiftPeriod = {},
            onRetry = {},
            onLogSteps = {},
            onOpenHistory = {},
            onOpenStep = {},
            onSelectTab = {},
        )
    }
}

@Preview(widthDp = 360, heightDp = 900, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun ProgressErrorPreview() {
    MotionfitTheme {
        ProgressContent(
            state = SummaryViewModel.UiState(
                loading = false,
                errorMessage = "Could not load progress data. Please try again.",
            ),
            mode = ProgressMode.Daily,
            periodLabel = "22 Nov 2026",
            onModeChange = {},
            onShiftPeriod = {},
            onRetry = {},
            onLogSteps = {},
            onOpenHistory = {},
            onOpenStep = {},
            onSelectTab = {},
        )
    }
}
