package io.github.praneetx.motionfit.repositories

import android.content.Context
import android.util.Log

import io.github.praneetx.motionfit.models.DashboardData
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.LoadResult

/**
 * Collects everything the dashboard needs from the other repositories.
 * The result wrapper lets the Activity tell a failed read apart from a real
 * day with zero steps and no workouts.
 */
class DashboardRepository {

    private val summaryRepository: SummaryRepository
    private val goalRepository: GoalRepository
    private val workoutRepository: WorkoutRepository

    constructor(context: Context) : this(
        SummaryRepository(context),
        GoalRepository(context),
        WorkoutRepository(context),
    )

    constructor(
        summaryRepository: SummaryRepository,
        goalRepository: GoalRepository,
        workoutRepository: WorkoutRepository,
    ) {
        this.summaryRepository = summaryRepository
        this.goalRepository = goalRepository
        this.workoutRepository = workoutRepository
    }

    /**
     * Loads the dashboard for one date.
     *
     * A successful result may contain zero steps and an empty workout list;
     * that is a real empty day. Any database/query failure is returned as an
     * error instead of being disguised as zeros.
     */
    fun loadResult(dateIso: String?): LoadResult<DashboardData> {
        if (!DateUtils.isValidIsoDate(dateIso)) {
            return LoadResult.error("The selected date is not valid.")
        }
        val date = dateIso!!
        return try {
            val day = summaryRepository.loadDaySummary(date)
            val goal = goalRepository.getGoal()
            val recentWorkouts = workoutRepository.loadWorkouts(null, null, RECENT_WORKOUT_LIMIT)
            LoadResult.success(
                DashboardData(
                    date,
                    day.steps,
                    day.workoutCount,
                    day.workoutMinutes,
                    goal.dailyStepGoal,
                    goal.dailyWorkoutMinutesGoal,
                    recentWorkouts,
                )
            )
        } catch (e: RuntimeException) {
            Log.e(TAG, "Could not load dashboard for $date", e)
            LoadResult.error("Could not load your activity data. Please try again.")
        }
    }

    /** Legacy wrapper: loads the dashboard for one date, or `null` if it failed. */
    fun load(dateIso: String?): DashboardData? {
        val result = loadResult(dateIso)
        return if (result.isSuccess()) result.data else null
    }

    private companion object {
        private const val TAG = "DashboardRepository"
        private const val RECENT_WORKOUT_LIMIT = 5
    }
}
