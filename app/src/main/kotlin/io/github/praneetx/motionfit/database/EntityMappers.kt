package io.github.praneetx.motionfit.database

import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.models.Workout

/** Domain <-> Room mapping. Domain classes stay mutable POJOs for Java screens. */

fun DailyStepsEntity.toModel(): DailySteps {
    val item = DailySteps(activityDate, steps, source)
    item.id = id
    item.lastRawSensor = lastRawSensor
    item.createdAt = createdAt
    item.updatedAt = updatedAt
    return item
}

fun WorkoutEntity.toModel(): Workout {
    val item = Workout(workoutType, workoutDate, durationMinutes, notes)
    item.id = id
    item.durationSeconds = durationSeconds
    item.stepCount = stepCount
    item.createdAt = createdAt
    item.updatedAt = updatedAt
    return item
}

fun Workout.toEntity(createdAt: String, updatedAt: String): WorkoutEntity =
    WorkoutEntity(
        id = id,
        workoutType = workoutType.orEmpty(),
        workoutDate = workoutDate.orEmpty(),
        durationMinutes = durationMinutes,
        durationSeconds = durationSeconds,
        stepCount = stepCount,
        notes = notes?.trim()?.takeIf { it.isNotEmpty() },
        createdAt = createdAt,
        updatedAt = updatedAt,
    )

fun FitnessGoalEntity.toModel(): FitnessGoal {
    val goal = FitnessGoal(dailyStepGoal, dailyWorkoutMinutesGoal)
    goal.id = id.toLong()
    goal.updatedAt = updatedAt
    return goal
}
