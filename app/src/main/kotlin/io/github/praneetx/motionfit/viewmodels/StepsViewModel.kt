package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.LiveData
import androidx.lifecycle.ViewModel
import androidx.lifecycle.asLiveData
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.StepsRepository

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

import javax.inject.Inject

/** One selected day plus the full step history for the Steps screen. */
@HiltViewModel
class StepsViewModel @Inject constructor(
    private val stepsRepository: StepsRepository,
    private val settingsRepository: SettingsRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        val selectedDate: String? = null,
        val selectedSteps: Int = 0,
        val history: List<DailySteps> = emptyList(),
        val autoStepsEnabled: Boolean = false,
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()
    val stateLiveData: LiveData<UiState> = state.asLiveData()

    fun load(dateIso: String) {
        _state.value = _state.value.copy(loading = true, selectedDate = dateIso)
        viewModelScope.launch(Dispatchers.IO) {
            val record = stepsRepository.getForDate(dateIso)
            val history = stepsRepository.getAll()
            val autoSteps = settingsRepository.isAutoStepsEnabled()
            _state.value = UiState(
                loading = false,
                selectedDate = dateIso,
                selectedSteps = record?.steps ?: 0,
                history = history,
                autoStepsEnabled = autoSteps,
            )
        }
    }
}
