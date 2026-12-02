package io.github.praneetx.motionfit.viewmodels

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.IBinder

import androidx.annotation.StringRes
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope

import dagger.hilt.android.lifecycle.HiltViewModel
import dagger.hilt.android.qualifiers.ApplicationContext

import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.logic.RunningSnapshot
import io.github.praneetx.motionfit.logic.RunningSnapshotStatus
import io.github.praneetx.motionfit.services.ActivityTrackingService

import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

import javax.inject.Inject

/** Exact duration and steps saved by a successful stop. */
data class RunningSummary(val durationMs: Long, val stepCount: Int?)

/** The frozen confirmation values shown before Stop and Save. */
data class RunningStopConfirmation(
    val durationMs: Long,
    val stepCount: Int?,
    val interrupted: Boolean,
)

/** A terminal problem that needs the Retry action. */
data class RunningScreenError(val title: String, val body: String)

sealed interface RunningEvent {
    data class Toast(@StringRes val message: Int) : RunningEvent
    data object AnnounceSaved : RunningEvent
}

data class RunningUiState(
    val snapshot: RunningSnapshot = RunningSnapshot(
        status = RunningSnapshotStatus.READY,
        durationMs = 0L,
        stepCount = null,
        cadence = null,
        sensorAvailable = false,
        foregroundTracking = false,
        notificationsAllowed = false,
        startedAt = null,
    ),
    val connected: Boolean = false,
    val finishing: Boolean = false,
    val summary: RunningSummary? = null,
    val error: RunningScreenError? = null,
    val stopConfirmation: RunningStopConfirmation? = null,
    val discardConfirmation: Boolean = false,
    /** Bumped when permission/foreground checks must be re-read. */
    val refreshToken: Int = 0,
)

/**
 * Binds the single tracking service for the Run route.
 *
 * The service still owns the clock, sensor baseline and the exactly-once
 * finish transaction. This ViewModel only mirrors immutable snapshots,
 * forwards commands and keeps the summary across configuration changes, just
 * as the old Activity's saved-instance state did.
 */
@HiltViewModel
class RunningViewModel @Inject constructor(
    @ApplicationContext private val app: Context,
    private val savedStateHandle: SavedStateHandle,
) : ViewModel(), ServiceConnection {

    private val _state = MutableStateFlow(RunningUiState(summary = readSummary()))
    val state = _state.asStateFlow()

    private val _events = MutableSharedFlow<RunningEvent>(extraBufferCapacity = 8)
    val events = _events.asSharedFlow()

    private var service: ActivityTrackingService? = null
    private var bound = false
    private var active = false
    private var pendingStopRequest = false
    private var ticker: Job? = null

    private val listener = ActivityTrackingService.RunningListener { snapshot ->
        if (!active) {
            return@RunningListener
        }
        _state.update { current ->
            if (current.finishing || current.summary != null || current.error != null) {
                current
            } else {
                current.copy(snapshot = snapshot, connected = true)
            }
        }
    }

    /** Binds while the route is visible; safe to call repeatedly. */
    fun start() {
        if (active) {
            return
        }
        active = true
        bind()
        ticker?.cancel()
        ticker = viewModelScope.launch {
            while (isActive) {
                delay(TICK_INTERVAL_MS)
                tick()
            }
        }
    }

    /** Unbinds when the route leaves the foreground; the run itself continues. */
    fun stop() {
        active = false
        ticker?.cancel()
        ticker = null
        service?.removeRunningListener(listener)
        service = null
        if (bound) {
            try {
                app.unbindService(this)
            } catch (ignored: IllegalArgumentException) {
                // Already disconnected.
            }
            bound = false
        }
        _state.update { it.copy(connected = false) }
    }

    override fun onCleared() {
        stop()
    }

    override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
        if (!active) {
            return
        }
        val localBinder = binder as? ActivityTrackingService.LocalBinder
        if (localBinder == null) {
            enterError()
            return
        }
        val boundService = localBinder.getService()
        service = boundService
        boundService.addRunningListener(listener)
        renderSnapshot(boundService.getRunningSnapshot())
        _state.update { it.copy(connected = true) }
        if (pendingStopRequest) {
            pendingStopRequest = false
            showStopConfirmation(boundService)
        }
    }

    override fun onServiceDisconnected(name: ComponentName?) {
        service = null
        if (active) {
            enterError()
        }
    }

    /** Re-reads the live snapshot after returning from settings or a dialog. */
    fun refresh() {
        ActivityTrackingService.refresh(app)
        val current = _state.value
        if (!active || current.finishing || current.summary != null || current.error != null) {
            return
        }
        _state.update { it.copy(refreshToken = it.refreshToken + 1) }
        service?.let { renderSnapshot(it.getRunningSnapshot()) }
    }

    /** Re-evaluates the service and snapshot after a permission result. */
    fun onPermissionsChanged() {
        ActivityTrackingService.refresh(app)
        val current = _state.value
        if (current.finishing || current.summary != null || current.error != null) {
            return
        }
        _state.update { it.copy(refreshToken = it.refreshToken + 1) }
        service?.let { renderSnapshot(it.getRunningSnapshot()) }
    }

    /** A notification Stop tap arrives before or after binding. */
    fun requestStopWhenConnected() {
        val boundService = service
        if (boundService == null) {
            pendingStopRequest = true
            return
        }
        showStopConfirmation(boundService)
    }

    fun startRun() {
        val boundService = service
        if (boundService == null) {
            toast(R.string.running_could_not_start)
            return
        }
        if (!boundService.startRun().isSuccess()) {
            toast(R.string.running_could_not_start)
            return
        }
        clearSummary()
        _state.update { it.copy(error = null) }
        renderSnapshot(boundService.getRunningSnapshot())
    }

    fun togglePauseResume() {
        val boundService = service ?: return
        val status = _state.value.snapshot.status
        if (status != RunningSnapshotStatus.RUNNING && status != RunningSnapshotStatus.PAUSED) {
            return
        }
        val result = if (status == RunningSnapshotStatus.RUNNING) {
            boundService.pauseRun()
        } else {
            boundService.resumeRun()
        }
        if (!result.isSuccess()) {
            toast(R.string.running_action_failed)
            return
        }
        renderSnapshot(boundService.getRunningSnapshot())
    }

    fun resumeInterruptedRun() {
        val boundService = service
        if (boundService == null) {
            toast(R.string.running_action_failed)
            return
        }
        if (!boundService.resumeRun().isSuccess()) {
            toast(R.string.running_action_failed)
            return
        }
        pendingStopRequest = false
        renderSnapshot(boundService.getRunningSnapshot())
    }

    fun requestStopConfirmation() {
        val boundService = service ?: return
        showStopConfirmation(boundService)
    }

    fun dismissStopConfirmation() {
        _state.update { it.copy(stopConfirmation = null) }
    }

    fun confirmFinish() {
        val confirmed = _state.value.stopConfirmation ?: return
        _state.update { it.copy(stopConfirmation = null) }
        val boundService = service
        if (boundService == null) {
            toast(R.string.running_could_not_save)
            return
        }
        _state.update { it.copy(finishing = true) }
        val result = boundService.finishRun()
        if (!result.isSuccess()) {
            val detail = result.message?.let { "\n\n$it" }.orEmpty()
            _state.update {
                it.copy(
                    finishing = false,
                    error = RunningScreenError(
                        title = app.getString(R.string.running_save_failed_title),
                        body = app.getString(R.string.running_save_failed_body) + detail,
                    ),
                )
            }
            return
        }
        val savedDuration = boundService.getLastFinishedDurationMs()
            .takeIf { it >= 0L }
            ?: confirmed.durationMs
        val summary = RunningSummary(savedDuration, boundService.getLastFinishedStepCount())
        writeSummary(summary)
        _state.update { it.copy(finishing = false, summary = summary) }
        _events.tryEmit(RunningEvent.AnnounceSaved)
    }

    fun requestDiscardConfirmation() {
        if (service == null || _state.value.finishing) {
            return
        }
        _state.update { it.copy(discardConfirmation = true) }
    }

    fun dismissDiscardConfirmation() {
        _state.update { it.copy(discardConfirmation = false) }
    }

    fun confirmDiscard() {
        _state.update { it.copy(discardConfirmation = false) }
        val boundService = service
        if (boundService == null) {
            toast(R.string.running_could_not_discard)
            return
        }
        if (!boundService.discardRun().isSuccess()) {
            toast(R.string.running_could_not_discard)
            return
        }
        clearSummary()
        _state.update { it.copy(error = null) }
        renderSnapshot(boundService.getRunningSnapshot())
        toast(R.string.running_announce_discarded)
    }

    fun retry() {
        if (service == null) {
            bind()
            return
        }
        _state.update { it.copy(error = null) }
        service?.let { renderSnapshot(it.getRunningSnapshot()) }
    }

    private fun bind() {
        if (bound) {
            return
        }
        bound = try {
            app.bindService(
                Intent(app, ActivityTrackingService::class.java),
                this,
                Context.BIND_AUTO_CREATE,
            )
        } catch (e: RuntimeException) {
            false
        }
        if (!bound) {
            enterError()
        }
    }

    private fun tick() {
        val current = _state.value
        if (!active || current.finishing || current.summary != null || current.error != null) {
            return
        }
        if (current.snapshot.status != RunningSnapshotStatus.RUNNING) {
            return
        }
        val boundService = service ?: return
        _state.update { it.copy(snapshot = boundService.getRunningSnapshot()) }
    }

    private fun renderSnapshot(snapshot: RunningSnapshot) {
        _state.update { current ->
            if (current.finishing || current.summary != null || current.error != null) {
                current
            } else {
                current.copy(snapshot = snapshot, connected = true)
            }
        }
    }

    private fun showStopConfirmation(boundService: ActivityTrackingService) {
        val current = _state.value
        if (current.finishing || current.summary != null) {
            return
        }
        val snapshot = boundService.requestFinishSnapshot()
        if (snapshot.status == RunningSnapshotStatus.READY) {
            return
        }
        _state.update {
            it.copy(
                stopConfirmation = RunningStopConfirmation(
                    durationMs = snapshot.durationMs,
                    stepCount = snapshot.stepCount,
                    interrupted = snapshot.status == RunningSnapshotStatus.INTERRUPTED,
                ),
            )
        }
    }

    private fun enterError() {
        _state.update {
            it.copy(
                error = RunningScreenError(
                    title = app.getString(R.string.running_error_title),
                    body = app.getString(R.string.running_error_body),
                ),
            )
        }
    }

    private fun toast(@StringRes message: Int) {
        _events.tryEmit(RunningEvent.Toast(message))
    }

    private fun readSummary(): RunningSummary? {
        if (savedStateHandle.get<Boolean>(KEY_SUMMARY) != true) {
            return null
        }
        val duration = (savedStateHandle.get<Long>(KEY_SUMMARY_DURATION) ?: 0L).coerceAtLeast(0L)
        val hasSteps = savedStateHandle.get<Boolean>(KEY_SUMMARY_HAS_STEPS) == true
        val steps = if (hasSteps) savedStateHandle.get<Int>(KEY_SUMMARY_STEPS) ?: 0 else null
        return RunningSummary(duration, steps)
    }

    private fun writeSummary(summary: RunningSummary) {
        savedStateHandle[KEY_SUMMARY] = true
        savedStateHandle[KEY_SUMMARY_DURATION] = summary.durationMs
        savedStateHandle[KEY_SUMMARY_HAS_STEPS] = summary.stepCount != null
        if (summary.stepCount != null) {
            savedStateHandle[KEY_SUMMARY_STEPS] = summary.stepCount
        }
    }

    private fun clearSummary() {
        savedStateHandle[KEY_SUMMARY] = false
        savedStateHandle.remove<Long>(KEY_SUMMARY_DURATION)
        savedStateHandle.remove<Int>(KEY_SUMMARY_STEPS)
        savedStateHandle[KEY_SUMMARY_HAS_STEPS] = false
        _state.update { it.copy(summary = null) }
    }

    private companion object {
        const val TICK_INTERVAL_MS = 1_000L

        const val KEY_SUMMARY = "running_summary"
        const val KEY_SUMMARY_DURATION = "running_summary_duration"
        const val KEY_SUMMARY_STEPS = "running_summary_steps"
        const val KEY_SUMMARY_HAS_STEPS = "running_summary_has_steps"
    }
}
