import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import 'onboarding_state.dart';

part 'onboarding_controller.g.dart';

@riverpod
class OnboardingController extends _$OnboardingController {
  int _requestId = 0;

  @override
  OnboardingState build() => const OnboardingState();

  Future<void> load() async {
    final requestId = ++_requestId;
    state = state.copyWith(loading: true);
    final goal = await ref.read(goalRepositoryProvider).getGoal();
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    state = OnboardingState(
      loading: false,
      goal: goal,
      autoStepsEnabled: settings.isAutoStepsEnabled,
    );
  }

  Future<OnboardingOutcome> finish(
    int stepGoal,
    int minutesGoal,
    bool autoStepsEnabled,
  ) async {
    final settingsRepository = ref.read(settingsRepositoryProvider);
    final goalResult = await ref
        .read(goalRepositoryProvider)
        .saveGoal(stepGoal, minutesGoal);
    if (!goalResult.isSuccess) {
      return OnboardingOutcome(OnboardingStage.goal, goalResult);
    }
    final autoResult = await settingsRepository.setAutoStepsEnabled(
      autoStepsEnabled,
    );
    if (!autoResult.isSuccess) {
      return OnboardingOutcome(OnboardingStage.auto, autoResult);
    }
    final onboardingResult = await settingsRepository.setOnboardingCompleted(
      true,
    );
    return OnboardingOutcome(OnboardingStage.onboarding, onboardingResult);
  }

  Future<OnboardingOutcome> skip() async {
    final result = await ref
        .read(settingsRepositoryProvider)
        .setOnboardingCompleted(true);
    return OnboardingOutcome(OnboardingStage.onboarding, result);
  }
}
