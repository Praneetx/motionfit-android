package io.github.praneetx.motionfit.di

import android.content.Context

import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent

import io.github.praneetx.motionfit.database.AppSettingsDao
import io.github.praneetx.motionfit.database.DailyStepsDao
import io.github.praneetx.motionfit.database.FitnessGoalDao
import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.database.RunningSessionDao
import io.github.praneetx.motionfit.database.WorkoutDao

import javax.inject.Singleton

/** Wires the single Room database and its DAOs into the Hilt graph. */
@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {

    @Provides
    @Singleton
    fun provideDatabase(@ApplicationContext context: Context): MotionfitDatabase =
        MotionfitDatabase.getInstance(context)

    @Provides
    fun provideDailyStepsDao(database: MotionfitDatabase): DailyStepsDao =
        database.dailyStepsDao()

    @Provides
    fun provideWorkoutDao(database: MotionfitDatabase): WorkoutDao =
        database.workoutDao()

    @Provides
    fun provideFitnessGoalDao(database: MotionfitDatabase): FitnessGoalDao =
        database.fitnessGoalDao()

    @Provides
    fun provideAppSettingsDao(database: MotionfitDatabase): AppSettingsDao =
        database.appSettingsDao()

    @Provides
    fun provideRunningSessionDao(database: MotionfitDatabase): RunningSessionDao =
        database.runningSessionDao()
}
