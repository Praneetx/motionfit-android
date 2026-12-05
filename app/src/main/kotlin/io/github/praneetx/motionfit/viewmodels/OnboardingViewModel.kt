package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.AppSettings
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.repositories.GoalRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.utils.OperationResult

import javax.inject.Inject

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/** First-run values and their save/skip outcomes. */
@HiltViewModel
class OnboardingViewModel @Inject constructor(
    private val goalRepository: GoalRepository,
    private val settingsRepository: SettingsRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        val goal: FitnessGoal? = null,
        val autoStepsEnabled: Boolean = false,
    )

    /** Which saved value failed, so the screen can show its own message. */
    enum class Stage { GOAL, AUTO, ONBOARDING }

    data class Event(val stage: Stage, val result: OperationResult)

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()

    private val _events = MutableSharedFlow<Event>(extraBufferCapacity = 1)
    val events: SharedFlow<Event> = _events.asSharedFlow()

    fun load() {
        _state.value = _state.value.copy(loading = true)
        viewModelScope.launch(Dispatchers.IO) {
            val goal = goalRepository.getGoal()
            val settings: AppSettings = settingsRepository.getSettings()
            _state.value = UiState(
                loading = false,
                goal = goal,
                autoStepsEnabled = settings.isAutoStepsEnabled,
            )
        }
    }

    fun finish(stepGoal: Int, minutesGoal: Int, autoStepsEnabled: Boolean) {
        viewModelScope.launch(Dispatchers.IO) {
            val goalResult = goalRepository.saveGoal(stepGoal, minutesGoal)
            if (!goalResult.isSuccess()) {
                _events.tryEmit(Event(Stage.GOAL, goalResult))
                return@launch
            }
            val autoResult = settingsRepository.setAutoStepsEnabled(autoStepsEnabled)
            if (!autoResult.isSuccess()) {
                _events.tryEmit(Event(Stage.AUTO, autoResult))
                return@launch
            }
            _events.tryEmit(
                Event(Stage.ONBOARDING, settingsRepository.setOnboardingCompleted(true))
            )
        }
    }

    fun skip() {
        viewModelScope.launch(Dispatchers.IO) {
            _events.tryEmit(
                Event(Stage.ONBOARDING, settingsRepository.setOnboardingCompleted(true))
            )
        }
    }
}
