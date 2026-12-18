package io.github.praneetx.motionfit.services

import android.Manifest
import android.app.Notification
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Binder
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.util.Log

import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

import java.util.concurrent.CopyOnWriteArrayList

import io.github.praneetx.motionfit.di.AppRepositoriesEntryPoint
import io.github.praneetx.motionfit.logic.CadenceTracker
import io.github.praneetx.motionfit.logic.RunningClockState
import io.github.praneetx.motionfit.logic.RunningCommand
import io.github.praneetx.motionfit.logic.RunningCommandError
import io.github.praneetx.motionfit.logic.RunningSessionClock
import io.github.praneetx.motionfit.logic.RunningSessionController
import io.github.praneetx.motionfit.logic.RunningSessionState
import io.github.praneetx.motionfit.logic.RunningSnapshot
import io.github.praneetx.motionfit.logic.RunningSnapshotStatus
import io.github.praneetx.motionfit.logic.RunningStatus
import io.github.praneetx.motionfit.logic.TrackingMode
import io.github.praneetx.motionfit.logic.TrackingModeResolver
import io.github.praneetx.motionfit.logic.TrackingStartResult
import io.github.praneetx.motionfit.models.RunningSession
import io.github.praneetx.motionfit.repositories.RunningSessionRepository
import io.github.praneetx.motionfit.repositories.SettingsRepository
import io.github.praneetx.motionfit.repositories.StepsRepository
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.OperationResult

/**
 * The single owner of automatic daily step tracking and Running timing.
 *
 * There is one `TYPE_STEP_COUNTER` registration. A raw reading can be applied
 * to the daily checkpoint and to the Running session, but the Running workout
 * only stores the delta from its own start; it is never added to the daily
 * total. The service is either a genuine foreground service with a visible
 * notification or an app-visible-only service that stops as soon as Motionfit
 * leaves the foreground. It never claims background tracking without the
 * notification.
 *
 * A Running session can continue timer-only when the sensor or activity
 * permission is unavailable. The timer and all transitions are persisted in
 * the singleton `running_sessions` row so rotation, process death and
 * app-visible falls back do not duplicate a workout.
 */
class ActivityTrackingService : Service() {

    /** Binder used by instrumentation tests and in-process callers. */
    inner class LocalBinder : Binder() {
        fun getService(): ActivityTrackingService = this@ActivityTrackingService
    }

    /** Callback for the visible Running screen; always delivered on the main thread. */
    fun interface RunningListener {
        fun onRunningUpdate(snapshot: RunningSnapshot)
    }

    private val binder = LocalBinder()
    private val handler = Handler(Looper.getMainLooper())
    private val scheduledPersist = Runnable { persistPendingState() }
    private val runningListeners = CopyOnWriteArrayList<RunningListener>()
    private val runningCadence = CadenceTracker()

    private lateinit var settingsRepository: SettingsRepository
    private lateinit var stepsRepository: StepsRepository
    private lateinit var runningSessionRepository: RunningSessionRepository
    private lateinit var stepCounterSource: StepCounterSource

    private var startResult = TrackingStartResult.NOT_ATTEMPTED
    private var testMode = false
    private var appVisible = false
    private var sensorRegistered = false
    private var sensorRegistrationFailed = false
    private var foregroundStarted = false
    private var suppressPersistence = false

    private var latestRaw: Long? = null
    private var pendingRaw: Long? = null
    private var pendingDateIso: String? = null
    private var lastAppliedDate: String? = null
    private var lastAppliedCheckpoint: Long? = null
    private var lastPersistElapsedMs = 0L
    private var lastNotificationRefreshElapsedMs = 0L

    private var runningSessionLoaded = false
    private var runningSession: RunningSession? = null
    private var runningStepCount = 0
    private var runningStartRaw: Long? = null
    private var runningLastRaw: Long? = null
    private var runningEpochLost = false
    private var runPersistPending = false
    private var testClockMs: Long? = null
    private var lastFinishedDurationMs = -1L
    private var lastFinishedStepCount: Int? = null

    override fun onCreate() {
        super.onCreate()
        val repositories = AppRepositoriesEntryPoint.from(this)
        settingsRepository = repositories.settingsRepository()
        stepsRepository = repositories.stepsRepository()
        runningSessionRepository = repositories.runningSessionRepository()
        activeInstance = this
        stepCounterSource = StepCounterSource(this)
        loadRunningSession()
    }

    override fun onBind(intent: Intent?): IBinder {
        if (intent != null) {
            testMode = intent.getBooleanExtra(EXTRA_TEST_MODE, false)
        }
        return binder
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        suppressPersistence = false
        val action = intent?.action

        if (ACTION_STOP == action) {
            // Settings may have disabled daily counting; keep an active run alive.
            appVisible = appIsVisible
            return syncTracking(true)
        }

        if (ACTION_APP_BACKGROUND == action) {
            handleAppBackground()
            return Service.START_NOT_STICKY
        }

        if (ACTION_APP_OPEN == action) {
            // Use the live application signal instead of forcing true: a delayed
            // fallback must not start a sensor after the last screen has stopped.
            appVisible = appIsVisible
            return syncTracking(false)
        }

        if (ACTION_PAUSE_RUN == action) {
            val result = pauseRun()
            if (!result.isSuccess()) {
                Log.w(TAG, "Notification pause was rejected: " + result.message)
            }
            return if (foregroundStarted) Service.START_STICKY else Service.START_NOT_STICKY
        }

        if (ACTION_RESUME_RUN == action) {
            val result = resumeRun()
            if (!result.isSuccess()) {
                Log.w(TAG, "Notification resume was rejected: " + result.message)
            }
            return if (foregroundStarted) Service.START_STICKY else Service.START_NOT_STICKY
        }

        if (ACTION_RUN_KEEP_ALIVE == action) {
            appVisible = appIsVisible
            return syncTracking(true)
        }

        if (intent != null) {
            // The intent records the request-time visibility, but a delayed
            // service start must never override the live application signal.
            appVisible = intent.getBooleanExtra(EXTRA_APP_VISIBLE, false) && appIsVisible
        }
        return syncTracking(true)
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        if (!foregroundStarted) {
            stopTracking()
        }
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        if (!suppressPersistence) {
            persistPendingState()
        }
        handler.removeCallbacksAndMessages(null)
        stopSensor()
        if (foregroundStarted) {
            stopForeground(Service.STOP_FOREGROUND_REMOVE)
            foregroundStarted = false
        }
        if (activeInstance === this) {
            activeInstance = null
        }
        sendStatusBroadcast(this)
        notifyRunningChanged()
        super.onDestroy()
    }

    // ------------------------------------------------------------------
    // Service mode: daily tracking and Running share one sensor/service
    // ------------------------------------------------------------------

    private fun syncTracking(allowForeground: Boolean): Int {
        if (suppressPersistence) {
            return Service.START_NOT_STICKY
        }
        if (testMode) {
            notifyRunningChanged()
            return Service.START_NOT_STICKY
        }

        ensureRunningSessionLoaded()
        val settings = settingsRepository.getSettings()
        val autoEnabled = settings.isAutoStepsEnabled
        val sensorPresent = stepCounterSource.isAvailable()
        val activityGranted = hasActivityPermission(this)
        val notificationsAllowed = NotificationHelper.areTrackingNotificationsEnabled(this)
        val dailyEligible = autoEnabled && sensorPresent && activityGranted
        val runActive = runningSession != null && !runningSession!!.isInterrupted
        // The approved timer-only fallback is explicitly app-visible when
        // activity access is denied. Do not promote it to a background service
        // just because it needs no sensor: the screen must not claim background
        // timing that the product treats as unavailable.
        val foregroundWanted = dailyEligible || (runActive && activityGranted)

        if (!dailyEligible && !runActive) {
            if (autoEnabled) {
                setStartResult(TrackingStartResult.NOT_ATTEMPTED)
            }
            stopTracking()
            return Service.START_NOT_STICKY
        }

        if (allowForeground && notificationsAllowed && foregroundWanted) {
            if (!foregroundStarted) {
                if (startForegroundSafely()) {
                    foregroundStarted = true
                    if (dailyEligible) {
                        setStartResult(TrackingStartResult.STARTED)
                    }
                } else {
                    foregroundStarted = false
                    if (dailyEligible) {
                        setStartResult(TrackingStartResult.REJECTED)
                    }
                    return fallBackToAppVisible()
                }
            } else {
                if (dailyEligible) {
                    setStartResult(TrackingStartResult.STARTED)
                }
                refreshNotification(true)
            }
        } else {
            if (foregroundStarted) {
                stopForeground(Service.STOP_FOREGROUND_REMOVE)
                foregroundStarted = false
            }
            if (dailyEligible) {
                val stored = readStoredStartResult(this)
                setStartResult(
                    if (allowForeground || stored == TrackingStartResult.REJECTED) {
                        stored
                    } else {
                        TrackingStartResult.NOT_ATTEMPTED
                    }
                )
                if (startResult == TrackingStartResult.STARTED) {
                    setStartResult(TrackingStartResult.NOT_ATTEMPTED)
                }
            }
        }

        val mayRunNow = foregroundStarted || appVisible
        if (!mayRunNow) {
            stopTracking()
            return Service.START_NOT_STICKY
        }

        val needSensor = dailyEligible || (runActive && sensorPresent && activityGranted)
        if (needSensor) {
            if (!startSensor() && !runActive) {
                setStartResult(TrackingStartResult.REJECTED)
                stopTracking()
                return Service.START_NOT_STICKY
            }
        } else {
            stopSensor()
        }

        if (foregroundStarted && dailyEligible) {
            setStartResult(TrackingStartResult.STARTED)
        }
        if (foregroundStarted) {
            refreshNotification(true)
        }
        sendStatusBroadcast(this)
        notifyRunningChanged()
        return if (foregroundStarted) Service.START_STICKY else Service.START_NOT_STICKY
    }

    private fun fallBackToAppVisible(): Int {
        Log.w(TAG, "Foreground tracking start was rejected; using app-visible mode")
        handler.removeCallbacksAndMessages(null)
        persistPendingState()
        handler.removeCallbacksAndMessages(null)
        foregroundStarted = false
        try {
            stopForeground(Service.STOP_FOREGROUND_REMOVE)
        } catch (ignored: RuntimeException) {
            // The foreground start never succeeded.
        }
        setStartResult(TrackingStartResult.REJECTED)
        sendStatusBroadcast(this)
        notifyRunningChanged()

        val restartWhenVisible = appVisible
        stopSensor()
        stopSelf()
        if (restartWhenVisible) {
            val app = applicationContext
            Handler(Looper.getMainLooper()).postDelayed({
                if (!appIsVisible) {
                    return@postDelayed
                }
                val fallback = Intent(app, ActivityTrackingService::class.java)
                fallback.action = ACTION_APP_OPEN
                fallback.putExtra(EXTRA_APP_VISIBLE, true)
                try {
                    app.startService(fallback)
                } catch (e: RuntimeException) {
                    Log.w(TAG, "App-visible fallback could not start")
                }
            }, 400L)
        }
        return Service.START_NOT_STICKY
    }

    private fun handleAppBackground() {
        appVisible = false
        if (foregroundStarted) {
            sendStatusBroadcast(this)
            notifyRunningChanged()
            return
        }
        // Persist the row, then stop. A Running session is never discarded here;
        // it is recovered when the Run screen returns.
        stopTracking()
    }

    private fun stopTracking() {
        handler.removeCallbacksAndMessages(null)
        if (!suppressPersistence) {
            persistPendingState()
        }
        handler.removeCallbacksAndMessages(null)
        stopSensor()
        if (foregroundStarted) {
            stopForeground(Service.STOP_FOREGROUND_REMOVE)
            foregroundStarted = false
        }
        stopSelf()
        sendStatusBroadcast(this)
        notifyRunningChanged()
    }

    /**
     * Stops immediately without flushing a pending sensor reading. Used right
     * before destructive data reset so a late service callback cannot recreate a
     * daily row or running session after the reset transaction commits.
     */
    private fun discardPendingAndStop() {
        suppressPersistence = true
        handler.removeCallbacksAndMessages(null)
        pendingRaw = null
        pendingDateIso = null
        runPersistPending = false
        runningSession = null
        runningSessionLoaded = true
        runningStartRaw = null
        runningLastRaw = null
        runningStepCount = 0
        runningEpochLost = false
        runningCadence.reset()
        stopSensor()
        if (foregroundStarted) {
            stopForeground(Service.STOP_FOREGROUND_REMOVE)
            foregroundStarted = false
        }
        stopSelf()
        sendStatusBroadcast(this)
        notifyRunningChanged()
    }

    private fun startForegroundSafely(): Boolean {
        val notification = buildCurrentNotification()
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    NotificationHelper.TRACKING_NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH,
                )
            } else {
                startForeground(NotificationHelper.TRACKING_NOTIFICATION_ID, notification)
            }
            foregroundStarted = true
            lastNotificationRefreshElapsedMs = nowElapsed()
            true
        } catch (e: RuntimeException) {
            Log.w(TAG, "Foreground tracking start was rejected")
            foregroundStarted = false
            try {
                stopForeground(Service.STOP_FOREGROUND_REMOVE)
            } catch (ignored: RuntimeException) {
                // The foreground start never succeeded.
            }
            false
        }
    }

    private fun buildCurrentNotification(): Notification {
        if (isRunningNotificationActive()) {
            val snapshot = getRunningSnapshot()
            return NotificationHelper.buildRunningNotification(
                this,
                snapshot.durationMs,
                snapshot.stepCount,
                snapshot.status != RunningSnapshotStatus.RUNNING,
            )
        }
        return NotificationHelper.buildTrackingNotification(this)
    }

    private fun isRunningNotificationActive(): Boolean {
        return runningSession != null && !runningSession!!.isInterrupted
    }

    private fun startSensor(): Boolean {
        if (sensorRegistered) {
            return true
        }
        sensorRegistered = stepCounterSource.start(object : StepCounterSource.Listener {
            override fun onRawReading(raw: Long) {
                handleRawReading(raw)
            }

            override fun onUnavailable() {
                handleSensorUnavailable()
            }
        })
        sensorRegistrationFailed = !sensorRegistered
        if (!sensorRegistered) {
            Log.w(TAG, "Step-counter sensor could not be registered")
        }
        return sensorRegistered
    }

    private fun stopSensor() {
        if (::stepCounterSource.isInitialized) {
            stepCounterSource.stop()
        }
        sensorRegistered = false
    }

    private fun handleSensorUnavailable() {
        Log.w(TAG, "Step-counter sensor became unavailable")
        sensorRegistered = false
        sensorRegistrationFailed = true
        if (runningSession != null && !runningSession!!.isInterrupted) {
            // A Running timer is still useful without steps; keep it alive in
            // the legal foreground/app-visible mode and show timer-only state.
            notifyRunningChanged()
            sendStatusBroadcast(this)
            return
        }
        stopTracking()
    }

    // ------------------------------------------------------------------
    // Raw readings: one sensor, daily checkpoint and Running delta
    // ------------------------------------------------------------------

    private fun handleRawReading(raw: Long) {
        if (!sensorRegistered) {
            return
        }
        if (!ensureForegroundStillVisible()) {
            return
        }
        latestRaw = raw
        val now = nowElapsed()

        val settings = settingsRepository.getSettings()
        if (settings.isAutoStepsEnabled && hasActivityPermission(this)) {
            pendingRaw = raw
            pendingDateIso = DateUtils.todayIso()
        }

        handleRunningRaw(raw, now)
        schedulePersistence(now)
    }

    private fun handleRunningRaw(raw: Long, now: Long) {
        ensureRunningSessionLoaded()
        val session = runningSession
        if (session == null || session.isInterrupted) {
            return
        }

        if (runningStartRaw == null) {
            val baseline = runningSessionRepository.initializeStepBaseline(raw)
            if (!baseline.isSuccess()) {
                Log.w(TAG, "Running step baseline could not be saved")
                return
            }
            runningStartRaw = raw
            runningLastRaw = raw
            runningStepCount = 0
            runningEpochLost = false
            runningCadence.reset()
            if (session.status == RunningStatus.ACTIVE) {
                runningCadence.onReading(raw, now)
            }
            notifyRunningChanged()
            return
        }

        if (runningEpochLost) {
            // Frozen by design: a decrease cannot become negative and the gap is
            // conservatively skipped. The timer continues normally.
            return
        }
        if (raw < runningStartRaw!!) {
            runningEpochLost = true
            runningCadence.reset()
            Log.w(TAG, "Step-counter epoch changed during the run; freezing steps")
            notifyRunningChanged()
            return
        }

        val delta = raw - runningStartRaw!!
        var newSteps = Math.min(Int.MAX_VALUE.toLong(), Math.max(0L, delta)).toInt()
        if (newSteps < runningStepCount) {
            newSteps = runningStepCount
        }
        runningStepCount = newSteps
        runningLastRaw = raw
        runPersistPending = true

        if (session.status == RunningStatus.ACTIVE) {
            runningCadence.onReading(raw, now)
        }
        notifyRunningChanged()
        maybeRefreshNotification(now)
    }

    private fun schedulePersistence(now: Long) {
        if (pendingRaw == null && !runPersistPending) {
            return
        }
        if (lastPersistElapsedMs == 0L || now - lastPersistElapsedMs >= PERSIST_INTERVAL_MS) {
            persistPendingState()
        } else {
            handler.removeCallbacks(scheduledPersist)
            handler.postDelayed(scheduledPersist, PERSIST_INTERVAL_MS - (now - lastPersistElapsedMs))
        }
    }

    private fun scheduleRunClockPersistence() {
        if (testMode || suppressPersistence) {
            return
        }
        handler.removeCallbacks(scheduledPersist)
        handler.postDelayed(scheduledPersist, PERSIST_INTERVAL_MS)
    }

    private fun isRunClockActive(): Boolean {
        val session = runningSession ?: return false
        return !session.isInterrupted && session.status == RunningStatus.ACTIVE
    }

    @Synchronized
    private fun persistPendingState() {
        handler.removeCallbacks(scheduledPersist)
        if (suppressPersistence) {
            return
        }
        val now = nowElapsed()
        val runActive = isRunClockActive()
        if (pendingRaw == null && !runPersistPending && !runActive) {
            return
        }
        var retry = false
        var dailyChanged = false

        val raw = pendingRaw
        if (raw != null) {
            val dateIso = pendingDateIso ?: DateUtils.todayIso()
            val result = applyRepositoryReading(dateIso, raw)
            if (result.isSuccess()) {
                lastAppliedDate = dateIso
                lastAppliedCheckpoint = raw
                pendingRaw = null
                pendingDateIso = null
                dailyChanged = true
            } else {
                Log.w(TAG, "Step reading persistence failed; will retry")
                retry = true
            }
        }

        if (runPersistPending && runningSession != null) {
            val result = runningSessionRepository.update(
                now,
                if (runningStartRaw == null) 0 else runningStepCount,
                runningLastRaw,
            )
            if (result.isSuccess()) {
                runPersistPending = false
            } else {
                Log.w(TAG, "Running snapshot persistence failed; will retry")
                retry = true
            }
        } else if (runActive) {
            // The clock must advance on disk even when no step reading arrives
            // (timer-only runs or a user standing still), otherwise a process
            // death would freeze the recovered duration at the last step event.
            val result = runningSessionRepository.update(
                now,
                if (runningStartRaw == null) 0 else runningStepCount,
                runningLastRaw,
            )
            if (!result.isSuccess()) {
                Log.w(TAG, "Running clock persistence failed; will retry")
                retry = true
            }
        }

        lastPersistElapsedMs = now
        if (dailyChanged) {
            sendStepsChanged(this)
        }
        maybeRefreshNotification(now)
        if (retry) {
            handler.postDelayed(scheduledPersist, RETRY_INTERVAL_MS)
        } else if (runActive) {
            scheduleRunClockPersistence()
        }
    }

    /**
     * Persists the latest Running step/duration snapshot before a pause or an
     * app-visible stop. Returns false only when the database write failed; the
     * caller must then keep the live state and offer a retry instead of losing
     * the transition.
     */
    @Synchronized
    private fun persistRunProgress(now: Long): Boolean {
        if (runningSession == null || !runPersistPending) {
            return true
        }
        val result = runningSessionRepository.update(
            now,
            if (runningStartRaw == null) 0 else runningStepCount,
            runningLastRaw,
        )
        if (result.isSuccess()) {
            runPersistPending = false
            return true
        }
        Log.w(TAG, "Running snapshot persistence failed")
        return false
    }

    private fun applyRepositoryReading(dateIso: String, raw: Long): OperationResult {
        val appliedDate = lastAppliedDate
        val appliedCheckpoint = lastAppliedCheckpoint
        if (appliedDate != null && appliedCheckpoint != null && dateIso > appliedDate) {
            return stepsRepository.applyContinuousSensorReading(
                dateIso, raw, appliedDate, appliedCheckpoint)
        }
        return stepsRepository.applySensorReading(dateIso, raw)
    }

    /**
     * Applies an explicit user total. When this service has a live raw value the
     * correction becomes the new checkpoint, so the next sensor reading is not
     * undone and is not double-counted.
     */
    fun calibrate(dateIso: String?, total: Int): OperationResult {
        var rawNow: Long? = null
        val isToday = DateUtils.todayIso() == dateIso
        if (isToday && sensorRegistered && latestRaw != null) {
            rawNow = latestRaw
            handler.removeCallbacks(scheduledPersist)
            pendingRaw = null
            pendingDateIso = null
        }

        val result = stepsRepository.calibrate(dateIso, total, rawNow)
        if (result.isSuccess()) {
            if (isToday) {
                lastAppliedDate = dateIso
                lastAppliedCheckpoint = rawNow
            }
            sendStepsChanged(this)
        }
        return result
    }

    /**
     * Test-only persistence route used by the raw binder test. Sensor injection
     * itself remains a manual device test.
     */
    fun applyReadingForTest(dateIso: String, raw: Long): OperationResult {
        if (!testMode) {
            return OperationResult.error("Test persistence is only available in test mode.")
        }
        val result = stepsRepository.applySensorReading(dateIso, raw)
        if (result.isSuccess()) {
            lastAppliedDate = dateIso
            lastAppliedCheckpoint = raw
            sendStepsChanged(this)
        }
        return result
    }

    // ------------------------------------------------------------------
    // Running commands
    // ------------------------------------------------------------------

    /** Starts the single durable session. Timer-only is always legal. */
    @Synchronized
    fun startRun(): OperationResult {
        suppressPersistence = false
        ensureRunningSessionLoaded()
        val validation = RunningSessionController.validate(
            RunningCommand.START, currentRunningState())
        if (!validation.isAllowed) {
            return OperationResult.error(runningErrorMessage(validation.error))
        }

        val now = nowElapsed()
        val startRaw = if (sensorRegistered) latestRaw else null
        val started = runningSessionRepository.start(
            DateUtils.nowTimestamp(), now, currentBootCount(this), startRaw)
        if (!started.isSuccess()) {
            return started
        }

        loadRunningSession()
        runningCadence.reset()
        lastFinishedDurationMs = -1L
        lastFinishedStepCount = null
        appVisible = appVisible || appIsVisible

        if (!testMode) {
            if (hasActivityPermission(this) && stepCounterSource.isAvailable()) {
                startSensor()
            }
            startRunKeepAlive()
        }
        sendStatusBroadcast(this)
        notifyRunningChanged()
        return OperationResult.ok()
    }

    /** Pauses the monotonic timer, persists steps, and resets cadence. */
    @Synchronized
    fun pauseRun(): OperationResult {
        ensureRunningSessionLoaded()
        val validation = RunningSessionController.validate(
            RunningCommand.PAUSE, currentRunningState())
        if (!validation.isAllowed) {
            return OperationResult.error(runningErrorMessage(validation.error))
        }

        val now = nowElapsed()
        if (!persistRunProgress(now)) {
            return OperationResult.error("Could not save the latest run steps. Please try again.")
        }
        val result = runningSessionRepository.pause(now)
        if (!result.isSuccess()) {
            return result
        }

        loadRunningSession()
        runningCadence.reset()
        if (!testMode) {
            refreshNotification(true)
        }
        notifyRunningChanged()
        return OperationResult.ok()
    }

    /** Resumes after a pause or an interrupted-recovery screen. */
    @Synchronized
    fun resumeRun(): OperationResult {
        suppressPersistence = false
        ensureRunningSessionLoaded()
        val validation = RunningSessionController.validate(
            RunningCommand.RESUME, currentRunningState())
        if (!validation.isAllowed) {
            return OperationResult.error(runningErrorMessage(validation.error))
        }

        val result = runningSessionRepository.resume(nowElapsed())
        if (!result.isSuccess()) {
            return result
        }
        loadRunningSession()
        runningCadence.reset()
        runPersistPending = false
        if (!testMode) {
            startRunKeepAlive()
            syncTracking(true)
            refreshNotification(true)
        }
        notifyRunningChanged()
        return OperationResult.ok()
    }

    /**
     * Returns the confirmation snapshot without changing state. The screen uses
     * this exact duration and step count before the user confirms Stop.
     */
    @Synchronized
    fun requestFinishSnapshot(): RunningSnapshot = getRunningSnapshot()

    /** Saves exactly one workout and clears the live session. */
    @Synchronized
    fun finishRun(): OperationResult {
        ensureRunningSessionLoaded()
        val validation = RunningSessionController.validate(
            RunningCommand.FINISH, currentRunningState())
        if (!validation.isAllowed) {
            return OperationResult.error(runningErrorMessage(validation.error))
        }

        val now = nowElapsed()
        val savedClock = RunningSessionClock.finish(toClockState(runningSession!!), now)
        val savedSteps = if (runningStartRaw == null) 0 else runningStepCount
        val savedStepSnapshot = if (runningStartRaw == null) null else runningStepCount
        val result = runningSessionRepository.finish(now, savedSteps)
        if (!result.isSuccess()) {
            return result
        }

        // The repository commits the same clock snapshot. Keep the exact values
        // for the summary so a dialog left open for a while cannot display a
        // duration that differs from the saved workout.
        lastFinishedDurationMs = savedClock.durationMs
        lastFinishedStepCount = savedStepSnapshot
        clearRunningState()
        if (!testMode) {
            syncTracking(true)
            refreshNotification(true)
        }
        sendStatusBroadcast(this)
        notifyRunningChanged()
        return OperationResult.ok()
    }

    /** Exact duration saved by the most recent successful finish, or -1. */
    fun getLastFinishedDurationMs(): Long = lastFinishedDurationMs

    /** Exact steps saved by the most recent finish; null means stored NULL. */
    fun getLastFinishedStepCount(): Int? = lastFinishedStepCount

    /** Deletes the session without creating a workout. */
    @Synchronized
    fun discardRun(): OperationResult {
        ensureRunningSessionLoaded()
        val validation = RunningSessionController.validate(
            RunningCommand.DISCARD, currentRunningState())
        if (!validation.isAllowed) {
            return OperationResult.error(runningErrorMessage(validation.error))
        }

        val result = runningSessionRepository.discard()
        if (!result.isSuccess()) {
            return result
        }

        clearRunningState()
        if (!testMode) {
            syncTracking(true)
            refreshNotification(true)
        }
        sendStatusBroadcast(this)
        notifyRunningChanged()
        return OperationResult.ok()
    }

    private fun startRunKeepAlive() {
        val keepAlive = Intent(this, ActivityTrackingService::class.java)
        keepAlive.action = ACTION_RUN_KEEP_ALIVE
        try {
            startService(keepAlive)
        } catch (e: RuntimeException) {
            Log.w(TAG, "Running keep-alive start was rejected")
        }
    }

    private fun clearRunningState() {
        runningSession = null
        runningSessionLoaded = true
        runningStartRaw = null
        runningLastRaw = null
        runningStepCount = 0
        runningEpochLost = false
        runPersistPending = false
        runningCadence.reset()
    }

    private fun currentRunningState(): RunningSessionState {
        val session = runningSession
        return RunningSessionController.stateOf(
            session != null,
            session?.status,
            session != null && session.isInterrupted,
        )
    }

    // ------------------------------------------------------------------
    // Running snapshots and listeners
    // ------------------------------------------------------------------

    /** Current immutable snapshot for the Running screen. */
    @Synchronized
    fun getRunningSnapshot(): RunningSnapshot {
        ensureRunningSessionLoaded()
        val now = nowElapsed()
        val session = runningSession
        val clock = if (session == null) null else toClockState(session)
        val interrupted = session != null && session.isInterrupted
        var cadence: Int? = null
        if (session != null && !interrupted && session.status == RunningStatus.ACTIVE) {
            cadence = runningCadence.cadenceAt(now)
        }

        val baseSensor = hasActivityPermission(this) &&
            stepCounterSource.isAvailable() &&
            !sensorRegistrationFailed
        val steps = if (runningStartRaw == null) null else runningStepCount
        return RunningSessionController.snapshot(
            clock,
            now,
            interrupted,
            steps,
            cadence,
            baseSensor,
            foregroundStarted,
            NotificationHelper.areTrackingNotificationsEnabled(this),
            session?.startedAt,
        )
    }

    fun addRunningListener(listener: RunningListener?) {
        if (listener == null) {
            return
        }
        runningListeners.add(listener)
        runOnMain { listener.onRunningUpdate(getRunningSnapshot()) }
    }

    fun removeRunningListener(listener: RunningListener?) {
        if (listener != null) {
            runningListeners.remove(listener)
        }
    }

    private fun notifyRunningChanged() {
        sendRunningStatusBroadcast(this)
        val snapshot = getRunningSnapshot()
        runOnMain {
            for (listener in runningListeners) {
                listener.onRunningUpdate(snapshot)
            }
        }
    }

    private fun runOnMain(action: Runnable) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            action.run()
        } else {
            handler.post(action)
        }
    }

    private fun loadRunningSession() {
        var session = runningSessionRepository.getSession()
        if (session != null &&
            !session.isInterrupted &&
            session.bootCount >= 0 &&
            session.bootCount != currentBootCount(this)
        ) {
            runningSessionRepository.markInterruptedAfterReboot()
            session = runningSessionRepository.getSession()
        }
        runningSessionLoaded = true
        runningSession = session
        if (session == null) {
            runningStartRaw = null
            runningLastRaw = null
            runningStepCount = 0
        } else {
            runningStartRaw = session.startRawSteps
            runningLastRaw = session.lastRawSteps
            runningStepCount = session.stepCount
        }
        runningEpochLost = false
        runPersistPending = false
        runningCadence.reset()
        if (isRunClockActive()) {
            scheduleRunClockPersistence()
        }
    }

    private fun ensureRunningSessionLoaded() {
        if (!runningSessionLoaded) {
            loadRunningSession()
        }
    }

    private fun nowElapsed(): Long = if (testMode && testClockMs != null) testClockMs!! else SystemClock.elapsedRealtime()

    /** Test-only deterministic clock used by the raw-bind Running test. */
    fun setTestClockForTest(elapsedMs: Long): OperationResult {
        if (!testMode) {
            return OperationResult.error("The test clock is only available in test mode.")
        }
        if (elapsedMs < 0L) {
            return OperationResult.error("The test clock cannot be negative.")
        }
        testClockMs = elapsedMs
        return OperationResult.ok()
    }

    /**
     * Test-only raw sensor route. It exercises the same Running delta logic as a
     * real STEP_COUNTER delivery without pretending to be a hardware sensor.
     */
    fun applyRunningRawForTest(raw: Long): OperationResult {
        if (!testMode) {
            return OperationResult.error("Test readings are only available in test mode.")
        }
        if (raw < 0L) {
            return OperationResult.error("Step count cannot be negative.")
        }
        latestRaw = raw
        handleRunningRaw(raw, nowElapsed())
        return OperationResult.ok()
    }

    // ------------------------------------------------------------------
    // Notification refresh
    // ------------------------------------------------------------------

    private fun maybeRefreshNotification(now: Long) {
        if (!foregroundStarted) {
            return
        }
        val interval = if (isRunningNotificationActive()) {
            RUN_NOTIFICATION_REFRESH_INTERVAL_MS
        } else {
            DAILY_NOTIFICATION_REFRESH_INTERVAL_MS
        }
        if (now - lastNotificationRefreshElapsedMs < interval) {
            return
        }
        refreshNotification(false)
    }

    private fun refreshNotification(force: Boolean) {
        if (!foregroundStarted) {
            return
        }
        val now = nowElapsed()
        val interval = if (isRunningNotificationActive()) {
            RUN_NOTIFICATION_REFRESH_INTERVAL_MS
        } else {
            DAILY_NOTIFICATION_REFRESH_INTERVAL_MS
        }
        if (!force && now - lastNotificationRefreshElapsedMs < interval) {
            return
        }
        if (!ensureForegroundStillVisible()) {
            return
        }
        try {
            NotificationManagerCompat.from(this).notify(
                NotificationHelper.TRACKING_NOTIFICATION_ID,
                buildCurrentNotification(),
            )
            lastNotificationRefreshElapsedMs = now
        } catch (e: SecurityException) {
            Log.w(TAG, "Tracking notification could not be refreshed")
        } catch (e: RuntimeException) {
            Log.w(TAG, "Tracking notification could not be refreshed")
        }
    }

    /**
     * Keeps the invariant that an always-on service only exists while its
     * notification can actually be shown. Called on every sensor delivery so a
     * revoked permission cannot leave a hidden tracker running indefinitely.
     */
    private fun ensureForegroundStillVisible(): Boolean {
        if (!foregroundStarted || NotificationHelper.areTrackingNotificationsEnabled(this)) {
            return true
        }
        Log.w(TAG, "Tracking notification was blocked; dropping foreground mode")
        stopForeground(Service.STOP_FOREGROUND_REMOVE)
        foregroundStarted = false
        setStartResult(TrackingStartResult.NOT_ATTEMPTED)
        sendStatusBroadcast(this)
        notifyRunningChanged()
        if (!appVisible) {
            stopTracking()
            return false
        }
        return true
    }

    // ------------------------------------------------------------------
    // Status
    // ------------------------------------------------------------------

    /** Current in-process status, including whether the foreground start worked. */
    fun getStatus(): TrackingMode {
        var effective = startResult
        if (!foregroundStarted && effective == TrackingStartResult.STARTED) {
            effective = TrackingStartResult.NOT_ATTEMPTED
        }
        return TrackingModeResolver.resolve(
            settingsRepository.getSettings().isAutoStepsEnabled,
            stepCounterSource.isAvailable(),
            hasActivityPermission(this),
            NotificationHelper.areTrackingNotificationsEnabled(this),
            effective,
        )
    }

    private fun setStartResult(result: TrackingStartResult) {
        startResult = result
        storeStartResult(this, result)
    }

    companion object {

        private const val TAG = "ActivityTrackingService"

        const val ACTION_START = "io.github.praneetx.motionfit.action.START_TRACKING"
        const val ACTION_APP_OPEN = "io.github.praneetx.motionfit.action.APP_OPEN_TRACKING"
        const val ACTION_APP_BACKGROUND =
            "io.github.praneetx.motionfit.action.APP_BACKGROUND_TRACKING"
        const val ACTION_STOP = "io.github.praneetx.motionfit.action.STOP_TRACKING"
        const val ACTION_PAUSE_RUN = "io.github.praneetx.motionfit.action.PAUSE_RUN"
        const val ACTION_RESUME_RUN = "io.github.praneetx.motionfit.action.RESUME_RUN"
        const val ACTION_RUN_KEEP_ALIVE = "io.github.praneetx.motionfit.action.RUN_KEEP_ALIVE"
        const val ACTION_DAILY_STEPS_CHANGED =
            "io.github.praneetx.motionfit.action.DAILY_STEPS_CHANGED"
        const val ACTION_TRACKING_STATUS_CHANGED =
            "io.github.praneetx.motionfit.action.TRACKING_STATUS_CHANGED"
        const val ACTION_RUNNING_STATUS_CHANGED =
            "io.github.praneetx.motionfit.action.RUNNING_STATUS_CHANGED"

        const val EXTRA_TEST_MODE = "io.github.praneetx.motionfit.extra.TEST_MODE"
        const val EXTRA_APP_VISIBLE = "io.github.praneetx.motionfit.extra.APP_VISIBLE"

        /** Persist at most once per interval; the next reading carries any gap. */
        private const val PERSIST_INTERVAL_MS = 5_000L
        private const val RETRY_INTERVAL_MS = 30_000L
        private const val DAILY_NOTIFICATION_REFRESH_INTERVAL_MS = 60_000L
        private const val RUN_NOTIFICATION_REFRESH_INTERVAL_MS = 10_000L

        private const val STATUS_PREFS = "tracking_status"
        private const val KEY_START_RESULT = "start_result"

        @Volatile
        private var activeInstance: ActivityTrackingService? = null

        @Volatile
        private var appIsVisible = false

        @JvmStatic
        fun getEffectiveStatus(context: Context): TrackingMode {
            val settings = AppRepositoriesEntryPoint.from(context)
                .settingsRepository().getSettings()
            var startResult = readStoredStartResult(context)
            val instance = activeInstance
            if (instance != null) {
                startResult = instance.startResult
                if (!instance.foregroundStarted &&
                    startResult == TrackingStartResult.STARTED
                ) {
                    startResult = TrackingStartResult.NOT_ATTEMPTED
                }
            } else if (startResult == TrackingStartResult.STARTED) {
                startResult = TrackingStartResult.NOT_ATTEMPTED
            }

            return TrackingModeResolver.resolve(
                settings.isAutoStepsEnabled,
                hasStepCounter(context),
                hasActivityPermission(context),
                NotificationHelper.areTrackingNotificationsEnabled(context),
                startResult,
            )
        }

        @JvmStatic
        fun getLastStartResult(context: Context): TrackingStartResult {
            val instance = activeInstance
            if (instance != null) {
                return instance.startResult
            }
            val stored = readStoredStartResult(context)
            return if (stored == TrackingStartResult.STARTED) {
                TrackingStartResult.NOT_ATTEMPTED
            } else {
                stored
            }
        }

        /**
         * Snapshot for the platform channel when no live service instance is
         * bound. A persisted session from an earlier boot is frozen exactly like
         * the service's own load path so the UI always sees truthful state.
         */
        @JvmStatic
        fun currentRunningSnapshot(context: Context): RunningSnapshot {
            val instance = activeInstance
            if (instance != null) {
                return instance.getRunningSnapshot()
            }
            val app = context.applicationContext
            val repositories = AppRepositoriesEntryPoint.from(app)
            var session = repositories.runningSessionRepository().getSession()
            if (session != null &&
                !session.isInterrupted &&
                session.bootCount >= 0 &&
                session.bootCount != currentBootCount(app)
            ) {
                repositories.runningSessionRepository().markInterruptedAfterReboot()
                session = repositories.runningSessionRepository().getSession()
            }
            val clock = if (session == null) null else toClockState(session)
            val steps = if (session?.startRawSteps == null) null else session.stepCount
            return RunningSessionController.snapshot(
                clock,
                SystemClock.elapsedRealtime(),
                session?.isInterrupted ?: false,
                steps,
                null,
                hasActivityPermission(app) && hasStepCounter(app),
                false,
                NotificationHelper.areTrackingNotificationsEnabled(app),
                session?.startedAt,
            )
        }

        /** Called when any Motionfit activity becomes visible. */
        @JvmStatic
        fun onAppForeground(context: Context) {
            appIsVisible = true
            requestStart(context, true, true)
        }

        /** Called when the last Motionfit activity is no longer visible. */
        @JvmStatic
        fun onAppBackground(context: Context) {
            appIsVisible = false
            val instance = activeInstance
            if (instance == null) {
                sendStatusBroadcast(context)
                return
            }
            instance.handleAppBackground()
        }

        /** Re-evaluates permissions and starts/upgrades the service when possible. */
        @JvmStatic
        fun refresh(context: Context) {
            requestStart(context, true, true)
        }

        /**
         * Starts daily tracking, or a live Running session, and reports why it
         * cannot start. A rejected foreground promotion can fall back to a plain
         * app-visible service when the app is on screen; a boot attempt never does.
         */
        @JvmStatic
        fun requestStart(
            context: Context,
            appVisible: Boolean,
            allowAppVisibleFallback: Boolean,
        ) {
            val app = context.applicationContext
            if (appVisible) {
                appIsVisible = true
            }

            val repositories = AppRepositoriesEntryPoint.from(app)
            val settings = repositories.settingsRepository().getSettings()
            val running = repositories.runningSessionRepository().getSession()
            val liveRun = running != null && !running.isInterrupted
            if (!settings.isAutoStepsEnabled && !liveRun) {
                stop(app)
                sendStatusBroadcast(app)
                return
            }
            if ((!hasStepCounter(app) || !hasActivityPermission(app)) && !liveRun) {
                stop(app)
                sendStatusBroadcast(app)
                return
            }

            val notificationsAllowed = NotificationHelper.areTrackingNotificationsEnabled(app)
            val intent = Intent(app, ActivityTrackingService::class.java)
            intent.action = ACTION_START
            intent.putExtra(EXTRA_APP_VISIBLE, appVisible)

            try {
                if (notificationsAllowed) {
                    ContextCompat.startForegroundService(app, intent)
                } else {
                    app.startService(intent)
                }
            } catch (e: RuntimeException) {
                Log.w(TAG, "Tracking service could not start")
                if (notificationsAllowed) {
                    storeStartResult(app, TrackingStartResult.REJECTED)
                    sendStatusBroadcast(app)
                    if (allowAppVisibleFallback && appVisible) {
                        startAppVisibleFallback(app)
                    }
                }
            }
        }

        /** Best-effort start from the boot receiver; never crashes on OS rejection. */
        @JvmStatic
        fun startFromBoot(context: Context) {
            val app = context.applicationContext
            appIsVisible = false
            val settings = AppRepositoriesEntryPoint.from(app)
                .settingsRepository().getSettings()
            if (!settings.isAutoStepsEnabled ||
                !hasStepCounter(app) ||
                !hasActivityPermission(app) ||
                !NotificationHelper.areTrackingNotificationsEnabled(app)
            ) {
                return
            }

            val intent = Intent(app, ActivityTrackingService::class.java)
            intent.action = ACTION_START
            intent.putExtra(EXTRA_APP_VISIBLE, false)
            try {
                ContextCompat.startForegroundService(app, intent)
            } catch (e: RuntimeException) {
                Log.w(TAG, "Automatic tracking could not start after boot")
                storeStartResult(app, TrackingStartResult.REJECTED)
                sendStatusBroadcast(app)
            }
        }

        private fun startAppVisibleFallback(app: Context) {
            val fallback = Intent(app, ActivityTrackingService::class.java)
            fallback.action = ACTION_APP_OPEN
            fallback.putExtra(EXTRA_APP_VISIBLE, true)
            try {
                app.startService(fallback)
            } catch (e: RuntimeException) {
                Log.w(TAG, "App-visible tracking fallback could not start")
            }
        }

        /**
         * Routes a manual total through the live service when one exists, so its
         * in-memory checkpoint is updated with the same raw value. Without a live
         * service, automatic tracking is not writing, so a checkpoint-less total is
         * the safe calibration.
         */
        @JvmStatic
        fun calibrate(context: Context, dateIso: String?, total: Int): OperationResult {
            val instance = activeInstance
            if (instance != null) {
                return instance.calibrate(dateIso, total)
            }
            return AppRepositoriesEntryPoint.from(context)
                .stepsRepository().calibrate(dateIso, total, null)
        }

        @JvmStatic
        fun stop(context: Context) {
            val app = context.applicationContext
            app.stopService(Intent(app, ActivityTrackingService::class.java))
        }

        /** Stops the tracker without writing a final pending reading before a reset. */
        @JvmStatic
        fun stopForDataReset(context: Context) {
            val instance = activeInstance
            if (instance != null) {
                instance.discardPendingAndStop()
                return
            }
            stop(context)
        }

        @JvmStatic
        fun hasActivityPermission(context: Context): Boolean {
            return Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
                ContextCompat.checkSelfPermission(
                    context, Manifest.permission.ACTIVITY_RECOGNITION,
                ) == PackageManager.PERMISSION_GRANTED
        }

        @JvmStatic
        fun hasStepCounter(context: Context): Boolean = StepCounterSource(context).isAvailable()

        private fun currentBootCount(context: Context): Int {
            return try {
                Settings.Global.getInt(
                    context.contentResolver, Settings.Global.BOOT_COUNT, -1)
            } catch (e: RuntimeException) {
                -1
            }
        }

        private fun sendStepsChanged(context: Context) {
            val changed = Intent(ACTION_DAILY_STEPS_CHANGED)
            changed.setPackage(context.packageName)
            context.sendBroadcast(changed)
        }

        private fun sendStatusBroadcast(context: Context) {
            val changed = Intent(ACTION_TRACKING_STATUS_CHANGED)
            changed.setPackage(context.packageName)
            context.sendBroadcast(changed)
        }

        private fun sendRunningStatusBroadcast(context: Context) {
            val changed = Intent(ACTION_RUNNING_STATUS_CHANGED)
            changed.setPackage(context.packageName)
            context.sendBroadcast(changed)
        }

        private fun readStoredStartResult(context: Context): TrackingStartResult {
            val prefs = context.getSharedPreferences(STATUS_PREFS, Context.MODE_PRIVATE)
            val stored = prefs.getString(KEY_START_RESULT, TrackingStartResult.NOT_ATTEMPTED.name)
            return try {
                TrackingStartResult.valueOf(stored!!)
            } catch (e: IllegalArgumentException) {
                TrackingStartResult.NOT_ATTEMPTED
            }
        }

        private fun storeStartResult(context: Context, result: TrackingStartResult) {
            context.getSharedPreferences(STATUS_PREFS, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_START_RESULT, result.name)
                .apply()
        }

        private fun runningErrorMessage(error: RunningCommandError): String {
            return when (error) {
                RunningCommandError.NO_SESSION -> "No run is in progress."
                RunningCommandError.ALREADY_RUNNING -> "A run is already in progress."
                RunningCommandError.ALREADY_ACTIVE -> "This run is already active."
                RunningCommandError.ALREADY_PAUSED -> "This run is already paused."
                RunningCommandError.SESSION_INTERRUPTED ->
                    "This run was interrupted. Resume, finish or discard it."
                else -> "The run could not be updated."
            }
        }

        private fun toClockState(session: RunningSession): RunningClockState {
            return RunningClockState(
                session.status!!,
                session.startedElapsedMs,
                session.accumulatedMs,
                session.lastResumedElapsedMs,
                session.durationMs,
            )
        }
    }
}
