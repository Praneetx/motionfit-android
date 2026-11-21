package io.github.praneetx.motionfit.database

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Transaction

/**
 * DAOs for the version-3 schema.
 *
 * Simple reads and single-row writes go through Room here. The step checkpoint
 * compare-and-swap writes and the "finish run" transaction stay as raw SQL in
 * the repositories, because they depend on conditional WHERE clauses and
 * multi-table atomicity that a DAO cannot express without hiding the contract.
 */

@Dao
interface DailyStepsDao {

    @Query("SELECT * FROM daily_steps WHERE activity_date = :date LIMIT 1")
    fun getByDate(date: String): DailyStepsEntity?

    @Query("SELECT * FROM daily_steps ORDER BY activity_date DESC")
    fun getAll(): List<DailyStepsEntity>

    @Query("SELECT steps FROM daily_steps WHERE activity_date = :date LIMIT 1")
    fun getSteps(date: String): Int?

    @Query(
        "SELECT activity_date AS date, steps AS steps FROM daily_steps" +
            " WHERE activity_date BETWEEN :start AND :end",
    )
    fun getStepsInRange(start: String, end: String): List<StepDayRow>
}

data class StepDayRow(
    val date: String,
    val steps: Int,
)

@Dao
interface WorkoutDao {

    @Insert(onConflict = OnConflictStrategy.ABORT)
    fun insert(workout: WorkoutEntity): Long

    /** Partial update that leaves the original created_at untouched. */
    @Query(
        "UPDATE workouts SET workout_type = :workoutType, workout_date = :workoutDate," +
            " duration_minutes = :durationMinutes, duration_seconds = :durationSeconds," +
            " step_count = :stepCount, notes = :notes, updated_at = :updatedAt" +
            " WHERE id = :id",
    )
    fun update(
        id: Long,
        workoutType: String,
        workoutDate: String,
        durationMinutes: Int,
        durationSeconds: Int?,
        stepCount: Int?,
        notes: String?,
        updatedAt: String,
    ): Int

    @Query("DELETE FROM workouts WHERE id = :id")
    fun deleteById(id: Long): Int

    @Query("DELETE FROM workouts")
    fun deleteAll(): Int

    @Query("SELECT * FROM workouts WHERE id = :id LIMIT 1")
    fun getById(id: Long): WorkoutEntity?

    @Query(
        "SELECT IFNULL(SUM(duration_minutes), 0) FROM workouts" +
            " WHERE workout_date = :date",
    )
    fun minutesForDate(date: String): Int

    @Query(
        "SELECT workout_date AS date, COUNT(*) AS workoutCount," +
            " IFNULL(SUM(duration_minutes), 0) AS workoutMinutes" +
            " FROM workouts WHERE workout_date = :date GROUP BY workout_date",
    )
    fun totalsForDate(date: String): WorkoutDayTotals?

    @Query(
        "SELECT workout_date AS date, COUNT(*) AS workoutCount," +
            " IFNULL(SUM(duration_minutes), 0) AS workoutMinutes" +
            " FROM workouts WHERE workout_date BETWEEN :start AND :end" +
            " GROUP BY workout_date",
    )
    fun totalsInRange(start: String, end: String): List<WorkoutDayTotals>

    @Query(
        "SELECT * FROM workouts" +
            " WHERE (:type IS NULL OR workout_type = :type)" +
            " AND (:date IS NULL OR workout_date = :date)" +
            " ORDER BY workout_date DESC, id DESC" +
            " LIMIT CASE WHEN :limit > 0 THEN :limit ELSE -1 END",
    )
    fun query(type: String?, date: String?, limit: Int): List<WorkoutEntity>
}

data class WorkoutDayTotals(
    val date: String,
    val workoutCount: Int,
    val workoutMinutes: Int,
)

@Dao
interface FitnessGoalDao {

    @Query("SELECT * FROM fitness_goals WHERE id = 1 LIMIT 1")
    fun get(): FitnessGoalEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(goal: FitnessGoalEntity)
}

@Dao
interface AppSettingsDao {

    @Query("SELECT * FROM app_settings")
    fun getAll(): List<AppSettingEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsert(setting: AppSettingEntity)

    @Transaction
    fun upsertAll(settings: List<AppSettingEntity>) {
        settings.forEach { upsert(it) }
    }
}

@Dao
interface RunningSessionDao {

    @Query("SELECT * FROM running_sessions WHERE id = 1 LIMIT 1")
    fun get(): RunningSessionEntity?

    @Query("DELETE FROM running_sessions")
    fun deleteAll(): Int
}
