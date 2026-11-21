package io.github.praneetx.motionfit.viewmodels

import androidx.lifecycle.LiveData
import androidx.lifecycle.ViewModel
import androidx.lifecycle.asLiveData
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel

import io.github.praneetx.motionfit.logic.DayActivity
import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.models.FitnessGoal
import io.github.praneetx.motionfit.repositories.GoalRepository
import io.github.praneetx.motionfit.repositories.StepsRepository
import io.github.praneetx.motionfit.repositories.SummaryRepository

import java.time.LocalDate
import javax.inject.Inject

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/** Daily/weekly/monthly progress data for the Summary screen. */
@HiltViewModel
class SummaryViewModel @Inject constructor(
    private val summaryRepository: SummaryRepository,
    private val goalRepository: GoalRepository,
    private val stepsRepository: StepsRepository,
) : ViewModel() {

    data class UiState(
        val loading: Boolean = true,
        val series: List<DayActivity> = emptyList(),
        val goal: FitnessGoal? = null,
        val stepHistory: List<DailySteps> = emptyList(),
        val errorMessage: String? = null,
    )

    private val _state = MutableStateFlow(UiState())
    val state: StateFlow<UiState> = _state.asStateFlow()
    val stateLiveData: LiveData<UiState> = state.asLiveData()

    /** Only the most recent period request may publish results. */
    private var loadJob: Job? = null

    fun load(start: LocalDate, end: LocalDate) {
        loadJob?.cancel()
        _state.value = _state.value.copy(loading = true, errorMessage = null)
        loadJob = viewModelScope.launch(Dispatchers.IO) {
            val result = summaryRepository.loadDailySeriesResult(start, end)
            val series = result.data
            if (!result.isSuccess() || series == null) {
                _state.value = UiState(
                    loading = false,
                    errorMessage = result.errorMessage
                        ?: "Could not load progress data. Please try again.",
                )
                return@launch
            }
            val allSteps = stepsRepository.getAll()
            _state.value = UiState(
                loading = false,
                series = series,
                goal = goalRepository.getGoal(),
                stepHistory = allSteps.take(STEP_HISTORY_LIMIT),
            )
        }
    }

    private companion object {
        private const val STEP_HISTORY_LIMIT = 7
    }
}
