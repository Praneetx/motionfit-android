package io.github.praneetx.motionfit.repositories

import io.github.praneetx.motionfit.data.NativeSettings
import io.github.praneetx.motionfit.data.NativeStore
import io.github.praneetx.motionfit.models.RunningSession
import io.github.praneetx.motionfit.utils.OperationResult

/**
 * Repository adapters over [NativeStore] with the same method signatures as
 * the native Room repositories, so the tracking service and receivers keep
 * their original behaviour without depending on Room or Hilt.
 */
class SettingsRepository(private val store: NativeStore) {
    fun getSettings(): NativeSettings = store.getSettings()
    fun isAutoStepsEnabled(): Boolean = store.isAutoStepsEnabled()
    fun isReminderEnabled(): Boolean = store.isReminderEnabled()
}

class StepsRepository(private val store: NativeStore) {
    fun applySensorReading(dateIso: String?, raw: Long): OperationResult =
        store.applySensorReading(dateIso, raw)

    fun applyContinuousSensorReading(
        dateIso: String?,
        raw: Long,
        previousDateIso: String?,
        previousCheckpoint: Long?,
    ): OperationResult = store.applyContinuousSensorReading(
        dateIso, raw, previousDateIso, previousCheckpoint,
    )

    fun calibrate(dateIso: String?, total: Int, rawNow: Long?): OperationResult =
        store.calibrate(dateIso, total, rawNow)
}

class RunningSessionRepository(private val store: NativeStore) {
    fun getSession(): RunningSession? = store.getSession()

    fun start(
        startedAt: String?,
        startedElapsedMs: Long,
        bootCount: Int,
        startRawSteps: Long?,
    ): OperationResult = store.start(startedAt, startedElapsedMs, bootCount, startRawSteps)

    fun pause(nowElapsedMs: Long): OperationResult = store.pause(nowElapsedMs)

    fun resume(nowElapsedMs: Long): OperationResult = store.resume(nowElapsedMs)

    fun update(nowElapsedMs: Long, stepCount: Int, lastRawSteps: Long?): OperationResult =
        store.update(nowElapsedMs, stepCount, lastRawSteps)

    fun markInterrupted(nowElapsedMs: Long): OperationResult = store.markInterrupted(nowElapsedMs)

    fun markInterruptedAfterReboot(): OperationResult = store.markInterruptedAfterReboot()

    fun initializeStepBaseline(startRawSteps: Long): OperationResult =
        store.initializeStepBaseline(startRawSteps)

    fun finish(nowElapsedMs: Long, stepCount: Int): OperationResult =
        store.finish(nowElapsedMs, stepCount)

    fun discard(): OperationResult = store.discard()
}
