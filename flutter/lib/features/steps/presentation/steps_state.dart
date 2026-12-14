import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/daily_steps.dart';

part 'steps_state.freezed.dart';

@freezed
abstract class StepsState with _$StepsState {
  const factory StepsState({
    @Default(true) bool loading,
    String? selectedDate,
    @Default(0) int selectedSteps,
    @Default(<DailySteps>[]) List<DailySteps> history,
    @Default(false) bool autoStepsEnabled,
  }) = _StepsState;
}
