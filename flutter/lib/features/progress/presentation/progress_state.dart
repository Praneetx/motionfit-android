import 'package:freezed_annotation/freezed_annotation.dart';

import '../../goals/domain/fitness_goal.dart';
import '../../steps/domain/daily_steps.dart';
import '../domain/day_activity.dart';

part 'progress_state.freezed.dart';

@freezed
abstract class ProgressState with _$ProgressState {
  const factory ProgressState({
    @Default(true) bool loading,
    @Default(<DayActivity>[]) List<DayActivity> series,
    FitnessGoal? goal,
    @Default(<DailySteps>[]) List<DailySteps> stepHistory,
    String? errorMessage,
  }) = _ProgressState;
}
