import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/result.dart';
import 'goals_state.dart';

part 'goals_controller.g.dart';

@riverpod
class GoalsController extends _$GoalsController {
  int _requestId = 0;

  @override
  GoalsState build() => const GoalsState();

  Future<void> load() async {
    final requestId = ++_requestId;
    state = state.copyWith(loading: true);
    final goal = await ref.read(goalRepositoryProvider).getGoal();
    final today = await ref
        .read(summaryRepositoryProvider)
        .getDaySummary(DateUtils.todayIso());
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    state = GoalsState(loading: false, goal: goal, today: today);
  }

  Future<OperationResult> save(int stepGoal, int minutesGoal) {
    return ref.read(goalRepositoryProvider).saveGoal(stepGoal, minutesGoal);
  }
}
