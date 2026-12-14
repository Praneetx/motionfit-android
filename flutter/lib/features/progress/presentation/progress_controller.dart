import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/strings.dart';
import 'progress_state.dart';

part 'progress_controller.g.dart';

@riverpod
class ProgressController extends _$ProgressController {
  static const int _stepHistoryLimit = 7;

  int _requestId = 0;

  @override
  ProgressState build() => const ProgressState();

  Future<void> load(DateTime start, DateTime end) async {
    final requestId = ++_requestId;
    state = state.copyWith(loading: true, errorMessage: null);
    final result = await ref
        .read(summaryRepositoryProvider)
        .loadDailySeriesResult(start, end);
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    final series = result.data;
    if (!result.isSuccess || series == null) {
      state = ProgressState(
        loading: false,
        errorMessage: result.errorMessage ?? AppStrings.progressError,
      );
      return;
    }
    final allSteps = await ref.read(stepsRepositoryProvider).getAll();
    final goal = await ref.read(goalRepositoryProvider).getGoal();
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    state = ProgressState(
      loading: false,
      series: series,
      goal: goal,
      stepHistory: allSteps.take(_stepHistoryLimit).toList(),
    );
  }
}
