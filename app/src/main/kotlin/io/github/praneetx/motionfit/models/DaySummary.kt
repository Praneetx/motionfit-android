package io.github.praneetx.motionfit.models

/**
 * Aggregated activity for one calendar day. Used by the dashboard and the
 * daily/weekly/monthly progress views.
 */
class DaySummary(
    @JvmField val dateIso: String?,
    @JvmField val steps: Int,
    @JvmField val workoutCount: Int,
    @JvmField val workoutMinutes: Int,
)
