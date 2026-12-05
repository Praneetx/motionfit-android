package io.github.praneetx.motionfit.viewmodels

import android.app.Application
import android.content.Context

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider

import app.cash.turbine.test

import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.GoalRepository
import io.github.praneetx.motionfit.repositories.RunningSessionRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository

import kotlin.time.Duration.Companion.seconds

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith

import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/** Flow-level checks for settings persistence and the clear-data event. */
@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class, sdk = [34])
class SettingsViewModelTest {

    private lateinit var database: MotionfitDatabase
    private lateinit var settingsRepository: SettingsRepository
    private lateinit var goalRepository: GoalRepository
    private lateinit var viewModel: SettingsViewModel

    @Before
    fun setUp() {
        Dispatchers.setMain(UnconfinedTestDispatcher())
        val context: Context = ApplicationProvider.getApplicationContext()
        database = Room.inMemoryDatabaseBuilder(context, MotionfitDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        settingsRepository = SettingsRepository(context, database.appSettingsDao())
        goalRepository = GoalRepository(context, database.fitnessGoalDao())
        viewModel = SettingsViewModel(
            settingsRepository,
            DataResetRepository(database),
            RunningSessionRepository(database),
        )
    }

    @After
    fun tearDown() {
        database.close()
        Dispatchers.resetMain()
    }

    @Test
    fun loadExposesStoredDefaults() = runBlocking {
        viewModel.state.test(timeout = 10.seconds) {
            assertTrue(awaitItem().loading)

            viewModel.load()

            val loaded = awaitItem()
            assertFalse(loaded.loading)
            val settings = requireNotNull(loaded.settings)
            assertFalse(settings.isReminderEnabled)
            assertEquals(18, settings.reminderHour)
            assertEquals(0, settings.reminderMinute)
            assertFalse(settings.isAutoStepsEnabled)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun saveReminderPersistsAndEmitsSuccess() = runBlocking {
        viewModel.events.test(timeout = 10.seconds) {
            viewModel.saveReminder(true, 7, 30)

            assertTrue(awaitItem().isSuccess())
        }

        val settings = settingsRepository.getSettings()
        assertTrue(settings.isReminderEnabled)
        assertEquals(7, settings.reminderHour)
        assertEquals(30, settings.reminderMinute)
    }

    @Test
    fun setAutoStepsEnabledPersistsAndEmitsSuccess() = runBlocking {
        viewModel.events.test(timeout = 10.seconds) {
            viewModel.setAutoStepsEnabled(true)

            assertTrue(awaitItem().isSuccess())
        }

        assertTrue(settingsRepository.getSettings().isAutoStepsEnabled)
    }

    @Test
    fun clearAllDataRestoresDefaultsAndEmitsSuccess() = runBlocking {
        assertTrue(goalRepository.saveGoal(6000, 45).isSuccess())
        assertTrue(settingsRepository.setAutoStepsEnabled(true).isSuccess())
        assertTrue(settingsRepository.setOnboardingCompleted(true).isSuccess())

        viewModel.events.test(timeout = 10.seconds) {
            viewModel.clearAllData()

            assertTrue(awaitItem().isSuccess())
        }

        val goal = goalRepository.getGoal()
        assertEquals(8000, goal.dailyStepGoal)
        assertEquals(30, goal.dailyWorkoutMinutesGoal)
        val settings = settingsRepository.getSettings()
        assertFalse(settings.isAutoStepsEnabled)
        assertFalse(settings.isOnboardingCompleted)
        assertFalse(settings.isReminderEnabled)
        assertEquals(18, settings.reminderHour)
    }
}
