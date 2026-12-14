import 'package:flutter/services.dart'
    show
        FilteringTextInputFormatter,
        LengthLimitingTextInputFormatter,
        TextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../../core/strings.dart';
import '../../../core/theme/wise_colors.dart';
import '../../../core/theme/wise_dimens.dart';
import '../../../core/theme/wise_typography.dart';
import '../../../core/toast.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../shared/widgets/goal_progress_bar.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../progress/domain/day_summary.dart';
import '../../progress/domain/goal_progress_calculator.dart';
import 'goals_controller.dart';
import 'goals_state.dart';

const int _stepIncrement = 500;
const int _minuteIncrement = 5;

int _readValue(TextEditingController controller) {
  return int.tryParse(controller.text.trim()) ?? 0;
}

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key, required this.onBack, required this.onDone});

  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final TextEditingController _stepController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  bool _populated = false;
  bool _bindingInputs = false;
  bool _stepError = false;
  bool _minutesError = false;
  DaySummary _today = const DaySummary();

  @override
  void initState() {
    super.initState();
    _stepController.addListener(_onStepChanged);
    _minutesController.addListener(_onMinutesChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(goalsControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _stepController.removeListener(_onStepChanged);
    _minutesController.removeListener(_onMinutesChanged);
    _stepController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _onStepChanged() {
    if (_bindingInputs) {
      return;
    }
    if (_stepError) {
      setState(() => _stepError = false);
    } else {
      setState(() {});
    }
  }

  void _onMinutesChanged() {
    if (_bindingInputs) {
      return;
    }
    if (_minutesError) {
      setState(() => _minutesError = false);
    } else {
      setState(() {});
    }
  }

  void _adjust(TextEditingController controller, int delta, int max) {
    final next = (_readValue(controller) + delta).clamp(1, max);
    final text = next.toString();
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Future<void> _save() async {
    final rawSteps = _stepController.text;
    final rawMinutes = _minutesController.text;
    final steps = ValidationUtils.parsePositive(
      rawSteps,
      ValidationUtils.maxStepGoal,
    );
    if (!steps.isValid) {
      setState(() => _stepError = true);
      return;
    }
    final minutes = ValidationUtils.parsePositive(
      rawMinutes,
      ValidationUtils.maxMinutesGoal,
    );
    if (!minutes.isValid) {
      setState(() => _minutesError = true);
      return;
    }
    final OperationResult result = await ref
        .read(goalsControllerProvider.notifier)
        .save(steps.value, minutes.value);
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      widget.onDone();
    } else {
      showToast(
        context,
        result.message ?? AppStrings.goalsSaveFailed,
        long: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GoalsState>(goalsControllerProvider, (
      GoalsState? previous,
      GoalsState next,
    ) {
      if (next.loading) {
        return;
      }
      _today = next.today;
      final goal = next.goal;
      if (goal == null || _populated) {
        return;
      }
      _populated = true;
      _bindingInputs = true;
      _stepController.text = goal.dailyStepGoal.toString();
      _minutesController.text = goal.dailyWorkoutMinutesGoal.toString();
      _bindingInputs = false;
      setState(() {});
    });
    final today = _today;
    final stepGoal = _readValue(_stepController);
    final minuteGoal = _readValue(_minutesController);
    return Scaffold(
      backgroundColor: WiseColors.canvasSoft,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  WiseDimens.screenMargin,
                  WiseDimens.spaceXl,
                  WiseDimens.screenMargin,
                  WiseDimens.spaceXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        IconButton(
                          key: const ValueKey<String>('goals_back'),
                          onPressed: widget.onBack,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: WiseColors.ink,
                            semanticLabel: AppStrings.actionBack,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: WiseColors.canvas,
                            foregroundColor: WiseColors.ink,
                            fixedSize: const Size(
                              WiseDimens.touchMin,
                              WiseDimens.touchMin,
                            ),
                            padding: const EdgeInsets.all(WiseDimens.spaceMd),
                            shape: const CircleBorder(),
                          ),
                        ),
                        const SizedBox(width: WiseDimens.spaceLg),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              AppStrings.titleGoals,
                              style: WiseType.screenTitle,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceXl),
                      child: _GoalCard(
                        label: AppStrings.goalsStepLabel,
                        inputKey: const ValueKey<String>('step_goal_input'),
                        controller: _stepController,
                        maxLength: 7,
                        errorText: _stepError ? AppStrings.goalsInvalid : null,
                        minusKey: const ValueKey<String>('step_goal_minus'),
                        plusKey: const ValueKey<String>('step_goal_plus'),
                        minusSemanticLabel: AppStrings.goalsDecreaseSteps,
                        plusSemanticLabel: AppStrings.goalsIncreaseSteps,
                        onMinus: () => _adjust(
                          _stepController,
                          -_stepIncrement,
                          ValidationUtils.maxStepGoal,
                        ),
                        onPlus: () => _adjust(
                          _stepController,
                          _stepIncrement,
                          ValidationUtils.maxStepGoal,
                        ),
                        progressKey: const ValueKey<String>(
                          'step_goal_progress',
                        ),
                        progress: GoalProgressCalculator.fraction(
                          today.steps,
                          stepGoal,
                        ),
                        progressColor: WiseColors.primary,
                        percentKey: const ValueKey<String>('step_goal_percent'),
                        percent: AppStrings.goalTodayPercent(
                          GoalProgressCalculator.formatPercent(
                            today.steps,
                            stepGoal,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
                      child: _GoalCard(
                        label: AppStrings.goalsMinutesLabel,
                        inputKey: const ValueKey<String>('minutes_goal_input'),
                        controller: _minutesController,
                        maxLength: 4,
                        errorText: _minutesError
                            ? AppStrings.goalsInvalid
                            : null,
                        minusKey: const ValueKey<String>('minutes_goal_minus'),
                        plusKey: const ValueKey<String>('minutes_goal_plus'),
                        minusSemanticLabel: AppStrings.goalsDecreaseMinutes,
                        plusSemanticLabel: AppStrings.goalsIncreaseMinutes,
                        onMinus: () => _adjust(
                          _minutesController,
                          -_minuteIncrement,
                          ValidationUtils.maxMinutesGoal,
                        ),
                        onPlus: () => _adjust(
                          _minutesController,
                          _minuteIncrement,
                          ValidationUtils.maxMinutesGoal,
                        ),
                        progressKey: const ValueKey<String>(
                          'minutes_goal_progress',
                        ),
                        progress: GoalProgressCalculator.fraction(
                          today.workoutMinutes,
                          minuteGoal,
                        ),
                        progressColor: WiseColors.accentCyan,
                        percentKey: const ValueKey<String>(
                          'minutes_goal_percent',
                        ),
                        percent: AppStrings.goalTodayPercent(
                          GoalProgressCalculator.formatPercent(
                            today.workoutMinutes,
                            minuteGoal,
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: WiseDimens.spaceLg),
                      child: Text(
                        AppStrings.goalsCaption,
                        style: WiseType.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: WisePrimaryButton(
                key: const ValueKey<String>('goals_save'),
                text: AppStrings.actionSaveGoals,
                expand: true,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.label,
    required this.inputKey,
    required this.controller,
    required this.maxLength,
    required this.errorText,
    required this.minusKey,
    required this.plusKey,
    required this.minusSemanticLabel,
    required this.plusSemanticLabel,
    required this.onMinus,
    required this.onPlus,
    required this.progressKey,
    required this.progress,
    required this.progressColor,
    required this.percentKey,
    required this.percent,
  });

  final String label;
  final Key inputKey;
  final TextEditingController controller;
  final int maxLength;
  final String? errorText;
  final Key minusKey;
  final Key plusKey;
  final String minusSemanticLabel;
  final String plusSemanticLabel;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final Key progressKey;
  final double progress;
  final Color progressColor;
  final Key percentKey;
  final String percent;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(label, style: WiseType.secondary),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Row(
              children: <Widget>[
                _CircleIconButton(
                  key: minusKey,
                  semanticLabel: minusSemanticLabel,
                  icon: Icons.remove,
                  onPressed: onMinus,
                ),
                Expanded(
                  child: TextField(
                    key: inputKey,
                    controller: controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: WiseType.bareNumberInput,
                    cursorColor: WiseColors.ink,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(maxLength),
                    ],
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                _CircleIconButton(
                  key: plusKey,
                  semanticLabel: plusSemanticLabel,
                  icon: Icons.add,
                  onPressed: onPlus,
                ),
              ],
            ),
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
              child: Text(
                errorText!,
                style: WiseType.caption.copyWith(color: WiseColors.negative),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceLg),
            child: GoalProgressBar(
              key: progressKey,
              progress: progress,
              color: progressColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
            child: Text(percent, key: percentKey, style: WiseType.caption),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    super.key,
    required this.semanticLabel,
    required this.icon,
    required this.onPressed,
  });

  final String semanticLabel;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: WiseColors.ink, semanticLabel: semanticLabel),
      style: IconButton.styleFrom(
        backgroundColor: WiseColors.canvasSoft,
        foregroundColor: WiseColors.ink,
        fixedSize: const Size(WiseDimens.touchMin, WiseDimens.touchMin),
        padding: const EdgeInsets.all(WiseDimens.spaceMd),
        shape: const CircleBorder(),
      ),
    );
  }
}
