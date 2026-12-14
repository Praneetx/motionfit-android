import 'package:flutter_test/flutter_test.dart';
import 'package:motionfit/features/goals/data/goal_repository.dart';

import '../../support/test_database.dart';

void main() {
  test('defaults are 8000 steps and 30 minutes', () async {
    final db = await openTestDatabase();
    final repository = GoalRepository(db.fitnessGoalDao);

    final goal = await repository.getGoal();
    expect(goal.id, 1);
    expect(goal.dailyStepGoal, 8000);
    expect(goal.dailyWorkoutMinutesGoal, 30);
  });

  test('saveGoal persists values and rejects non-positive targets', () async {
    final db = await openTestDatabase();
    final repository = GoalRepository(db.fitnessGoalDao);

    expect((await repository.saveGoal(0, 30)).isSuccess, isFalse);
    expect((await repository.saveGoal(8000, 0)).isSuccess, isFalse);
    expect((await repository.saveGoal(-5, 30)).isSuccess, isFalse);

    expect((await repository.saveGoal(12000, 45)).isSuccess, isTrue);
    final saved = await repository.getGoal();
    expect(saved.dailyStepGoal, 12000);
    expect(saved.dailyWorkoutMinutesGoal, 45);
    expect(saved.updatedAt, isNotNull);

    expect((await repository.resetToDefaults()).isSuccess, isTrue);
    final reset = await repository.getGoal();
    expect(reset.dailyStepGoal, 8000);
    expect(reset.dailyWorkoutMinutesGoal, 30);
  });
}
