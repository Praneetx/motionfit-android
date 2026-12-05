package io.github.praneetx.motionfit.ui.navigation

import kotlinx.serialization.Serializable

/** Type-safe routes for the single-activity Compose host. */
@Serializable
data object TodayRoute

/**
 * Focused Running destination. [confirmStop] is true only when a tracking
 * notification's Stop action opened the app, mirroring the old Intent extra.
 */
@Serializable
data class RunRoute(val confirmStop: Boolean = false)

/** The workout history list. */
@Serializable
data object WorkoutsRoute

/** Daily / weekly / monthly progress. */
@Serializable
data object ProgressRoute

/** Step detail for one day; an empty [dateIso] means today. */
@Serializable
data class StepsRoute(val dateIso: String = "")

/** Goals, tracking controls, reminders and local-data actions. */
@Serializable
data object SettingsRoute

/** Short, skippable first-run setup. */
@Serializable
data object OnboardingRoute

/**
 * Add, edit or view one workout. [workoutId] is zero for a new record and
 * [dateIso] is the day a new workout starts on.
 */
@Serializable
data class WorkoutEditRoute(val workoutId: Long = 0L, val dateIso: String = "")
