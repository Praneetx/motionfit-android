package io.github.praneetx.motionfit.models

/**
 * Everything the dashboard needs for one day, loaded in a single call so the
 * screen can render once and show one clear error message if loading failed.
 */
class DashboardData(
    @JvmField val dateIso: String,
    @JvmField val steps: Int,
    @JvmField val workoutCount: Int,
    @JvmField val workoutMinutes: Int,
    @JvmField val stepGoal: Int,
    @JvmField val workoutMinutesGoal: Int,
    recentWorkouts: List<Workout>?,
) {
    @JvmField
    val recentWorkouts: List<Workout> = recentWorkouts ?: emptyList()
}
