package io.github.praneetx.motionfit.models

/**
 * One workout record. Workouts store duration only - the app deliberately does
 * NOT store or calculate distance or calories.
 */
class Workout @JvmOverloads constructor(
    var workoutType: String? = null,
    var workoutDate: String? = null,
    var durationMinutes: Int = 0,
    var notes: String? = null,
) {

    var id: Long = 0

    /**
     * Exact duration in seconds for a Running-mode workout, or `null` for
     * manual and migrated workouts.
     */
    var durationSeconds: Int? = null

    /**
     * Recorded steps for a Running-mode workout, or `null` when steps were
     * unavailable (or the workout is manual/migrated).
     */
    var stepCount: Int? = null

    var createdAt: String? = null

    var updatedAt: String? = null

    companion object {
        /**
         * The workout categories offered by the app. "Cycling" is only a
         * category; it never introduces distance tracking.
         */
        @JvmField
        val TYPES: Array<String> = arrayOf(
            "Walking",
            "Running",
            "Yoga",
            "Strength Training",
            "Stretching",
            "Cycling",
            "Other",
        )
    }
}
