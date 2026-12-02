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
