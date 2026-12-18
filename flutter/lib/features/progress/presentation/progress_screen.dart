import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../../core/resume_listener.dart';
import '../../../core/strings.dart';
import '../../../core/theme/wise_colors.dart';
import '../../../core/theme/wise_dimens.dart';
import '../../../core/theme/wise_typography.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/format_utils.dart';
import '../../../shared/navigation/nav_return_notifier.dart';
import '../../../shared/navigation/top_destination.dart';
import '../../../shared/widgets/adaptive_layout.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/step_history_row.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_charts.dart';
import '../../goals/domain/fitness_goal.dart';
import '../../steps/domain/daily_steps.dart';
import '../domain/activity_summary_calculator.dart';
import '../domain/day_activity.dart';
import 'progress_controller.dart';
import 'progress_state.dart';

enum ProgressMode {
  daily(AppStrings.progressTabDaily),
  weekly(AppStrings.progressTabWeekly),
  monthly(AppStrings.progressTabMonthly);

  const ProgressMode(this.label);

  final String label;

  DateTime start(DateTime anchor) => switch (this) {
    ProgressMode.daily => anchor,
    ProgressMode.weekly => DateUtils.startOfWeek(anchor),
    ProgressMode.monthly => DateUtils.startOfMonth(anchor),
  };

  DateTime end(DateTime anchor) => switch (this) {
    ProgressMode.daily => anchor,
    ProgressMode.weekly => DateUtils.endOfWeek(anchor),
    ProgressMode.monthly => DateUtils.endOfMonth(anchor),
  };

  DateTime shift(DateTime anchor, int delta) => switch (this) {
    ProgressMode.daily => DateTime(
      anchor.year,
      anchor.month,
      anchor.day + delta,
    ),
    ProgressMode.weekly => DateTime(
      anchor.year,
      anchor.month,
      anchor.day + delta * 7,
    ),
    ProgressMode.monthly => _addMonths(anchor, delta),
  };

  String periodLabel(DateTime anchor, DateTime start, DateTime end) =>
      switch (this) {
        ProgressMode.daily => DateUtils.formatForDisplay(
          DateUtils.formatIso(start),
        ),
        ProgressMode.weekly => DateUtils.formatRange(start, end),
        ProgressMode.monthly => DateUtils.formatMonth(anchor),
      };

  static DateTime _addMonths(DateTime date, int delta) {
    final totalMonths = date.year * 12 + (date.month - 1) + delta;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(year, month, day);
  }
}

List<String> _chartLabels(List<DayActivity> series, ProgressMode mode) => [
  for (final day in series)
    mode == ProgressMode.weekly
        ? DateUtils.weekdayShort(day.dateIso)
        : DateUtils.shortDay(day.dateIso),
];

int _indexOfToday(List<DayActivity> series) {
  final today = DateUtils.todayIso();
  return series.indexWhere((DayActivity day) => day.dateIso == today);
}

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({
    super.key,
    required this.onOpenSteps,
    required this.onSelectTab,
  });

  final ValueChanged<String> onOpenSteps;
  final ValueChanged<TopDestination> onSelectTab;

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  ProgressMode _mode = ProgressMode.daily;
  String _anchorIso = DateUtils.todayIso();
  bool _started = false;
  late final NavReturnNotifier _navReturn;

  DateTime get _anchor => DateUtils.parseIsoDate(_anchorIso);

  @override
  void initState() {
    super.initState();
    _navReturn = ref.read(navReturnProvider);
    _navReturn.addListener(_onReturned);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _started) {
        return;
      }
      _started = true;
      _refresh();
    });
  }

  @override
  void dispose() {
    _navReturn.removeListener(_onReturned);
    super.dispose();
  }

  void _onReturned() {
    if (_started && mounted) {
      _refresh();
    }
  }

  void _onResume() {
    if (_started) {
      _refresh();
    }
  }

  void _refresh() {
    final anchor = _anchor;
    ref
        .read(progressControllerProvider.notifier)
        .load(_mode.start(anchor), _mode.end(anchor));
  }

  void _onModeChange(ProgressMode next) {
    if (next == _mode) {
      return;
    }
    setState(() {
      _mode = next;
      _anchorIso = DateUtils.todayIso();
    });
    _refresh();
  }

  void _onShiftPeriod(int delta) {
    final next = _mode.shift(_anchor, delta);
    setState(() {
      _anchorIso = DateUtils.formatIso(next);
    });
    _refresh();
  }

  void _onOpenHistory() {
    widget.onOpenSteps(DateUtils.todayIso());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(progressControllerProvider);
    final anchor = _anchor;
    final start = _mode.start(anchor);
    final end = _mode.end(anchor);
    final periodLabel = _mode.periodLabel(anchor, start, end);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ResumeListener(
      onResume: _onResume,
      child: Scaffold(
        backgroundColor: WiseColors.bg,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: wiseScreenPadding(
                    context,
                    top: WiseDimens.spaceLg,
                    bottom: WiseDimens.navContentPadding + bottomInset,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: const Text(
                          AppStrings.titleProgress,
                          style: WiseType.screenTitle,
                        ),
                      ),
                      const SizedBox(height: WiseDimens.spaceLg),
                      _ModeToggle(mode: _mode, onModeChange: _onModeChange),
                      const SizedBox(height: WiseDimens.spaceMd),
                      _PeriodNav(
                        periodLabel: periodLabel,
                        onShiftPeriod: _onShiftPeriod,
                      ),
                      const SizedBox(height: WiseDimens.spaceLg),
                      ..._buildBody(state, periodLabel),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: WiseDimens.navMarginSide,
                right: WiseDimens.navMarginSide,
                bottom: WiseDimens.navMarginBottom + bottomInset,
                child: FloatingNavBar(
                  selected: TopDestination.progress,
                  onSelect: widget.onSelectTab,
                  glass: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBody(ProgressState state, String periodLabel) {
    final goal = state.goal;
    final failed =
        state.errorMessage != null || (!state.loading && goal == null);
    if (state.loading && state.series.isEmpty) {
      return const <Widget>[_LoadingBox()];
    }
    if (failed) {
      return <Widget>[_ErrorCard(onRetry: _refresh)];
    }
    if (goal == null) {
      return const <Widget>[];
    }
    final series = state.series;
    final steps = ActivitySummaryCalculator.totalSteps(series);
    final workouts = ActivitySummaryCalculator.totalWorkouts(series);
    return <Widget>[
      if (steps == 0 && workouts == 0)
        _EmptyCard(onLogSteps: () => widget.onOpenSteps(_anchorIso))
      else ...<Widget>[
        _StepsHeroCard(
          series: series,
          goal: goal,
          mode: _mode,
          periodLabel: periodLabel,
        ),
        const SizedBox(height: WiseDimens.spaceLg),
        _WorkoutChartsRow(
          series: series,
          mode: _mode,
          periodLabel: periodLabel,
        ),
        const SizedBox(height: WiseDimens.spaceLg),
        _DetailsCard(series: series),
      ],
      const SizedBox(height: WiseDimens.spaceLg),
      _HistoryCard(
        stepHistory: state.stepHistory,
        onOpenHistory: _onOpenHistory,
        onOpenStep: widget.onOpenSteps,
      ),
    ];
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onModeChange});

  final ProgressMode mode;
  final ValueChanged<ProgressMode> onModeChange;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(WiseDimens.radiusPill),
      child: ColoredBox(
        color: WiseColors.surfaceRaised,
        child: Padding(
          padding: const EdgeInsets.all(WiseDimens.spaceXs),
          child: Row(
            children: <Widget>[
              for (final candidate in ProgressMode.values)
                Expanded(
                  child: _ModeToggleItem(
                    mode: candidate,
                    selected: candidate == mode,
                    onTap: () => onModeChange(candidate),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeToggleItem extends StatelessWidget {
  const _ModeToggleItem({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ProgressMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? WiseColors.accent : WiseColors.transparent,
        borderRadius: BorderRadius.circular(WiseDimens.radiusPill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey<String>('progress_mode_${mode.name}'),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: WiseDimens.touchMin),
            child: Center(
              child: Text(
                mode.label,
                style: WiseType.label.copyWith(
                  color: selected
                      ? WiseColors.onAccent
                      : WiseColors.textSecondary,
                ),
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodNav extends StatelessWidget {
  const _PeriodNav({required this.periodLabel, required this.onShiftPeriod});

  final String periodLabel;
  final ValueChanged<int> onShiftPeriod;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        WiseIconButton(
          icon: Icons.chevron_left_rounded,
          semanticLabel: AppStrings.progressPrev,
          onPressed: () => onShiftPeriod(-1),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: WiseDimens.spaceSm),
            child: Semantics(
              label: AppStrings.progressPeriodDescription(periodLabel),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  periodLabel,
                  key: const ValueKey<String>('progress_period_label'),
                  style: WiseType.sectionTitleCompact,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
        WiseIconButton(
          icon: Icons.chevron_right_rounded,
          semanticLabel: AppStrings.progressNext,
          onPressed: () => onShiftPeriod(1),
        ),
      ],
    );
  }
}

class _StepsHeroCard extends StatelessWidget {
  const _StepsHeroCard({
    required this.series,
    required this.goal,
    required this.mode,
    required this.periodLabel,
  });

  final List<DayActivity> series;
  final FitnessGoal goal;
  final ProgressMode mode;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final labels = _chartLabels(series, mode);
    final steps = ActivitySummaryCalculator.totalSteps(series);
    final average = ActivitySummaryCalculator.averageSteps(series);
    final best = ActivitySummaryCalculator.bestStepDay(series);
    final bestDisplay = best != null && best.steps > 0
        ? DateUtils.formatForDisplay(best.dateIso)
        : null;
    final summary = bestDisplay != null && best != null
        ? AppStrings.chartStepsAccessibilitySummary(
            FormatUtils.intText(steps),
            FormatUtils.intText(average),
            bestDisplay,
            FormatUtils.intText(best.steps),
            periodLabel,
          )
        : AppStrings.chartStepsAccessibilitySummaryEmpty(periodLabel);
    return WiseCard(
      key: const ValueKey<String>('progress_hero_card'),
      containerColor: WiseColors.heroSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppStrings.progressStepsThisPeriod,
            style: WiseType.secondary,
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  FormatUtils.intText(steps),
                  key: const ValueKey<String>('progress_total_steps'),
                  style: WiseType.metricHero.copyWith(
                    color: WiseColors.accent,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
            child: Wrap(
              spacing: WiseDimens.spaceLg,
              runSpacing: WiseDimens.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (series.length > 1)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        AppStrings.progressAverage,
                        style: WiseType.caption.copyWith(
                          color: WiseColors.textSecondary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: WiseDimens.spaceSm,
                        ),
                        child: Text(
                          FormatUtils.intText(average),
                          style: WiseType.caption.copyWith(
                            color: WiseColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                _GoalLegend(
                  color: WiseColors.accentMuted,
                  text: AppStrings.progressGoalLegend(
                    FormatUtils.intText(goal.dailyStepGoal),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WiseBarChart(
              key: const ValueKey<String>('progress_steps_chart'),
              values: <double>[for (final day in series) day.steps.toDouble()],
              labels: labels,
              goalValue: goal.dailyStepGoal.toDouble(),
              highlightIndex: _indexOfToday(series),
              barColor: WiseColors.accent,
              dimmedBarColor: WiseColors.accent.withValues(alpha: 0.28),
              goalLineColor: WiseColors.accentMuted,
              labelColor: WiseColors.textSecondary,
              chartHeight: WiseDimens.chartHeight,
              contentDescription: summary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalLegend extends StatelessWidget {
  const _GoalLegend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: WiseDimens.spaceXxs),
                SizedBox(
                  width: WiseDimens.spaceXs,
                  height: WiseDimens.spaceXxs,
                  child: ColoredBox(color: color),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: WiseDimens.spaceSm),
        Text(
          text,
          style: WiseType.caption.copyWith(color: WiseColors.textSecondary),
        ),
      ],
    );
  }
}

class _WorkoutChartsRow extends StatelessWidget {
  const _WorkoutChartsRow({
    required this.series,
    required this.mode,
    required this.periodLabel,
  });

  final List<DayActivity> series;
  final ProgressMode mode;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final labels = _chartLabels(series, mode);
    final minutes = ActivitySummaryCalculator.totalMinutes(series);
    final workouts = ActivitySummaryCalculator.totalWorkouts(series);
    final activeDays = ActivitySummaryCalculator.activeDays(series);
    final minutesSummary = AppStrings.chartMinutesAccessibilitySummary(
      FormatUtils.intText(minutes),
      periodLabel,
    );
    final workoutsSummary = AppStrings.chartWorkoutsAccessibilitySummary(
      FormatUtils.intText(workouts),
      FormatUtils.intText(activeDays),
      periodLabel,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: WiseCard(
            padding: const EdgeInsets.all(WiseDimens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppStrings.chartMinutesTitle,
                  style: WiseType.caption.copyWith(
                    color: WiseColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      FormatUtils.intText(minutes),
                      key: const ValueKey<String>('progress_total_minutes'),
                      style: WiseType.metricCompact.copyWith(
                        color: WiseColors.minutes,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
                  child: WiseBarChart(
                    key: const ValueKey<String>('progress_minutes_chart'),
                    values: <double>[
                      for (final day in series) day.workoutMinutes.toDouble(),
                    ],
                    labels: labels,
                    barColor: WiseColors.minutes,
                    labelColor: WiseColors.textMuted,
                    chartHeight: WiseDimens.chartHeightSmall,
                    contentDescription: minutesSummary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: WiseDimens.spaceMd),
        Expanded(
          child: WiseCard(
            padding: const EdgeInsets.all(WiseDimens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppStrings.chartWorkoutsTitle,
                  style: WiseType.caption.copyWith(
                    color: WiseColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      FormatUtils.intText(workouts),
                      key: const ValueKey<String>('progress_total_workouts'),
                      style: WiseType.metricCompact.copyWith(
                        color: WiseColors.count,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
                  child: WiseBarChart(
                    key: const ValueKey<String>('progress_workouts_chart'),
                    values: <double>[
                      for (final day in series) day.workoutCount.toDouble(),
                    ],
                    labels: labels,
                    barColor: WiseColors.count,
                    labelColor: WiseColors.textMuted,
                    chartHeight: WiseDimens.chartHeightSmall,
                    contentDescription: workoutsSummary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.series});

  final List<DayActivity> series;

  @override
  Widget build(BuildContext context) {
    final activeDays = ActivitySummaryCalculator.activeDays(series);
    final best = ActivitySummaryCalculator.bestStepDay(series);
    final bestText = best == null || best.steps == 0
        ? '-'
        : DateUtils.formatForDisplay(best.dateIso);
    return WiseCard(
      key: const ValueKey<String>('progress_details_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _DetailRow(
            label: AppStrings.progressBestDay,
            value: bestText,
            valueKey: const ValueKey<String>('progress_best_day'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: WiseDimens.spaceMd),
            child: Container(
              width: double.infinity,
              height: WiseDimens.hairline,
              color: WiseColors.hairline,
            ),
          ),
          _DetailRow(
            label: AppStrings.progressActiveDays,
            value: FormatUtils.intText(activeDays),
            valueKey: const ValueKey<String>('progress_active_days'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: WiseType.secondary)),
        const SizedBox(width: WiseDimens.spaceMd),
        Flexible(
          child: Text(
            value,
            key: valueKey,
            style: WiseType.metric,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.stepHistory,
    required this.onOpenHistory,
    required this.onOpenStep,
  });

  final List<DailySteps> stepHistory;
  final VoidCallback onOpenHistory;
  final ValueChanged<String> onOpenStep;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      key: const ValueKey<String>('progress_history_card'),
      padding: const EdgeInsets.all(WiseDimens.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              WiseDimens.spaceMd,
              WiseDimens.spaceSm,
              WiseDimens.spaceSm,
              0,
            ),
            child: Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    AppStrings.progressStepHistoryTitle,
                    style: WiseType.sectionTitle,
                  ),
                ),
                TextButton(
                  key: const ValueKey<String>('progress_history_view_all'),
                  onPressed: onOpenHistory,
                  style: TextButton.styleFrom(
                    foregroundColor: WiseColors.accent,
                    minimumSize: const Size(
                      WiseDimens.touchMin,
                      WiseDimens.touchMin,
                    ),
                  ),
                  child: Text(
                    AppStrings.progressStepHistoryAction,
                    style: WiseType.label.copyWith(color: WiseColors.accent),
                  ),
                ),
              ],
            ),
          ),
          if (stepHistory.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                WiseDimens.spaceMd,
                WiseDimens.spaceXs,
                WiseDimens.spaceMd,
                WiseDimens.spaceMd,
              ),
              child: Text(
                AppStrings.progressStepHistoryEmpty,
                key: const ValueKey<String>('progress_history_empty'),
                style: WiseType.secondary,
              ),
            )
          else
            Column(
              key: const ValueKey<String>('progress_history_list'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (
                  var index = 0;
                  index < stepHistory.length;
                  index++
                ) ...<Widget>[
                  StepHistoryRow(
                    record: stepHistory[index],
                    rowKey: const ValueKey<String>('progress_history_row'),
                    onTap: () =>
                        onOpenStep(stepHistory[index].activityDate ?? ''),
                  ),
                  if (index != stepHistory.length - 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WiseDimens.spaceMd,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: WiseDimens.hairline,
                        color: WiseColors.hairline,
                      ),
                    ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.onLogSteps});

  final VoidCallback onLogSteps;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      key: const ValueKey<String>('progress_empty_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: WiseColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: WiseColors.accent,
                ),
              ),
              const SizedBox(width: WiseDimens.spaceMd),
              const Expanded(
                child: Text(
                  AppStrings.progressEmptyTitle,
                  style: WiseType.sectionTitle,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Text(AppStrings.progressEmpty, style: WiseType.secondary),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WisePrimaryButton(
              key: const ValueKey<String>('progress_empty_steps'),
              text: AppStrings.actionLogSteps,
              onPressed: onLogSteps,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      key: const ValueKey<String>('progress_error_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: WiseColors.negativeSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 20,
                  color: WiseColors.negative,
                ),
              ),
              const SizedBox(width: WiseDimens.spaceMd),
              const Expanded(
                child: Text(
                  AppStrings.progressErrorTitle,
                  style: WiseType.sectionTitle,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Text(AppStrings.progressError, style: WiseType.secondary),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WisePrimaryButton(
              key: const ValueKey<String>('progress_retry'),
              text: AppStrings.actionRetry,
              onPressed: onRetry,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 240,
      child: Center(
        child: CircularProgressIndicator(color: WiseColors.accent, strokeWidth: 3),
      ),
    );
  }
}
