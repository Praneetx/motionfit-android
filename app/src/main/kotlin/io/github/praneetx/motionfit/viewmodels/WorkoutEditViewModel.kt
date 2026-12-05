package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.repositories.WorkoutRepository
import io.github.praneetx.motionfit.utils.OperationResult

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

import javax.inject.Inject

/** Loads, saves and deletes one workout for the editor screen. */
@HiltViewModel
class WorkoutEditViewModel @Inject constructor(
    private val workoutRepository: WorkoutRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = false,
        val workout: Workout? = null,
        val missing: Boolean = false,
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()

    private val _events = MutableSharedFlow<OperationResult>(extraBufferCapacity = 1)
    val events: Flow<OperationResult> = _events.asSharedFlow()

    fun load(workoutId: Long) {
        _state.value = UiState(loading = true)
        viewModelScope.launch(Dispatchers.IO) {
            val workout = workoutRepository.getById(workoutId)
            _state.value = if (workout == null) {
                UiState(loading = false, missing = true)
            } else {
                UiState(loading = false, workout = workout)
            }
        }
    }

    /** Inserts when the workout has no id, otherwise updates. */
    fun save(workout: Workout) {
        viewModelScope.launch(Dispatchers.IO) {
            val result = if (workout.id > 0L) {
                workoutRepository.update(workout)
            } else {
                workoutRepository.insert(workout)
            }
            _events.emit(result)
        }
    }

    fun delete(workoutId: Long) {
        viewModelScope.launch(Dispatchers.IO) {
            _events.emit(workoutRepository.delete(workoutId))
        }
    }
}
