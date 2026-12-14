package io.github.praneetx.motionfit.di

import android.content.Context

import io.github.praneetx.motionfit.data.NativeStore
import io.github.praneetx.motionfit.repositories.RunningSessionRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.StepsRepository

/**
 * Lightweight replacement for the native Hilt entry point: hands the service
 * and broadcast receivers repository adapters over the shared SQLite file.
 */
class AppRepositories private constructor(private val store: NativeStore) {

    private val settings = SettingsRepository(store)
    private val steps = StepsRepository(store)
    private val running = RunningSessionRepository(store)

    fun settingsRepository(): SettingsRepository = settings
    fun stepsRepository(): StepsRepository = steps
    fun runningSessionRepository(): RunningSessionRepository = running

    companion object {
        fun from(context: Context): AppRepositories =
            AppRepositories(NativeStore.get(context.applicationContext))
    }
}

object AppRepositoriesEntryPoint {
    @JvmStatic
    fun from(context: Context): AppRepositories = AppRepositories.from(context)
}
