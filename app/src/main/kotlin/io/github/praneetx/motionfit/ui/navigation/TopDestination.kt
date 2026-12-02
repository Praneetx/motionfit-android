package io.github.praneetx.motionfit.ui.navigation

import androidx.annotation.DrawableRes
import androidx.annotation.StringRes
import io.github.praneetx.motionfit.R

/**
 * The five floating-pill destinations, in display order. Steps is deliberately
 * absent: it stays a detail screen reached from Today or Progress.
 */
enum class TopDestination(
    @StringRes val labelRes: Int,
    @DrawableRes val iconRes: Int,
    val testTag: String,
) {
    TODAY(R.string.nav_today, R.drawable.ic_home, "nav_today"),
    RUN(R.string.nav_run, R.drawable.ic_run, "nav_run"),
    WORKOUTS(R.string.nav_workouts, R.drawable.ic_dumbbell, "nav_workouts"),
    PROGRESS(R.string.nav_progress, R.drawable.ic_chart, "nav_progress"),
    SETTINGS(R.string.nav_settings, R.drawable.ic_settings, "nav_settings"),
}
