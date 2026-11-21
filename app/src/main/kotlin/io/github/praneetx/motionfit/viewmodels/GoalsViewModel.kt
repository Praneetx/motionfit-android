package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData
import androidx.lifecycle.ViewModel
import androidx.lifecycle.asLiveData
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.models.DaySummary
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.repositories.GoalRepository
import io.github.praneetx.motionfit.repositories.SummaryRepository
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

import javax.inject.Inject

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/** Goals plus today's real totals for the goal progress bars. */
@HiltViewModel
class GoalsViewModel @Inject constructor(
    private val goalRepository: GoalRepository,
    private val summaryRepository: SummaryRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        val goal: FitnessGoal? = null,
        val today: DaySummary = DaySummary(null, 0, 0, 0),
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()
    val stateLiveData: LiveData<UiState> = state.asLiveData()

    private val _event = MutableLiveData<OperationResult?>()
    val event: LiveData<OperationResult?> = _event

    fun load() {
        _state.value = _state.value.copy(loading = true)
        viewModelScope.launch(Dispatchers.IO) {
            val goal = goalRepository.getGoal()
            val today = summaryRepository.getDaySummary(DateUtils.todayIso())
            _state.value = UiState(loading = false, goal = goal, today = today)
        }
    }

    fun save(stepGoal: Int, minutesGoal: Int) {
        viewModelScope.launch(Dispatchers.IO) {
            _event.postValue(goalRepository.saveGoal(stepGoal, minutesGoal))
        }
    }

    fun consumeEvent() {
        _event.value = null
    }
}
