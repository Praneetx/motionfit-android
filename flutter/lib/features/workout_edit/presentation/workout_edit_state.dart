import 'package:freezed_annotation/freezed_annotation.dart';

import '../../workouts/domain/workout.dart';

part 'workout_edit_state.freezed.dart';

@freezed
abstract class WorkoutEditState with _$WorkoutEditState {
  const factory WorkoutEditState({
    @Default(false) bool loading,
    Workout? workout,
    @Default(false) bool missing,
  }) = _WorkoutEditState;
}
