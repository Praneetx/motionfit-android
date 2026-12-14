import 'package:freezed_annotation/freezed_annotation.dart';

import '../../goals/domain/fitness_goal.dart';
import '../../progress/domain/day_summary.dart';

part 'goals_state.freezed.dart';

@freezed
abstract class GoalsState with _$GoalsState {
  const factory GoalsState({
    @Default(true) bool loading,
    FitnessGoal? goal,
    @Default(DaySummary()) DaySummary today,
  }) = _GoalsState;
}
