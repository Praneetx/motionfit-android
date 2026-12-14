import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers.dart';
import '../../../core/utils/result.dart';
import '../../workouts/domain/workout.dart';
import 'workout_edit_state.dart';

part 'workout_edit_controller.g.dart';

@riverpod
class WorkoutEditController extends _$WorkoutEditController {
  int _requestId = 0;

  @override
  WorkoutEditState build() => const WorkoutEditState();

  void reset() {
    _requestId++;
    state = const WorkoutEditState();
  }

  Future<void> load(int workoutId) async {
    final requestId = ++_requestId;
    state = const WorkoutEditState(loading: true);
    final workout = await ref
        .read(workoutRepositoryProvider)
        .getById(workoutId);
    if (!ref.mounted || requestId != _requestId) {
      return;
    }
    if (workout == null) {
      state = const WorkoutEditState(loading: false, missing: true);
    } else {
      state = WorkoutEditState(loading: false, workout: workout);
    }
  }

  Future<OperationResult> save(Workout workout) {
    final repository = ref.read(workoutRepositoryProvider);
    return workout.id > 0
        ? repository.update(workout)
        : repository.insert(workout);
  }

  Future<OperationResult> delete(int workoutId) {
    return ref.read(workoutRepositoryProvider).delete(workoutId);
  }
}
