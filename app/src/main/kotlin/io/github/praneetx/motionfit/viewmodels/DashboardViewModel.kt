package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import androidx.lifecycle.asLiveData
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.DashboardData
import io.github.praneetx.motionfit.repositories.DashboardRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.WorkoutRepository
import io.github.praneetx.motionfit.utils.OperationResult

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

import javax.inject.Inject

/** Data for the Today screen; Android views observe [stateLiveData]. */
@HiltViewModel
class DashboardViewModel @Inject constructor(
    private val dashboardRepository: DashboardRepository,
    private val workoutRepository: WorkoutRepository,
    private val settingsRepository: SettingsRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        /** null while the one-time onboarding check is still running. */
        val onboardingCompleted: Boolean? = null,
        val dateIso: String? = null,
        val data: DashboardData? = null,
        val errorMessage: String? = null,
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()
    val stateLiveData: LiveData<UiState> = state.asLiveData()

    private val _event = MutableLiveData<OperationResult?>()
    val event: LiveData<OperationResult?> = _event

    /**
     * Reads the onboarding flag first. Only a completed user gets dashboard
     * data; the screen is what decides to redirect.
     */
    fun start(dateIso: String) {
        viewModelScope.launch(Dispatchers.IO) {
            val completed = settingsRepository.isOnboardingCompleted()
            if (!completed) {
                _state.value = UiState(loading = false, onboardingCompleted = false, dateIso = dateIso)
                return@launch
            }
            val result = dashboardRepository.loadResult(dateIso)
            val data = result.data
            _state.value = if (result.isSuccess() && data != null) {
                UiState(loading = false, onboardingCompleted = true, dateIso = dateIso, data = data)
            } else {
                UiState(
                    loading = false,
                    onboardingCompleted = true,
                    dateIso = dateIso,
                    errorMessage = result.errorMessage ?: DEFAULT_ERROR,
                )
            }
        }
    }

    fun load(dateIso: String) {
        _state.value = _state.value.copy(loading = true, dateIso = dateIso, errorMessage = null)
        viewModelScope.launch(Dispatchers.IO) {
            val result = dashboardRepository.loadResult(dateIso)
            val data = result.data
            _state.value = if (result.isSuccess() && data != null) {
                UiState(loading = false, onboardingCompleted = true, dateIso = dateIso, data = data)
            } else {
                UiState(
                    loading = false,
                    onboardingCompleted = true,
                    dateIso = dateIso,
                    errorMessage = result.errorMessage ?: DEFAULT_ERROR,
                )
            }
        }
    }

    fun deleteWorkout(workoutId: Long) {
        viewModelScope.launch(Dispatchers.IO) {
            val result = workoutRepository.delete(workoutId)
            _event.postValue(result)
            if (result.isSuccess()) {
                _state.value.dateIso?.let { load(it) }
            }
        }
    }

    fun consumeEvent() {
        _event.value = null
    }

    private companion object {
        private const val DEFAULT_ERROR = "Could not load your activity data. Please try again."
    }
}
