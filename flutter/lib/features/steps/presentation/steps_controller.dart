import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import 'steps_state.dart';

part 'steps_controller.g.dart';

@riverpod
class StepsController extends _$StepsController {
  int _requestId = 0;

  @override
  StepsState build() => const StepsState();

  Future<void> load(String dateIso) async {
    final requestId = ++_requestId;
    state = state.copyWith(loading: true, selectedDate: dateIso);
    final stepsRepository = ref.read(stepsRepositoryProvider);
    final record = await stepsRepository.getForDate(dateIso);
    final history = await stepsRepository.getAll();
    final autoStepsEnabled = await ref
        .read(settingsRepositoryProvider)
        .isAutoStepsEnabled();
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    state = StepsState(
      loading: false,
      selectedDate: dateIso,
      selectedSteps: record?.steps ?? 0,
      history: history,
      autoStepsEnabled: autoStepsEnabled,
    );
  }
}
