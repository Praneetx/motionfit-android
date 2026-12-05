package io.github.praneetx.motionfit.viewmodels

import android.app.Application
import android.content.Context

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider

import app.cash.turbine.test

import io.github.praneetx.motionfit.database.MotionfitDatabase
import io.github.praneetx.motionfit.repositories.GoalRepository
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

/** Flow-level checks for first-run state and its save/skip events. */
@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class, sdk = [34])
class OnboardingViewModelTest {

    private lateinit var database: MotionfitDatabase
    private lateinit var settingsRepository: SettingsRepository
    private lateinit var goalRepository: GoalRepository
    private lateinit var viewModel: OnboardingViewModel

    @Before
    fun setUp() {
        Dispatchers.setMain(UnconfinedTestDispatcher())
        val context: Context = ApplicationProvider.getApplicationContext()
        database = Room.inMemoryDatabaseBuilder(context, MotionfitDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        settingsRepository = SettingsRepository(context, database.appSettingsDao())
        goalRepository = GoalRepository(context, database.fitnessGoalDao())
        // Open the in-memory database in setup so turbine waits only for the event.
        settingsRepository.isOnboardingCompleted()
        goalRepository.getGoal()
        viewModel = OnboardingViewModel(goalRepository, settingsRepository)
    }

    @After
    fun tearDown() {
        database.close()
        Dispatchers.resetMain()
    }

    @Test
    fun loadExposesDefaultsAndAutoStepsFlag() = runBlocking {
        viewModel.state.test(timeout = 10.seconds) {
            assertTrue(awaitItem().loading)

            viewModel.load()

            val loaded = awaitItem()
            assertFalse(loaded.loading)
            assertEquals(8000, loaded.goal?.dailyStepGoal)
            assertEquals(30, loaded.goal?.dailyWorkoutMinutesGoal)
            assertFalse(loaded.autoStepsEnabled)
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun skipPersistsCompletionAndEmitsOnboardingEvent() = runBlocking {
        viewModel.events.test(timeout = 10.seconds) {
            viewModel.skip()

            val event = awaitItem()
            assertEquals(OnboardingViewModel.Stage.ONBOARDING, event.stage)
            assertTrue(event.result.isSuccess())
        }

        assertTrue(settingsRepository.isOnboardingCompleted())
    }

    @Test
    fun finishSavesShownValuesAndEmitsOnboardingEvent() = runBlocking {
        viewModel.events.test(timeout = 10.seconds) {
            viewModel.finish(6000, 45, true)

            val event = awaitItem()
            assertEquals(OnboardingViewModel.Stage.ONBOARDING, event.stage)
            assertTrue(event.result.isSuccess())
        }

        val goal = goalRepository.getGoal()
        assertEquals(6000, goal.dailyStepGoal)
        assertEquals(45, goal.dailyWorkoutMinutesGoal)
        assertTrue(settingsRepository.getSettings().isAutoStepsEnabled)
        assertTrue(settingsRepository.isOnboardingCompleted())
    }
}
