package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.AppSettings
import io.github.praneetx.motionfit.repositories.DataResetRepository
import io.github.praneetx.motionfit.repositories.RunningSessionRepository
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

/** Settings values and their persistence; alarms and permissions stay in the screen. */
@HiltViewModel
class SettingsViewModel @Inject constructor(
    private val settingsRepository: SettingsRepository,
    private val dataResetRepository: DataResetRepository,
    private val runningSessionRepository: RunningSessionRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        val settings: AppSettings? = null,
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()

    private val _events = MutableSharedFlow<OperationResult>(extraBufferCapacity = 1)
    val events: SharedFlow<OperationResult> = _events.asSharedFlow()

    fun load() {
        _state.value = _state.value.copy(loading = true)
        viewModelScope.launch(Dispatchers.IO) {
            _state.value = UiState(loading = false, settings = settingsRepository.getSettings())
        }
    }

    fun saveReminder(enabled: Boolean, hour: Int, minute: Int) {
        viewModelScope.launch(Dispatchers.IO) {
            val result = settingsRepository.saveReminder(enabled, hour, minute)
            if (result.isSuccess()) {
                reloadQuietly()
            }
            _events.tryEmit(result)
        }
    }

    fun setAutoStepsEnabled(enabled: Boolean) {
        viewModelScope.launch(Dispatchers.IO) {
            val result = settingsRepository.setAutoStepsEnabled(enabled)
            if (result.isSuccess()) {
                reloadQuietly()
            }
            _events.tryEmit(result)
        }
    }

    fun clearAllData() {
        viewModelScope.launch(Dispatchers.IO) {
            runningSessionRepository.discard()
            val result = dataResetRepository.clearAllData()
            if (result.isSuccess()) {
                reloadQuietly()
            }
            _events.tryEmit(result)
        }
    }

    private fun reloadQuietly() {
        _state.value = UiState(loading = false, settings = settingsRepository.getSettings())
    }
}
