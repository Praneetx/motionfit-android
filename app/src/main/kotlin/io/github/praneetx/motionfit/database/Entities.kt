package io.github.praneetx.motionfit.database

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.Index
import androidx.room.PrimaryKey

/**
 * Room mirror of the version-3 schema. The tables intentionally carry no CHECK
 * constraints: Room cannot express them, so validation stays in the
 * repositories (negative steps, positive durations/goals, singleton ids).
 */

@Entity(
    tableName = "daily_steps",
    indices = [Index(value = ["activity_date"], unique = true)],
)
data class DailyStepsEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    @ColumnInfo(name = "activity_date") val activityDate: String,
    @ColumnInfo(defaultValue = "0") val steps: Int = 0,
    @ColumnInfo(defaultValue = "'manual'") val source: String = "manual",
    @ColumnInfo(name = "last_raw_sensor") val lastRawSensor: Long? = null,
    @ColumnInfo(name = "created_at") val createdAt: String,
    @ColumnInfo(name = "updated_at") val updatedAt: String,
)

@Entity(
    tableName = "workouts",
    indices = [
        Index(value = ["workout_date"]),
        Index(value = ["workout_type"]),
    ],
)
data class WorkoutEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    @ColumnInfo(name = "workout_type") val workoutType: String,
    @ColumnInfo(name = "workout_date") val workoutDate: String,
    @ColumnInfo(name = "duration_minutes") val durationMinutes: Int,
    @ColumnInfo(name = "duration_seconds") val durationSeconds: Int? = null,
    @ColumnInfo(name = "step_count") val stepCount: Int? = null,
    val notes: String? = null,
    @ColumnInfo(name = "created_at") val createdAt: String,
    @ColumnInfo(name = "updated_at") val updatedAt: String,
)

@Entity(tableName = "fitness_goals")
data class FitnessGoalEntity(
    @PrimaryKey val id: Int = 1,
    @ColumnInfo(name = "daily_step_goal") val dailyStepGoal: Int,
    @ColumnInfo(name = "daily_workout_minutes_goal") val dailyWorkoutMinutesGoal: Int,
    @ColumnInfo(name = "updated_at") val updatedAt: String,
)

@Entity(tableName = "app_settings")
data class AppSettingEntity(
    @PrimaryKey
    @ColumnInfo(name = "setting_key") val key: String,
    @ColumnInfo(name = "setting_value") val value: String?,
)

@Entity(tableName = "running_sessions")
data class RunningSessionEntity(
    @PrimaryKey val id: Long = 1,
    val status: String,
    @ColumnInfo(name = "started_at") val startedAt: String,
    @ColumnInfo(name = "started_elapsed_ms") val startedElapsedMs: Long,
    @ColumnInfo(name = "accumulated_ms", defaultValue = "0") val accumulatedMs: Long = 0,
    @ColumnInfo(name = "duration_ms", defaultValue = "0") val durationMs: Long = 0,
    @ColumnInfo(name = "last_resumed_elapsed_ms") val lastResumedElapsedMs: Long? = null,
    @ColumnInfo(name = "step_count", defaultValue = "0") val stepCount: Int = 0,
    @ColumnInfo(name = "start_raw_steps") val startRawSteps: Long? = null,
    @ColumnInfo(name = "last_raw_steps") val lastRawSteps: Long? = null,
    @ColumnInfo(name = "boot_count", defaultValue = "-1") val bootCount: Int = -1,
    @ColumnInfo(defaultValue = "0") val interrupted: Boolean = false,
    @ColumnInfo(name = "created_at") val createdAt: String,
    @ColumnInfo(name = "updated_at") val updatedAt: String,
)
