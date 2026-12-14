import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/db/tables.dart';

part 'fitness_goal_dao.g.dart';

@DriftAccessor(tables: [FitnessGoalsTable])
class FitnessGoalDao extends DatabaseAccessor<MotionfitDatabase>
    with _$FitnessGoalDaoMixin {
  FitnessGoalDao(super.attachedDatabase);

  static FitnessGoalRow _map(QueryRow row) {
    return FitnessGoalRow(
      id: row.read<int>('id'),
      dailyStepGoal: row.read<int>('daily_step_goal'),
      dailyWorkoutMinutesGoal: row.read<int>('daily_workout_minutes_goal'),
      updatedAt: row.read<String>('updated_at'),
    );
  }

  Future<FitnessGoalRow?> get() async {
    final row = await customSelect(
      'SELECT * FROM fitness_goals WHERE id = 1 LIMIT 1',
      readsFrom: {fitnessGoalsTable},
    ).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Stream<FitnessGoalRow?> watch() {
    return customSelect(
      'SELECT * FROM fitness_goals WHERE id = 1 LIMIT 1',
      readsFrom: {fitnessGoalsTable},
    ).watch().map((rows) => rows.isEmpty ? null : _map(rows.first));
  }

  Future<int> upsert({
    required int dailyStepGoal,
    required int dailyWorkoutMinutesGoal,
    required String updatedAt,
  }) {
    return customUpdate(
      'INSERT OR REPLACE INTO fitness_goals '
      '(id, daily_step_goal, daily_workout_minutes_goal, updated_at) '
      'VALUES (1, ?, ?, ?)',
      variables: [
        Variable<int>(dailyStepGoal),
        Variable<int>(dailyWorkoutMinutesGoal),
        Variable<String>(updatedAt),
      ],
      updates: {fitnessGoalsTable},
    );
  }
}
