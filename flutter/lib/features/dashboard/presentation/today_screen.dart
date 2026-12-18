import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../../core/providers.dart';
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
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/goal_progress_bar.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/step_ring.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_motion.dart';
import '../../../shared/widgets/workout_row.dart';
import '../../progress/domain/goal_progress_calculator.dart';
import '../../workouts/domain/workout.dart';
import '../domain/dashboard_data.dart';
import 'dashboard_controller.dart';
import 'dashboard_state.dart';

/// Today route: owns the selected day, reloads on app resume and when a pushed
/// route or another tab returns here.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({
    super.key,
    required this.onOnboardingRequired,
    required this.onAddWorkout,
    required this.onOpenWorkout,
    required this.onOpenSteps,
    required this.onSelectTab,
  });

  final VoidCallback onOnboardingRequired;
  final ValueChanged<String> onAddWorkout;
  final ValueChanged<int> onOpenWorkout;
  final ValueChanged<String> onOpenSteps;
  final ValueChanged<TopDestination> onSelectTab;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  String _selectedDate = DateUtils.todayIso();
  bool _started = false;
  bool _onboardingRequested = false;
  late final NavReturnNotifier _navReturn;
  StreamSubscription<void>? _stepsSubscription;

  @override
  void initState() {
    super.initState();
    _navReturn = ref.read(navReturnProvider)..addListener(_onReturned);
    _stepsSubscription = ref.read(platformServicesProvider).stepsChanges.listen(
      (_) {
        if (_started && mounted) {
          ref.read(dashboardControllerProvider.notifier).load(_selectedDate);
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _started) {
        return;
      }
      _started = true;
      ref.read(dashboardControllerProvider.notifier).start(_selectedDate);
    });
  }

  @override
  void dispose() {
    _stepsSubscription?.cancel();
    _navReturn.removeListener(_onReturned);
    super.dispose();
  }

  void _onReturned() {
    if (_started && mounted) {
      ref.read(dashboardControllerProvider.notifier).load(_selectedDate);
    }
  }

  void _onResume() {
    if (_started) {
      ref.read(dashboardControllerProvider.notifier).load(_selectedDate);
    }
  }

  void _onShiftDate(int days) {
    final current = DateUtils.parseIsoDate(_selectedDate);
    final next = DateUtils.formatIso(
      DateTime(current.year, current.month, current.day + days),
    );
    setState(() => _selectedDate = next);
    ref.read(dashboardControllerProvider.notifier).load(next);
  }

  void _retry() {
    ref.read(dashboardControllerProvider.notifier).load(_selectedDate);
  }

  void _openSteps() => widget.onOpenSteps(_selectedDate);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardControllerProvider);
    ref.listen<DashboardState>(dashboardControllerProvider, (
      DashboardState? previous,
      DashboardState next,
    ) {
      final dateIso = next.dateIso;
      if (dateIso != null && dateIso != _selectedDate && mounted) {
        setState(() => _selectedDate = dateIso);
      }
      if (next.onboardingCompleted == false) {
        if (!_onboardingRequested) {
          _onboardingRequested = true;
          widget.onOnboardingRequired();
        }
      } else if (next.onboardingCompleted == true) {
        _onboardingRequested = false;
      }
    });
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ResumeListener(
      onResume: _onResume,
      child: Scaffold(
        backgroundColor: WiseColors.bg,
        body: Stack(
          children: <Widget>[
            const Positioned.fill(child: WiseGlassBackdrop()),
            SafeArea(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _DashboardHeader(
                            selectedDate: _selectedDate,
                            onShiftDate: _onShiftDate,
                            onAddWorkout: () =>
                                widget.onAddWorkout(_selectedDate),
                          ),
                          const SizedBox(height: WiseDimens.spaceXl),
                          if (state.errorMessage != null)
                            _LoadErrorCard(
                              message: state.errorMessage!,
                              onRetry: _retry,
                            )
                          else if (state.data == null)
                            const _LoadingBox()
                          else
                            _DayContent(
                              data: state.data!,
                              selectedDate: _selectedDate,
                              onLogSteps: _openSteps,
                              onOpenWorkout: widget.onOpenWorkout,
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: WiseDimens.navMarginSide,
                    right: WiseDimens.navMarginSide,
                    bottom: WiseDimens.navMarginBottom + bottomInset,
                    child: FloatingNavBar(
                      selected: TopDestination.today,
                      onSelect: widget.onSelectTab,
                      glass: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.selectedDate,
    required this.onShiftDate,
    required this.onAddWorkout,
  });

  final String selectedDate;
  final ValueChanged<int> onShiftDate;
  final VoidCallback onAddWorkout;

  @override
  Widget build(BuildContext context) {
    final displayDate = DateUtils.formatForDisplay(selectedDate);
    final dateDescription = AppStrings.dashboardDateDescription(displayDate);
    final DateTime selected = DateUtils.parseIsoDate(selectedDate);
    final DateTime today = DateUtils.parseIsoDate(DateUtils.todayIso());
    final int dayOffset = DateTime(selected.year, selected.month, selected.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final String title = switch (dayOffset) {
      0 => AppStrings.titleToday,
      -1 => AppStrings.titleYesterday,
      _ => DateUtils.weekdayLong(selectedDate),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  WiseIconButton(
                    icon: Icons.chevron_left_rounded,
                    semanticLabel: AppStrings.contentDescPreviousDay,
                    onPressed: () => onShiftDate(-1),
                  ),
                  const SizedBox(width: WiseDimens.spaceSm),
                  Expanded(
                    child: Semantics(
                      label: dateDescription,
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Text(
                          displayDate,
                          style: WiseType.caption.copyWith(
                            color: WiseColors.textSecondary,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: WiseDimens.spaceSm),
                  WiseIconButton(
                    icon: Icons.chevron_right_rounded,
                    semanticLabel: AppStrings.contentDescNextDay,
                    onPressed: () => onShiftDate(1),
                  ),
                ],
              ),
              const SizedBox(height: WiseDimens.spaceSm),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  key: const ValueKey<String>('today_title'),
                  style: WiseType.screenTitle,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: WiseDimens.spaceMd),
        WiseIconButton(
          key: const ValueKey<String>('today_add_workout'),
          icon: Icons.add_rounded,
          tone: WiseIconButtonTone.accent,
          semanticLabel: AppStrings.actionAdd,
          onPressed: onAddWorkout,
        ),
      ],
    );
  }
}

class _DayContent extends StatelessWidget {
  const _DayContent({
    required this.data,
    required this.selectedDate,
    required this.onLogSteps,
    required this.onOpenWorkout,
  });

  final DashboardData data;
  final String selectedDate;
  final VoidCallback onLogSteps;
  final ValueChanged<int> onOpenWorkout;

  @override
  Widget build(BuildContext context) {
    final emptyDay =
        data.steps == 0 &&
        data.workoutCount == 0 &&
        data.recentWorkouts.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepsHeroCard(
          data: data,
          selectedDate: selectedDate,
          onLogSteps: onLogSteps,
        ),
        const SizedBox(height: WiseDimens.spaceLg),
        _WorkoutSummaryCard(data: data),
        const SizedBox(height: WiseDimens.spaceLg),
        if (emptyDay)
          _EmptyDayCard(onLogSteps: onLogSteps)
        else
          _RecentCard(
            workouts: data.recentWorkouts,
            onOpenWorkout: onOpenWorkout,
          ),
      ],
    );
  }
}

class _StepsHeroCard extends StatelessWidget {
  const _StepsHeroCard({
    required this.data,
    required this.selectedDate,
    required this.onLogSteps,
  });

  final DashboardData data;
  final String selectedDate;
  final VoidCallback onLogSteps;

  @override
  Widget build(BuildContext context) {
    final reached = GoalProgressCalculator.isReached(data.steps, data.stepGoal);
    final fraction = GoalProgressCalculator.fraction(data.steps, data.stepGoal);
    final percent = GoalProgressCalculator.formatPercent(
      data.steps,
      data.stepGoal,
    );
    return GlassCard(
      tone: GlassTone.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _HeroStepsValue(steps: data.steps, stepGoal: data.stepGoal),
                    const SizedBox(height: WiseDimens.spaceXs),
                    Text(
                      AppStrings.dashboardGoalOfSteps(
                        FormatUtils.intText(data.stepGoal),
                      ),
                      style: WiseType.secondary,
                    ),
                    if (reached) ...<Widget>[
                      const SizedBox(height: WiseDimens.spaceMd),
                      const StatusPill(
                        label: AppStrings.goalMet,
                        color: WiseColors.positive,
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: WiseDimens.spaceMd),
              StepRing(
                progress: fraction,
                size: 96,
                strokeWidth: 10,
                child: ExcludeSemantics(
                  child: Text(
                    percent,
                    style: WiseType.ringPercent,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: WiseDimens.spaceLg),
          Semantics(
            button: true,
            label: AppStrings.dashboardEditStepsOnDate(
              DateUtils.formatForDisplay(selectedDate),
            ),
            excludeSemantics: true,
            child: WisePrimaryButton(
              key: const ValueKey<String>('today_log_steps'),
              text: AppStrings.dashboardEditSteps,
              onPressed: onLogSteps,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStepsValue extends StatelessWidget {
  const _HeroStepsValue({required this.steps, required this.stepGoal});

  final int steps;
  final int stepGoal;

  @override
  Widget build(BuildContext context) {
    final percent = GoalProgressCalculator.formatPercent(steps, stepGoal);
    final description = AppStrings.dashboardStepsValueDescription(
      FormatUtils.intText(steps),
      percent,
      FormatUtils.intText(stepGoal),
    );
    return Semantics(
      label: description,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: steps.toDouble()),
        duration: WiseMotion.duration(context, WiseMotion.ringFill),
        curve: Curves.fastOutSlowIn,
        builder: (BuildContext context, double value, Widget? child) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              FormatUtils.intText(value.round()),
              key: const ValueKey<String>('today_steps_value'),
              style: WiseType.metricHero.copyWith(color: WiseColors.accent),
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.start,
            ),
          );
        },
      ),
    );
  }
}

class _WorkoutSummaryCard extends StatelessWidget {
  const _WorkoutSummaryCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final fraction = GoalProgressCalculator.fraction(
      data.workoutMinutes,
      data.workoutMinutesGoal,
    );
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.timer_outlined,
                  color: WiseColors.minutes,
                  label: AppStrings.labelWorkoutTime,
                  value: FormatUtils.intText(data.workoutMinutes),
                  unit: AppStrings.labelMin,
                ),
              ),
              const SizedBox(width: WiseDimens.spaceMd),
              Expanded(
                child: _SummaryMetric(
                  icon: Icons.fitness_center_rounded,
                  color: WiseColors.count,
                  label: AppStrings.labelWorkoutsCount,
                  value: FormatUtils.intText(data.workoutCount),
                ),
              ),
            ],
          ),
          const SizedBox(height: WiseDimens.spaceLg),
          GoalProgressBar(progress: fraction, color: WiseColors.minutes),
          const SizedBox(height: WiseDimens.spaceSm),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppStrings.workoutTimeRatio(
                    FormatUtils.intText(data.workoutMinutes),
                    FormatUtils.intText(data.workoutMinutesGoal),
                  ),
                  style: WiseType.caption,
                ),
              ),
              Text(
                GoalProgressCalculator.formatPercent(
                  data.workoutMinutes,
                  data.workoutMinutesGoal,
                ),
                style: WiseType.caption.copyWith(
                  color: WiseColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.unit,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: WiseDimens.spaceXs + 2),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(label, style: WiseType.secondary, maxLines: 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: WiseDimens.spaceSm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: WiseType.metricLarge.copyWith(color: color),
                  maxLines: 1,
                ),
              ),
            ),
            if (unit != null)
              Padding(
                padding: const EdgeInsets.only(
                  left: WiseDimens.spaceXs,
                  bottom: WiseDimens.spaceXxs,
                ),
                child: Text(unit!, style: WiseType.unit),
              ),
          ],
        ),
      ],
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.workouts, required this.onOpenWorkout});

  final List<Workout> workouts;
  final ValueChanged<int> onOpenWorkout;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(AppStrings.dashboardRecentTitle, style: WiseType.sectionTitle),
          if (workouts.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
              child: Text(
                AppStrings.dashboardEmptyRecent,
                style: WiseType.secondary,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (
                    var index = 0;
                    index < workouts.length;
                    index++
                  ) ...<Widget>[
                    if (index > 0) const SizedBox(height: WiseDimens.spaceSm),
                    WorkoutRow(
                      workout: workouts[index],
                      onTap: () => onOpenWorkout(workouts[index].id),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyDayCard extends StatelessWidget {
  const _EmptyDayCard({required this.onLogSteps});

  final VoidCallback onLogSteps;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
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
              Expanded(
                child: Text(
                  AppStrings.dashboardEmptyTitle,
                  style: WiseType.sectionTitle,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Text(
              AppStrings.dashboardNoStepsYet,
              style: WiseType.secondary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WisePrimaryButton(
              key: const ValueKey<String>('today_empty_log_steps'),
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

class _LoadErrorCard extends StatelessWidget {
  const _LoadErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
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
              Expanded(
                child: Text(
                  AppStrings.dashboardErrorTitle,
                  style: WiseType.sectionTitle,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
            child: Text(message, style: WiseType.secondary),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: WisePrimaryButton(
              key: const ValueKey<String>('today_retry'),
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
        child: CircularProgressIndicator(
          color: WiseColors.accent,
          strokeWidth: 3,
        ),
      ),
    );
  }
}
