import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/result.dart';
import '../../goals/domain/fitness_goal.dart';

part 'onboarding_state.freezed.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(true) bool loading,
    FitnessGoal? goal,
    @Default(false) bool autoStepsEnabled,
  }) = _OnboardingState;
}

/// Which saved value failed, so the screen can show its own message.
enum OnboardingStage { goal, auto, onboarding }

class OnboardingOutcome {
  const OnboardingOutcome(this.stage, this.result);

  final OnboardingStage stage;
  final OperationResult result;
}
