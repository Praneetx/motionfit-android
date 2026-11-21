package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import androidx.lifecycle.asLiveData
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.repositories.WorkoutRepository
import io.github.praneetx.motionfit.utils.OperationResult

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

import javax.inject.Inject

/** The workout history list plus its optional type filter. */
@HiltViewModel
class WorkoutsViewModel @Inject constructor(
    private val workoutRepository: WorkoutRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        val workouts: List<Workout> = emptyList(),
        val errorMessage: String? = null,
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()
    val stateLiveData: LiveData<UiState> = state.asLiveData()

    private val _event = MutableLiveData<OperationResult?>()
    val event: LiveData<OperationResult?> = _event

    private var activeFilter: String? = null
    private var loadJob: Job? = null

    fun load(typeFilter: String?) {
        activeFilter = typeFilter
        loadJob?.cancel()
        _state.value = _state.value.copy(loading = true, errorMessage = null)
        loadJob = viewModelScope.launch(Dispatchers.IO) {
            val result = workoutRepository.loadWorkoutsResult(typeFilter, null, 0)
            val workouts = result.data
            _state.value = if (result.isSuccess() && workouts != null) {
                UiState(loading = false, workouts = workouts)
            } else {
                UiState(
                    loading = false,
                    errorMessage = result.errorMessage ?: "Could not load workouts. Please try again.",
                )
            }
        }
    }

    fun reload() {
        load(activeFilter)
    }

    fun delete(workoutId: Long) {
        viewModelScope.launch(Dispatchers.IO) {
            val result = workoutRepository.delete(workoutId)
            _event.postValue(result)
            if (result.isSuccess()) {
                val reload = workoutRepository.loadWorkoutsResult(activeFilter, null, 0)
                val workouts = reload.data
                _state.value =
                    if (reload.isSuccess() && workouts != null) {
                        UiState(loading = false, workouts = workouts)
                    } else {
                        UiState(
                            loading = false,
                            errorMessage = reload.errorMessage
                                ?: "Could not load workouts. Please try again.",
                        )
                    }
            }
        }
    }

    fun consumeEvent() {
        _event.value = null
    }
}
