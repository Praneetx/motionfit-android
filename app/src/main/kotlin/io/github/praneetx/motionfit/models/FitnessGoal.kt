package io.github.praneetx.motionfit.models

/**
 * The single active fitness goal record (id = 1).
 */
class FitnessGoal @JvmOverloads constructor(
    var dailyStepGoal: Int = 0,
    var dailyWorkoutMinutesGoal: Int = 0,
) {

    var id: Long = 0

    var updatedAt: String? = null
}
