package io.github.praneetx.motionfit

import android.Manifest
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.view.WindowManager

import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

import io.github.praneetx.motionfit.logic.RunningSnapshot
import io.github.praneetx.motionfit.logic.TrackingMode
import io.github.praneetx.motionfit.logic.TrackingStartResult
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.services.NotificationHelper
import io.github.praneetx.motionfit.services.ReminderScheduler
import io.github.praneetx.motionfit.utils.OperationResult

/**
 * Flutter host for the platform bridge (MethodChannel + EventChannel) and
 * translation of legacy notification intents into navigation events.
 */
class MainActivity : FlutterActivity() {

    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventSink: EventChannel.EventSink? = null
    private var pendingLaunchEvent: Map<String, Any?>? = null

    private var trackingService: ActivityTrackingService? = null
    private var serviceBinding = false
    private val pendingServiceCalls = ArrayList<() -> Unit>()

    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingPermissionKind: String? = null

    private val serviceConnection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, service: IBinder?) {
            val binder = service as? ActivityTrackingService.LocalBinder
            trackingService = binder?.getService()
            serviceBinding = false
            val queued = ArrayList(pendingServiceCalls)
            pendingServiceCalls.clear()
            for (action in queued) action()
        }

        override fun onServiceDisconnected(name: ComponentName?) {
            trackingService = null
            serviceBinding = false
            val queued = ArrayList(pendingServiceCalls)
            pendingServiceCalls.clear()
            for (call in queued) call()
        }
    }

    private val trackingReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                ActivityTrackingService.ACTION_TRACKING_STATUS_CHANGED ->
                    emitEvent(mapOf("type" to "tracking"))
                ActivityTrackingService.ACTION_DAILY_STEPS_CHANGED ->
                    emitEvent(mapOf("type" to "steps"))
                ActivityTrackingService.ACTION_RUNNING_STATUS_CHANGED ->
                    emitEvent(
                        mapOf(
                            "type" to "running",
                            "snapshot" to snapshotMap(
                                ActivityTrackingService.currentRunningSnapshot(applicationContext)
                            ),
                        )
                    )
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) {
            readNavigationIntent(intent)
        }
        val filter = IntentFilter().apply {
            addAction(ActivityTrackingService.ACTION_TRACKING_STATUS_CHANGED)
            addAction(ActivityTrackingService.ACTION_DAILY_STEPS_CHANGED)
            addAction(ActivityTrackingService.ACTION_RUNNING_STATUS_CHANGED)
        }
        ContextCompat.registerReceiver(this, trackingReceiver, filter, ContextCompat.RECEIVER_NOT_EXPORTED)
        bindTrackingService()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        readNavigationIntent(intent)
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(trackingReceiver)
        } catch (ignored: IllegalArgumentException) {
            // Receiver was not registered.
        }
        // Let queued service operations finish before unbinding.
        if (trackingService != null || serviceBinding) {
            try {
                unbindService(serviceConnection)
            } catch (ignored: IllegalArgumentException) {
                // Not bound.
            }
        }
        trackingService = null
        serviceBinding = false
        pendingPermissionResult = null
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PLATFORM_CHANNEL)
            .setMethodCallHandler { call, result -> handleMethod(call, result) }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENTS_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    val pending = pendingLaunchEvent
                    if (pending != null) {
                        pendingLaunchEvent = null
                        mainHandler.post { events?.success(pending) }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    private fun bindTrackingService() {
        if (trackingService != null || serviceBinding) return
        serviceBinding = true
        try {
            bindService(
                Intent(this, ActivityTrackingService::class.java),
                serviceConnection,
                Context.BIND_AUTO_CREATE,
            )
        } catch (e: RuntimeException) {
            serviceBinding = false
        }
    }

    private fun withTrackingService(action: (ActivityTrackingService?) -> Unit) {
        val service = trackingService
        if (service != null) {
            action(service)
            return
        }
        pendingServiceCalls.add {
            val connected = trackingService
            if (connected != null) action(connected) else action(null)
        }
        bindTrackingService()
        if (!serviceBinding && trackingService == null) {
            val queued = ArrayList(pendingServiceCalls)
            pendingServiceCalls.clear()
            for (call in queued) call()
        }
    }

    private fun readNavigationIntent(intent: Intent?) {
        if (intent == null) return
        val event: Map<String, Any?>? = when {
            intent.getBooleanExtra(EXTRA_OPEN_RUN, false) -> mapOf(
                "type" to "navigation",
                "target" to "run",
                "confirmStop" to intent.getBooleanExtra(EXTRA_CONFIRM_STOP, false),
            )
            intent.getBooleanExtra(EXTRA_OPEN_WORKOUTS, false) -> mapOf(
                "type" to "navigation",
                "target" to "workouts",
            )
            intent.getBooleanExtra(EXTRA_OPEN_PROGRESS, false) -> mapOf(
                "type" to "navigation",
                "target" to "progress",
            )
            intent.hasExtra(EXTRA_OPEN_WORKOUT) -> mapOf(
                "type" to "navigation",
                "target" to "workout",
                "workoutId" to intent.getLongExtra(EXTRA_OPEN_WORKOUT, 0L),
            )
            else -> null
        }
        if (event == null) return
        val sink = eventSink
        if (sink != null) {
            sink.success(event)
        } else {
            pendingLaunchEvent = event
        }
    }

    private fun emitEvent(event: Map<String, Any?>) {
        mainHandler.post {
            eventSink?.success(event)
        }
    }

    private fun handleMethod(call: MethodCall, result: MethodChannel.Result) {
        val app = applicationContext
        when (call.method) {
            "getDatabasePath" -> {
                val file = getDatabasePath("fitness_tracker.db")
                file.parentFile?.mkdirs()
                result.success(file.absolutePath)
            }
            "getTrackingStatus" -> {
                val mode = ActivityTrackingService.getEffectiveStatus(app)
                result.success(
                    mapOf(
                        "mode" to modeToDart(mode),
                        "sensorAvailable" to ActivityTrackingService.hasStepCounter(app),
                        "activityPermissionGranted" to ActivityTrackingService.hasActivityPermission(app),
                        "notificationsAllowed" to NotificationHelper.areTrackingNotificationsEnabled(app),
                        "lastStartResult" to startResultToDart(ActivityTrackingService.getLastStartResult(app)),
                    )
                )
            }
            "notificationsEnabled" ->
                result.success(NotificationManagerCompat.from(app).areNotificationsEnabled())
            "refreshTracking" -> {
                ActivityTrackingService.refresh(app)
                result.success(null)
            }
            "stopTracking" -> {
                ActivityTrackingService.stop(app)
                result.success(null)
            }
            "stopForDataReset" -> {
                ActivityTrackingService.stopForDataReset(app)
                result.success(null)
            }
            "calibrateSteps" -> {
                val dateIso = call.argument<String>("dateIso")
                val total = call.argument<Int>("total") ?: 0
                result.success(operationMap(ActivityTrackingService.calibrate(app, dateIso, total)))
            }
            "requestTrackingPermissions" -> requestTrackingPermissions(result)
            "requestOrOpenActivityPermission" -> requestOrOpenActivityPermission(result)
            "openNotificationSettings" -> result.success(openNotificationSettings())
            "openBatterySettings" -> result.success(openBatterySettings())
            "requestNotificationPermission" -> requestNotificationPermission(result)
            "scheduleReminder" -> {
                val hour = call.argument<Int>("hour") ?: 0
                val minute = call.argument<Int>("minute") ?: 0
                NotificationHelper.ensureChannel(app)
                ReminderScheduler.schedule(app, hour, minute)
                result.success(null)
            }
            "cancelReminder" -> {
                ReminderScheduler.cancel(app)
                result.success(null)
            }
            "showTestNotification" ->
                result.success(NotificationHelper.showReminder(app, true))
            "setKeepScreenOn" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                runOnUiThread {
                    if (enabled) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                }
                result.success(null)
            }
            "runningGetSnapshot" -> result.success(
                snapshotMap(ActivityTrackingService.currentRunningSnapshot(app))
            )
            "runningEnvironment" -> result.success(
                mapOf(
                    "sensorAvailable" to ActivityTrackingService.hasStepCounter(app),
                    "activityPermissionGranted" to ActivityTrackingService.hasActivityPermission(app),
                    "notificationsAllowed" to NotificationHelper.areTrackingNotificationsEnabled(app),
                )
            )
            "runningStart" -> withTrackingService { service ->
                result.success(operationMap(service?.startRun()
                    ?: OperationResult.error("The run could not be updated.")))
            }
            "runningPause" -> withTrackingService { service ->
                result.success(operationMap(service?.pauseRun()
                    ?: OperationResult.error("The run could not be updated.")))
            }
            "runningResume" -> withTrackingService { service ->
                result.success(operationMap(service?.resumeRun()
                    ?: OperationResult.error("The run could not be updated.")))
            }
            "runningDiscard" -> withTrackingService { service ->
                result.success(operationMap(service?.discardRun()
                    ?: OperationResult.error("The run could not be updated.")))
            }
            "runningFinish" -> withTrackingService { service ->
                if (service == null) {
                    result.success(
                        mapOf(
                            "ok" to false,
                            "message" to "The run could not be updated.",
                            "durationMs" to 0,
                        )
                    )
                    return@withTrackingService
                }
                val outcome = service.finishRun()
                result.success(
                    if (outcome.isSuccess()) {
                        mapOf(
                            "ok" to true,
                            "durationMs" to service.getLastFinishedDurationMs(),
                            "stepCount" to service.getLastFinishedStepCount(),
                        )
                    } else {
                        mapOf("ok" to false, "message" to outcome.message, "durationMs" to 0)
                    }
                )
            }
            "runningRequestFinishSnapshot" -> withTrackingService { service ->
                val snapshot = service?.requestFinishSnapshot()
                    ?: ActivityTrackingService.currentRunningSnapshot(app)
                result.success(snapshotMap(snapshot))
            }
            "runningRefresh" -> {
                ActivityTrackingService.refresh(app)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun requestTrackingPermissions(result: MethodChannel.Result) {
        val missing = ArrayList<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.ACTIVITY_RECOGNITION) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.ACTIVITY_RECOGNITION)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        if (missing.isEmpty()) {
            ActivityTrackingService.refresh(applicationContext)
            result.success("granted")
            return
        }
        if (pendingPermissionResult != null) {
            result.success("denied")
            return
        }
        pendingPermissionResult = result
        pendingPermissionKind = "tracking"
        requestPermissions(missing.toTypedArray(), REQUEST_TRACKING_PERMISSIONS)
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(NotificationManagerCompat.from(applicationContext).areNotificationsEnabled())
            return
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }
        if (pendingPermissionResult != null) {
            result.success(false)
            return
        }
        pendingPermissionResult = result
        pendingPermissionKind = "notification"
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_NOTIFICATION_PERMISSION)
    }

    private fun requestOrOpenActivityPermission(result: MethodChannel.Result) {
        if (ActivityTrackingService.hasActivityPermission(this)) {
            result.success(true)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            shouldShowRequestPermissionRationale(Manifest.permission.ACTIVITY_RECOGNITION)
        ) {
            if (pendingPermissionResult != null) {
                result.success(false)
                return
            }
            pendingPermissionResult = result
            pendingPermissionKind = "activity"
            requestPermissions(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION), REQUEST_ACTIVITY_PERMISSION)
            return
        }
        val opened = try {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:$packageName"),
                )
            )
            true
        } catch (e: RuntimeException) {
            false
        }
        result.success(opened)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_TRACKING_PERMISSIONS &&
            requestCode != REQUEST_NOTIFICATION_PERMISSION &&
            requestCode != REQUEST_ACTIVITY_PERMISSION
        ) {
            return
        }
        val callback = pendingPermissionResult
        val kind = pendingPermissionKind
        pendingPermissionResult = null
        pendingPermissionKind = null
        val allGranted = grantResults.isNotEmpty() &&
            grantResults.all { it == PackageManager.PERMISSION_GRANTED }
        if (requestCode == REQUEST_TRACKING_PERMISSIONS || requestCode == REQUEST_ACTIVITY_PERMISSION) {
            ActivityTrackingService.refresh(applicationContext)
        }
        when (kind) {
            "tracking" -> callback?.success(if (allGranted) "granted" else "denied")
            "notification" -> callback?.success(allGranted)
            "activity" -> callback?.success(allGranted)
            else -> Unit
        }
    }

    private fun openNotificationSettings(): Boolean {
        return try {
            startActivity(
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            )
            true
        } catch (e: RuntimeException) {
            false
        }
    }

    private fun openBatterySettings(): Boolean {
        return try {
            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            true
        } catch (e: RuntimeException) {
            try {
                startActivity(Intent(Settings.ACTION_SETTINGS))
                true
            } catch (second: RuntimeException) {
                false
            }
        }
    }

    private fun modeToDart(mode: TrackingMode): String = when (mode) {
        TrackingMode.OFF -> "off"
        TrackingMode.ACTIVE -> "active"
        TrackingMode.APP_OPEN_ONLY -> "appOpenOnly"
        TrackingMode.UNAVAILABLE -> "unavailable"
    }

    private fun startResultToDart(value: TrackingStartResult): String = when (value) {
        TrackingStartResult.NOT_ATTEMPTED -> "notAttempted"
        TrackingStartResult.STARTED -> "started"
        TrackingStartResult.REJECTED -> "rejected"
    }

    private fun operationMap(result: OperationResult): Map<String, Any?> = mapOf(
        "ok" to result.isSuccess(),
        "message" to result.message,
    )

    private fun snapshotMap(snapshot: RunningSnapshot): Map<String, Any?> = mapOf(
        "status" to snapshot.status.name.lowercase(),
        "durationMs" to snapshot.durationMs,
        "stepCount" to snapshot.stepCount,
        "cadence" to snapshot.cadence,
        "sensorAvailable" to snapshot.sensorAvailable,
        "foregroundTracking" to snapshot.foregroundTracking,
        "notificationsAllowed" to snapshot.notificationsAllowed,
        "startedAt" to snapshot.startedAt,
    )

    companion object {
        private const val PLATFORM_CHANNEL = "io.github.praneetx.motionfit/platform"
        private const val EVENTS_CHANNEL = "io.github.praneetx.motionfit/events"
        private const val REQUEST_TRACKING_PERMISSIONS = 4101
        private const val REQUEST_NOTIFICATION_PERMISSION = 4102
        private const val REQUEST_ACTIVITY_PERMISSION = 4103

        const val EXTRA_OPEN_RUN = "io.github.praneetx.motionfit.extra.OPEN_RUN"
        const val EXTRA_CONFIRM_STOP = "io.github.praneetx.motionfit.extra.CONFIRM_STOP"
        const val EXTRA_OPEN_WORKOUTS = "io.github.praneetx.motionfit.extra.OPEN_WORKOUTS"
        const val EXTRA_OPEN_PROGRESS = "io.github.praneetx.motionfit.extra.OPEN_PROGRESS"
        const val EXTRA_OPEN_WORKOUT = "io.github.praneetx.motionfit.extra.OPEN_WORKOUT"
    }
}
