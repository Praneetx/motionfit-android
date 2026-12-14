/// The single active fitness goal record (id = 1).
class FitnessGoal {
  const FitnessGoal({
    this.dailyStepGoal = 0,
    this.dailyWorkoutMinutesGoal = 0,
    this.id = 0,
    this.updatedAt,
  });

  final int dailyStepGoal;
  final int dailyWorkoutMinutesGoal;
  final int id;
  final String? updatedAt;
}
