package io.github.praneetx.motionfit.di

import android.content.Context

import dagger.hilt.EntryPoint
import dagger.hilt.InstallIn
import dagger.hilt.android.EntryPointAccessors
import dagger.hilt.components.SingletonComponent

import io.github.praneetx.motionfit.repositories.RunningSessionRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.StepsRepository

/**
 * Gives the components Hilt cannot inject directly (broadcast receivers and the
 * service's static helpers) the same singleton repository instances as the rest
 * of the app.
 */
@EntryPoint
@InstallIn(SingletonComponent::class)
interface AppRepositoriesEntryPoint {

    fun settingsRepository(): SettingsRepository

    fun stepsRepository(): StepsRepository

    fun runningSessionRepository(): RunningSessionRepository

    companion object {
        fun from(context: Context): AppRepositoriesEntryPoint =
            EntryPointAccessors.fromApplication(
                context.applicationContext,
                AppRepositoriesEntryPoint::class.java,
            )
    }
}
