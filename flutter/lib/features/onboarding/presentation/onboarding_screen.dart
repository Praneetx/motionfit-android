import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;

import '../../../core/providers.dart';
import '../../../core/strings.dart';
import '../../../core/theme/wise_colors.dart';
import '../../../core/theme/wise_dimens.dart';
import '../../../core/theme/wise_typography.dart';
import '../../../core/toast.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../shared/widgets/adaptive_layout.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/wise_buttons.dart';
import '../../../shared/widgets/wise_card.dart';
import '../../../shared/widgets/wise_form_fields.dart';
import '../../../shared/widgets/wise_switch_row.dart';
import 'onboarding_controller.dart';
import 'onboarding_state.dart';

/// Short, skippable first-run setup. Skipping records only that onboarding was
/// shown; finishing saves the values on screen and asks for the optional
/// permissions only when automatic counting was chosen.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController _stepController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  bool _populated = false;
  String _stepText = '';
  String _minutesText = '';
  bool _autoEnabled = false;
  bool _stepError = false;
  bool _minutesError = false;
  bool _pendingAutoEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(onboardingControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _stepController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _populate(OnboardingState state) {
    final goal = state.goal;
    if (_populated || goal == null) {
      return;
    }
    _populated = true;
    _stepText = goal.dailyStepGoal.toString();
    _minutesText = goal.dailyWorkoutMinutesGoal.toString();
    _stepController.text = _stepText;
    _minutesController.text = _minutesText;
    _autoEnabled = state.autoStepsEnabled;
  }

  void _onStepChanged(String value) {
    if (value.length <= 7) {
      setState(() {
        _stepText = value;
        _stepError = false;
      });
    } else {
      _stepController.value = TextEditingValue(
        text: _stepText,
        selection: TextSelection.collapsed(offset: _stepText.length),
      );
    }
  }

  void _onMinutesChanged(String value) {
    if (value.length <= 4) {
      setState(() {
        _minutesText = value;
        _minutesError = false;
      });
    } else {
      _minutesController.value = TextEditingValue(
        text: _minutesText,
        selection: TextSelection.collapsed(offset: _minutesText.length),
      );
    }
  }

  Future<void> _complete() async {
    if (_pendingAutoEnabled) {
      final platform = ref.read(platformServicesProvider);
      await platform.refreshTracking();
      await platform.requestTrackingPermissions();
    }
    if (mounted) {
      widget.onDone();
    }
  }

  Future<void> _finish() async {
    final steps = ValidationUtils.parsePositive(
      _stepText,
      ValidationUtils.maxStepGoal,
    );
    final minutes = ValidationUtils.parsePositive(
      _minutesText,
      ValidationUtils.maxMinutesGoal,
    );
    setState(() {
      _stepError = !steps.isValid;
      _minutesError = !minutes.isValid;
    });
    if (!steps.isValid || !minutes.isValid) {
      return;
    }
    _pendingAutoEnabled = _autoEnabled;
    final outcome = await ref
        .read(onboardingControllerProvider.notifier)
        .finish(steps.value, minutes.value, _autoEnabled);
    if (!mounted) {
      return;
    }
    if (outcome.stage == OnboardingStage.goal && !outcome.result.isSuccess) {
      showToast(context, AppStrings.goalsSaveFailed, long: true);
      return;
    }
    if (outcome.stage == OnboardingStage.auto && !outcome.result.isSuccess) {
      showToast(context, AppStrings.settingsAutoSaveFailed, long: true);
      return;
    }
    if (outcome.stage == OnboardingStage.onboarding &&
        !outcome.result.isSuccess) {
      showToast(context, AppStrings.onboardingSaveFailed, long: true);
      return;
    }
    await _complete();
  }

  Future<void> _skip() async {
    _pendingAutoEnabled = false;
    final outcome = await ref.read(onboardingControllerProvider.notifier).skip();
    if (!mounted) {
      return;
    }
    if (!outcome.result.isSuccess) {
      showToast(context, AppStrings.onboardingSaveFailed, long: true);
      return;
    }
    await _complete();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<OnboardingState>(onboardingControllerProvider, (
      OnboardingState? previous,
      OnboardingState next,
    ) {
      if (_populated || next.goal == null) {
        return;
      }
      setState(() => _populate(next));
    });

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: WiseColors.bg,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: WiseGlassBackdrop()),
          Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: wiseScreenPadding(
                context,
                top: WiseDimens.spaceXl + MediaQuery.paddingOf(context).top,
                bottom: WiseDimens.spaceLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      AppStrings.onboardingWelcomeTitle,
                      key: const ValueKey<String>('onboarding_title'),
                      style: WiseType.screenTitle,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: WiseDimens.spaceSm),
                    child: Text(
                      AppStrings.onboardingWelcomeBody,
                      style: WiseType.body,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: WiseDimens.spaceXl),
                    child: WiseCard(
                      containerColor: WiseColors.heroSurface,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: WiseColors.positiveSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 20,
                                  color: WiseColors.positive,
                                ),
                              ),
                              const SizedBox(width: WiseDimens.spaceMd),
                              Expanded(
                                child: Text(
                                  AppStrings.onboardingPrivacyTitle,
                                  style: WiseType.sectionTitleCompact.copyWith(
                                    color: WiseColors.positive,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceMd,
                            ),
                            child: Text(
                              AppStrings.onboardingPrivacyBody,
                              key: const ValueKey<String>('onboarding_privacy'),
                              style: WiseType.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
                    child: WiseCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            AppStrings.onboardingGoalsTitle,
                            style: WiseType.sectionTitle,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceXs,
                            ),
                            child: Text(
                              AppStrings.onboardingGoalsBody,
                              style: WiseType.secondary,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceLg,
                            ),
                            child: WiseTextField(
                              key: const ValueKey<String>(
                                'onboarding_step_input',
                              ),
                              label: AppStrings.goalsStepLabel,
                              controller: _stepController,
                              keyboardType: TextInputType.number,
                              errorText: _stepError
                                  ? AppStrings.goalsInvalid
                                  : null,
                              onChanged: _onStepChanged,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceMd,
                            ),
                            child: WiseTextField(
                              key: const ValueKey<String>(
                                'onboarding_minutes_input',
                              ),
                              label: AppStrings.goalsMinutesLabel,
                              controller: _minutesController,
                              keyboardType: TextInputType.number,
                              errorText: _minutesError
                                  ? AppStrings.goalsInvalid
                                  : null,
                              onChanged: _onMinutesChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: WiseDimens.spaceMd),
                    child: WiseCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          WiseSwitchRow(
                            label: AppStrings.onboardingAutoTitle,
                            checked: _autoEnabled,
                            onToggle: (bool value) =>
                                setState(() => _autoEnabled = value),
                            toggleKey: const ValueKey<String>(
                              'onboarding_auto_toggle',
                            ),
                            switchKey: const ValueKey<String>(
                              'onboarding_auto_switch',
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceSm,
                            ),
                            child: Text(
                              AppStrings.onboardingAutoBody,
                              style: WiseType.secondary,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WiseDimens.spaceMd,
                            ),
                            child: Text(
                              AppStrings.onboardingAutoPermissionNote,
                              style: WiseType.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: wiseScreenPadding(
              context,
              top: WiseDimens.spaceMd,
              bottom: WiseDimens.spaceLg + bottomInset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                WisePrimaryButton(
                  key: const ValueKey<String>('onboarding_finish'),
                  text: AppStrings.onboardingFinish,
                  onPressed: _finish,
                  expand: true,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: WiseDimens.spaceXs),
                  child: TextButton(
                    key: const ValueKey<String>('onboarding_skip'),
                    onPressed: _skip,
                    style: TextButton.styleFrom(
                      foregroundColor: WiseColors.textSecondary,
                      minimumSize: const Size.fromHeight(WiseDimens.touchMin),
                    ),
                    child: Text(
                      AppStrings.onboardingSkip,
                      style: WiseType.label.copyWith(
                        color: WiseColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
        ],
      ),
    );
  }
}
