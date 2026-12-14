import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/strings.dart';
import '../../../core/utils/result.dart';
import 'workouts_state.dart';

part 'workouts_controller.g.dart';

@riverpod
class WorkoutsController extends _$WorkoutsController {
  String? _activeFilter;
  int _requestId = 0;

  @override
  WorkoutsState build() => const WorkoutsState();

  Future<void> load(String? typeFilter) async {
    _activeFilter = typeFilter;
    final requestId = ++_requestId;
    state = state.copyWith(loading: true, errorMessage: null);
    final result = await ref
        .read(workoutRepositoryProvider)
        .loadWorkoutsResult(typeFilter, null, 0);
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    final workouts = result.data;
    if (result.isSuccess && workouts != null) {
      state = WorkoutsState(loading: false, workouts: workouts);
    } else {
      state = WorkoutsState(
        loading: false,
        errorMessage: result.errorMessage ?? AppStrings.workoutsError,
      );
    }
  }

  Future<void> reload() => load(_activeFilter);

  Future<OperationResult> deleteWorkout(int workoutId) async {
    final repository = ref.read(workoutRepositoryProvider);
    final result = await repository.delete(workoutId);
    if (!result.isSuccess || !ref.mounted) {
      return result;
    }
    final requestId = ++_requestId;
    final reload = await repository.loadWorkoutsResult(_activeFilter, null, 0);
    if (!ref.mounted || requestId != _requestId) {
      return result;
    }
    final workouts = reload.data;
    if (reload.isSuccess && workouts != null) {
      state = WorkoutsState(loading: false, workouts: workouts);
    } else {
      state = WorkoutsState(
        loading: false,
        errorMessage: reload.errorMessage ?? AppStrings.workoutsError,
      );
    }
    return result;
  }
}
