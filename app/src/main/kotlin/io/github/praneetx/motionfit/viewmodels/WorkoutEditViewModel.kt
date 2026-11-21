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

import javax.inject.Inject

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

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
    val stateLiveData: LiveData<UiState> = state.asLiveData()

    private val _event = MutableLiveData<OperationResult?>()
    val event: LiveData<OperationResult?> = _event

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
            _event.postValue(result)
        }
    }

    fun delete(workoutId: Long) {
        viewModelScope.launch(Dispatchers.IO) {
            _event.postValue(workoutRepository.delete(workoutId))
        }
    }

    fun consumeEvent() {
        _event.value = null
    }
}
