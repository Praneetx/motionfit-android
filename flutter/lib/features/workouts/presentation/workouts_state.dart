import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/workout.dart';

part 'workouts_state.freezed.dart';

@freezed
abstract class WorkoutsState with _$WorkoutsState {
  const factory WorkoutsState({
    @Default(true) bool loading,
    @Default(<Workout>[]) List<Workout> workouts,
    String? errorMessage,
  }) = _WorkoutsState;
}
