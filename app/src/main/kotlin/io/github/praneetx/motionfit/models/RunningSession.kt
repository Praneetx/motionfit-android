package io.github.praneetx.motionfit.models

import io.github.praneetx.motionfit.logic.RunningStatus

/**
 * The single durable in-progress Running session.
 *
 * The table only ever holds row `id = 1`. Elapsed times are
 * `SystemClock.elapsedRealtime()` values; durations are milliseconds. The model
 * is a plain data holder so the service/controller can decide transitions with
 * the pure clock and the repository can persist them.
 */
class RunningSession {

    var id: Long = SINGLETON_ID

    var status: RunningStatus? = null

    var startedAt: String? = null

    var startedElapsedMs: Long = 0

    var accumulatedMs: Long = 0

    var durationMs: Long = 0

    var lastResumedElapsedMs: Long? = null

    var stepCount: Int = 0

    var startRawSteps: Long? = null

    var lastRawSteps: Long? = null

    var bootCount: Int = -1

    var isInterrupted: Boolean = false

    var createdAt: String? = null

    var updatedAt: String? = null

    companion object {
        /** The only legal primary key for the singleton session row. */
        const val SINGLETON_ID = 1L
    }
}
