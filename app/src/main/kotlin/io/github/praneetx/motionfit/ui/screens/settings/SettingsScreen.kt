package io.github.praneetx.motionfit.ui.screens.settings

import android.Manifest
import android.app.Activity
import android.app.TimePickerDialog
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import io.github.praneetx.motionfit.BuildConfig
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.logic.TrackingMode
import io.github.praneetx.motionfit.logic.TrackingStartResult
import io.github.praneetx.motionfit.models.AppSettings
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.services.NotificationHelper
import io.github.praneetx.motionfit.services.ReminderScheduler
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WiseDestructiveButton
import io.github.praneetx.motionfit.ui.components.WiseSecondaryButton
import io.github.praneetx.motionfit.ui.navigation.FloatingNavBar
import io.github.praneetx.motionfit.ui.navigation.TopDestination
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.FormatUtils
import io.github.praneetx.motionfit.utils.OperationResult
import io.github.praneetx.motionfit.viewmodels.SettingsViewModel

/** Which persistence call the next [SettingsViewModel.events] result belongs to. */
private data class PendingAction(
    val kind: Kind,
    val enabled: Boolean = false,
    val hour: Int = 0,
    val minute: Int = 0,
) {
    enum class Kind { REMINDER, AUTO_STEPS, CLEAR_DATA }
}

/**
 * Settings: goals, automatic step counting, local reminders, clear-all-data and
 * app information. Alarms and permissions stay in the screen; values come from
 * [SettingsViewModel].
 */
@Composable
fun SettingsRouteScreen(
    onEditGoals: () -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    viewModel: SettingsViewModel = hiltViewModel(),
) {
    val context = LocalContext.current
    val state by viewModel.state.collectAsStateWithLifecycle()
    var statusToken by rememberSaveable { mutableStateOf(0) }
    var notificationsToken by rememberSaveable { mutableStateOf(0) }
    var pending by remember { mutableStateOf<PendingAction?>(null) }
    var showClearDialog by rememberSaveable { mutableStateOf(false) }

    val notificationLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        if (granted) {
            state.settings?.let { current ->
                ReminderScheduler.schedule(context, current.reminderHour, current.reminderMinute)
            }
        } else {
            Toast.makeText(
                context,
                R.string.settings_notifications_blocked,
                Toast.LENGTH_LONG,
            ).show()
        }
        notificationsToken++
    }

    val trackingLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions(),
    ) { results ->
        ActivityTrackingService.refresh(context)
        statusToken++
        val allGranted = results.isNotEmpty() && results.values.all { it }
        if (!allGranted) {
            Toast.makeText(
                context,
                R.string.settings_auto_permission_denied,
                Toast.LENGTH_LONG,
            ).show()
        }
    }

    fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            notificationLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
        }
    }

    fun requestTrackingPermissionsIfNeeded() {
        val missing = ArrayList<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.ACTIVITY_RECOGNITION,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.ACTIVITY_RECOGNITION)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            missing.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        if (missing.isNotEmpty()) {
            trackingLauncher.launch(missing.toTypedArray())
        }
    }

    fun handleResult(result: OperationResult) {
        val action = pending ?: return
        pending = null
        when (action.kind) {
            PendingAction.Kind.REMINDER -> {
                if (!result.isSuccess()) {
                    Toast.makeText(
                        context,
                        R.string.settings_reminder_save_failed,
                        Toast.LENGTH_LONG,
                    ).show()
                    viewModel.load()
                    return
                }
                if (action.enabled) {
                    NotificationHelper.ensureChannel(context)
                    ReminderScheduler.schedule(context, action.hour, action.minute)
                    requestNotificationPermissionIfNeeded()
                } else {
                    ReminderScheduler.cancel(context)
                }
                notificationsToken++
                Toast.makeText(context, R.string.settings_reminder_saved, Toast.LENGTH_SHORT)
                    .show()
            }
            PendingAction.Kind.AUTO_STEPS -> {
                if (!result.isSuccess()) {
                    Toast.makeText(
                        context,
                        R.string.settings_auto_save_failed,
                        Toast.LENGTH_LONG,
                    ).show()
                    viewModel.load()
                    return
                }
                if (action.enabled) {
                    if (ActivityTrackingService.hasStepCounter(context)) {
                        requestTrackingPermissionsIfNeeded()
                    }
                    ActivityTrackingService.refresh(context)
                    Toast.makeText(context, R.string.settings_auto_enabled, Toast.LENGTH_SHORT)
                        .show()
                } else {
                    ActivityTrackingService.stop(context)
                    Toast.makeText(context, R.string.settings_auto_disabled, Toast.LENGTH_SHORT)
                        .show()
                }
                statusToken++
            }
            PendingAction.Kind.CLEAR_DATA -> {
                if (result.isSuccess()) {
                    ReminderScheduler.cancel(context)
                    Toast.makeText(context, R.string.settings_cleared, Toast.LENGTH_LONG).show()
                } else {
                    Toast.makeText(context, R.string.settings_clear_failed, Toast.LENGTH_LONG)
                        .show()
                }
            }
        }
    }

    LaunchedEffect(viewModel) {
        viewModel.load()
        viewModel.events.collect { result -> handleResult(result) }
    }

    val lifecycleOwner = LocalLifecycleOwner.current
    val skipFirstResume = remember { mutableStateOf(true) }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME) {
                if (skipFirstResume.value) {
                    skipFirstResume.value = false
                } else {
                    viewModel.load()
                    ActivityTrackingService.refresh(context)
                    statusToken++
                    notificationsToken++
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    DisposableEffect(context) {
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(receiverContext: Context?, intent: Intent?) {
                statusToken++
            }
        }
        val filter = IntentFilter(ActivityTrackingService.ACTION_TRACKING_STATUS_CHANGED)
        ContextCompat.registerReceiver(
            context,
            receiver,
            filter,
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        onDispose { context.unregisterReceiver(receiver) }
    }

    val settings = state.settings
    val trackingStatus = remember(statusToken, settings?.isAutoStepsEnabled) {
        resolveTrackingStatus(context, settings?.isAutoStepsEnabled == true)
    }
    val notificationsBlocked = remember(notificationsToken) {
        !NotificationManagerCompat.from(context).areNotificationsEnabled()
    }

    fun launchSystemSettings(intent: Intent): Boolean = try {
        context.startActivity(intent)
        true
    } catch (e: ActivityNotFoundException) {
        Toast.makeText(
            context,
            R.string.settings_auto_settings_unavailable,
            Toast.LENGTH_LONG,
        ).show()
        false
    }

    fun openNotificationSettings() {
        launchSystemSettings(
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName),
        )
    }

    fun requestOrOpenActivityPermission() {
        val activity = context as? Activity
        if (activity == null) {
            return
        }
        if (ActivityTrackingService.hasActivityPermission(context)) {
            statusToken++
            return
        }
        if (ActivityCompat.shouldShowRequestPermissionRationale(
                activity,
                Manifest.permission.ACTIVITY_RECOGNITION,
            )
        ) {
            trackingLauncher.launch(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION))
        } else {
            launchSystemSettings(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:${context.packageName}"),
                ),
            )
        }
    }

    fun showTimePicker() {
        val current = settings ?: return
        TimePickerDialog(
            context,
            { _, hour, minute ->
                pending = PendingAction(
                    PendingAction.Kind.REMINDER,
                    enabled = current.isReminderEnabled,
                    hour = hour,
                    minute = minute,
                )
                viewModel.saveReminder(current.isReminderEnabled, hour, minute)
            },
            current.reminderHour,
            current.reminderMinute,
            true,
        ).show()
    }

    fun sendTestNotification() {
        if (NotificationHelper.showReminder(context, true)) {
            Toast.makeText(context, R.string.notification_test_title, Toast.LENGTH_SHORT).show()
        } else {
            Toast.makeText(context, R.string.settings_notifications_blocked, Toast.LENGTH_LONG)
                .show()
        }
    }

    fun confirmClearData() {
        ActivityTrackingService.stopForDataReset(context)
        pending = PendingAction(PendingAction.Kind.CLEAR_DATA)
        viewModel.clearAllData()
    }

    if (showClearDialog) {
        ClearDataDialog(
            onDismiss = { showClearDialog = false },
            onConfirm = {
                showClearDialog = false
                confirmClearData()
            },
        )
    }

    SettingsContent(
        settings = settings ?: AppSettings(),
        versionLabel = stringResource(R.string.settings_version_format, BuildConfig.VERSION_NAME),
        trackingStatus = trackingStatus,
        notificationsBlocked = notificationsBlocked,
        onEditGoals = onEditGoals,
        onReminderChange = { enabled ->
            val current = settings ?: return@SettingsContent
            pending = PendingAction(
                PendingAction.Kind.REMINDER,
                enabled = enabled,
                hour = current.reminderHour,
                minute = current.reminderMinute,
            )
            viewModel.saveReminder(enabled, current.reminderHour, current.reminderMinute)
        },
        onChangeTime = { showTimePicker() },
        onTestNotification = { sendTestNotification() },
        onAutoStepsChange = { enabled ->
            pending = PendingAction(PendingAction.Kind.AUTO_STEPS, enabled = enabled)
            viewModel.setAutoStepsEnabled(enabled)
        },
        onAllowActivity = { requestOrOpenActivityPermission() },
        onAllowNotifications = { openNotificationSettings() },
        onBatterySettings = {
            val opened = launchSystemSettings(
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
            )
            if (!opened) {
                launchSystemSettings(Intent(Settings.ACTION_SETTINGS))
            }
        },
        onClearData = { showClearDialog = true },
        onSelectTab = onSelectTab,
    )
}

private class SettingsTrackingUi(
    val labelRes: Int,
    val detailRes: Int,
    val showAllowActivity: Boolean,
    val showAllowNotifications: Boolean,
)

private fun resolveTrackingStatus(
    context: Context,
    autoEnabled: Boolean,
): SettingsTrackingUi {
    val notificationsEnabled = NotificationHelper.areTrackingNotificationsEnabled(context)
    val mode = ActivityTrackingService.getEffectiveStatus(context)
    val labelRes: Int
    val detailRes: Int
    when (mode) {
        TrackingMode.ACTIVE -> {
            labelRes = R.string.tracking_status_active
            detailRes = R.string.settings_auto_active_detail
        }
        TrackingMode.APP_OPEN_ONLY -> {
            labelRes = R.string.tracking_status_app_open_only
            detailRes = when {
                !notificationsEnabled -> R.string.settings_auto_app_open_notifications
                ActivityTrackingService.getLastStartResult(context) ==
                    TrackingStartResult.REJECTED -> R.string.settings_auto_app_open_fallback
                else -> R.string.settings_auto_app_open_starting
            }
        }
        TrackingMode.UNAVAILABLE -> {
            labelRes = R.string.tracking_status_unavailable
            detailRes = when {
                !ActivityTrackingService.hasStepCounter(context) ->
                    R.string.settings_auto_unavailable_sensor
                !ActivityTrackingService.hasActivityPermission(context) ->
                    R.string.settings_auto_unavailable_activity
                else -> R.string.settings_auto_unavailable_service
            }
        }
        else -> {
            labelRes = R.string.tracking_status_off
            detailRes = R.string.settings_auto_off_detail
        }
    }
    val sensorAvailable = ActivityTrackingService.hasStepCounter(context)
    return SettingsTrackingUi(
        labelRes = labelRes,
        detailRes = detailRes,
        showAllowActivity = autoEnabled && sensorAvailable &&
            !ActivityTrackingService.hasActivityPermission(context),
        showAllowNotifications = autoEnabled && sensorAvailable && !notificationsEnabled,
    )
}

@Composable
private fun SettingsContent(
    settings: AppSettings,
    versionLabel: String,
    trackingStatus: SettingsTrackingUi,
    notificationsBlocked: Boolean,
    onEditGoals: () -> Unit,
    onReminderChange: (Boolean) -> Unit,
    onChangeTime: () -> Unit,
    onTestNotification: () -> Unit,
    onAutoStepsChange: (Boolean) -> Unit,
    onAllowActivity: () -> Unit,
    onAllowNotifications: () -> Unit,
    onBatterySettings: () -> Unit,
    onClearData: () -> Unit,
    onSelectTab: (TopDestination) -> Unit,
    modifier: Modifier = Modifier,
) {
    val navBottomInset = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft),
    ) {
        Column(
            Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceXl,
                    bottom = WiseDimens.NavContentPadding + navBottomInset,
                ),
        ) {
            Text(
                text = stringResource(R.string.title_settings),
                style = WiseType.ScreenTitle,
                modifier = Modifier
                    .semantics { heading() }
                    .testTag("settings_title"),
            )
            Spacer(Modifier.height(WiseDimens.SpaceXl))

            GoalsCard(onEditGoals = onEditGoals)
            Spacer(Modifier.height(WiseDimens.SpaceLg))
            AutoStepsCard(
                enabled = settings.isAutoStepsEnabled,
                status = trackingStatus,
                onToggle = onAutoStepsChange,
                onAllowActivity = onAllowActivity,
                onAllowNotifications = onAllowNotifications,
                onBatterySettings = onBatterySettings,
            )
            Spacer(Modifier.height(WiseDimens.SpaceLg))
            ReminderCard(
                enabled = settings.isReminderEnabled,
                timeText = FormatUtils.timeText(settings.reminderHour, settings.reminderMinute),
                notificationsBlocked = notificationsBlocked,
                onToggle = onReminderChange,
                onChangeTime = onChangeTime,
                onTestNotification = onTestNotification,
            )
            Spacer(Modifier.height(WiseDimens.SpaceLg))
            DataCard(onClearData = onClearData)
            Spacer(Modifier.height(WiseDimens.SpaceXl))
            Text(
                text = stringResource(R.string.settings_stays),
                style = WiseType.Caption,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth(),
            )
            Text(
                text = versionLabel,
                style = WiseType.Caption,
                textAlign = TextAlign.Center,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("settings_version"),
            )
        }

        FloatingNavBar(
            selected = TopDestination.SETTINGS,
            onSelect = onSelectTab,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(
                    start = WiseDimens.NavMarginSide,
                    end = WiseDimens.NavMarginSide,
                    bottom = WiseDimens.NavMarginBottom,
                ),
        )
    }
}

@Composable
private fun GoalsCard(onEditGoals: () -> Unit) {
    WiseCard(Modifier.fillMaxWidth()) {
        Text(
            text = stringResource(R.string.settings_goals_section),
            style = WiseType.SectionTitle,
        )
        WiseSecondaryButton(
            text = stringResource(R.string.settings_go_goals),
            onClick = onEditGoals,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("settings_edit_goals"),
        )
    }
}

@Composable
private fun AutoStepsCard(
    enabled: Boolean,
    status: SettingsTrackingUi,
    onToggle: (Boolean) -> Unit,
    onAllowActivity: () -> Unit,
    onAllowNotifications: () -> Unit,
    onBatterySettings: () -> Unit,
) {
    WiseCard(Modifier.fillMaxWidth()) {
        SwitchRow(
            label = stringResource(R.string.settings_auto_section),
            checked = enabled,
            onToggle = onToggle,
            toggleTag = "settings_auto_toggle",
            switchTag = "settings_auto_switch",
        )
        val statusLabel = stringResource(status.labelRes)
        val statusDescription = stringResource(
            R.string.tracking_status_description,
            statusLabel,
        )
        Text(
            text = statusLabel,
            style = WiseType.Metric,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceSm)
                .semantics {
                    liveRegion = LiveRegionMode.Polite
                    contentDescription = statusDescription
                }
                .testTag("settings_auto_status"),
        )
        Text(
            text = stringResource(status.detailRes),
            style = WiseType.Secondary,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceXs)
                .testTag("settings_auto_detail"),
        )
        if (status.showAllowActivity) {
            WiseSecondaryButton(
                text = stringResource(R.string.settings_auto_allow_activity),
                onClick = onAllowActivity,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceLg)
                    .testTag("settings_allow_activity"),
            )
        }
        if (status.showAllowNotifications) {
            WiseSecondaryButton(
                text = stringResource(R.string.settings_auto_allow_notifications),
                onClick = onAllowNotifications,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceSm)
                    .testTag("settings_allow_notifications"),
            )
        }
        TextButton(
            onClick = onBatterySettings,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceSm)
                .testTag("settings_battery"),
            colors = ButtonDefaults.textButtonColors(contentColor = WiseColors.Ink),
            contentPadding = PaddingValues(vertical = WiseDimens.SpaceMd),
        ) {
            Text(
                text = stringResource(R.string.settings_auto_battery_settings),
                style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
            )
        }
        Text(
            text = stringResource(R.string.settings_auto_limits),
            style = WiseType.Caption,
            modifier = Modifier.padding(top = WiseDimens.SpaceMd),
        )
    }
}

@Composable
private fun ReminderCard(
    enabled: Boolean,
    timeText: String,
    notificationsBlocked: Boolean,
    onToggle: (Boolean) -> Unit,
    onChangeTime: () -> Unit,
    onTestNotification: () -> Unit,
) {
    WiseCard(Modifier.fillMaxWidth()) {
        SwitchRow(
            label = stringResource(R.string.settings_reminders_section),
            checked = enabled,
            onToggle = onToggle,
            toggleTag = "settings_reminder_toggle",
            switchTag = "settings_reminder_switch",
        )
        Column(Modifier.padding(top = WiseDimens.SpaceMd)) {
            Text(
                text = stringResource(R.string.settings_reminder_time),
                style = WiseType.Secondary,
            )
            Text(
                text = timeText,
                style = WiseType.Metric,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("settings_reminder_time"),
            )
            TextButton(
                onClick = onChangeTime,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("settings_change_time"),
                colors = ButtonDefaults.textButtonColors(contentColor = WiseColors.Ink),
                contentPadding = PaddingValues(horizontal = WiseDimens.SpaceSm, vertical = WiseDimens.SpaceMd),
            ) {
                Text(
                    text = stringResource(R.string.settings_change_time),
                    style = MaterialTheme.typography.labelLarge.copy(color = WiseColors.Ink),
                )
            }
        }
        if (notificationsBlocked) {
            Text(
                text = stringResource(R.string.settings_notifications_blocked),
                style = WiseType.Caption.copy(color = WiseColors.Negative),
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceSm)
                    .testTag("settings_notifications_blocked"),
            )
        }
        WiseSecondaryButton(
            text = stringResource(R.string.settings_test_notification),
            onClick = onTestNotification,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("settings_test_notification"),
        )
        Text(
            text = stringResource(R.string.settings_reminder_test_hint),
            style = WiseType.Caption,
            modifier = Modifier.padding(top = WiseDimens.SpaceMd),
        )
        Text(
            text = stringResource(R.string.settings_permission_caption),
            style = WiseType.Caption,
            modifier = Modifier.padding(top = WiseDimens.SpaceSm),
        )
    }
}

@Composable
private fun DataCard(onClearData: () -> Unit) {
    WiseCard(Modifier.fillMaxWidth()) {
        Text(
            text = stringResource(R.string.settings_data_section),
            style = WiseType.SectionTitle,
        )
        Text(
            text = stringResource(R.string.settings_clear_subtitle),
            style = WiseType.Caption,
            modifier = Modifier.padding(top = WiseDimens.SpaceSm),
        )
        WiseDestructiveButton(
            text = stringResource(R.string.settings_clear_data),
            onClick = onClearData,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("settings_clear_data"),
        )
    }
}

@Composable
private fun SwitchRow(
    label: String,
    checked: Boolean,
    onToggle: (Boolean) -> Unit,
    toggleTag: String,
    switchTag: String,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .toggleable(
                value = checked,
                role = Role.Switch,
                onValueChange = onToggle,
            )
            .testTag(toggleTag),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = label,
            style = WiseType.SectionTitle,
            modifier = Modifier.weight(1f),
        )
        Switch(
            checked = checked,
            onCheckedChange = null,
            colors = SwitchDefaults.colors(
                checkedThumbColor = WiseColors.Ink,
                checkedTrackColor = WiseColors.Primary,
                uncheckedThumbColor = WiseColors.Canvas,
                uncheckedTrackColor = WiseColors.Mute,
            ),
            modifier = Modifier
                .padding(start = WiseDimens.SpaceMd)
                .testTag(switchTag),
        )
    }
}

@Composable
private fun ClearDataDialog(onDismiss: () -> Unit, onConfirm: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.settings_clear_title)) },
        text = { Text(stringResource(R.string.settings_clear_message)) },
        confirmButton = {
            TextButton(
                onClick = onConfirm,
                modifier = Modifier.testTag("settings_clear_confirm"),
            ) {
                Text(
                    text = stringResource(R.string.settings_clear_confirm),
                    color = WiseColors.Negative,
                )
            }
        },
        dismissButton = {
            TextButton(
                onClick = onDismiss,
                modifier = Modifier.testTag("settings_clear_cancel"),
            ) {
                Text(stringResource(R.string.action_cancel))
            }
        },
    )
}

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun SettingsPreview() {
    MotionfitTheme {
        SettingsContent(
            settings = AppSettings(
                isReminderEnabled = true,
                reminderHour = 8,
                reminderMinute = 0,
                isAutoStepsEnabled = true,
            ),
            versionLabel = "Version 1.0",
            trackingStatus = SettingsTrackingUi(
                R.string.tracking_status_active,
                R.string.settings_auto_active_detail,
                showAllowActivity = false,
                showAllowNotifications = false,
            ),
            notificationsBlocked = false,
            onEditGoals = {},
            onReminderChange = {},
            onChangeTime = {},
            onTestNotification = {},
            onAutoStepsChange = {},
            onAllowActivity = {},
            onAllowNotifications = {},
            onBatterySettings = {},
            onClearData = {},
            onSelectTab = {},
        )
    }
}
