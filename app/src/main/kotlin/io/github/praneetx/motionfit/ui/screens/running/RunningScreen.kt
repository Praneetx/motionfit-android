package io.github.praneetx.motionfit.ui.screens.running

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import android.widget.Toast

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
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
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle

import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.logic.RunningSnapshot
import io.github.praneetx.motionfit.logic.RunningSnapshotStatus
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.services.NotificationHelper
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.FormatUtils
import io.github.praneetx.motionfit.utils.UiAnimations
import io.github.praneetx.motionfit.viewmodels.RunningEvent
import io.github.praneetx.motionfit.viewmodels.RunningUiState
import io.github.praneetx.motionfit.viewmodels.RunningViewModel

/**
 * Run route. Focused task: no floating navigation, and leaving it never stops
 * the run. The service owns the clock and durable session; this screen renders
 * Ready, Running, Paused, Interrupted, Finishing, Saved and Error states.
 */
@Composable
fun RunRouteScreen(
    confirmStop: Boolean,
    onClose: () -> Unit,
    viewModel: RunningViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val view = LocalView.current
    val lifecycleOwner = LocalLifecycleOwner.current

    LaunchedEffect(confirmStop) {
        if (confirmStop) {
            viewModel.requestStopWhenConnected()
        }
    }

    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            when (event) {
                Lifecycle.Event.ON_START -> viewModel.start()
                Lifecycle.Event.ON_RESUME -> viewModel.refresh()
                Lifecycle.Event.ON_STOP -> viewModel.stop()
                else -> Unit
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    val savedAnnouncement = stringResource(R.string.running_announce_saved)
    val startedAnnouncement = stringResource(R.string.running_announce_started)
    val resumedAnnouncement = stringResource(R.string.running_announce_resumed)
    val pausedAnnouncement = stringResource(R.string.running_announce_paused)
    val interruptedAnnouncement = stringResource(R.string.running_announce_interrupted)

    LaunchedEffect(Unit) {
        viewModel.events.collect { event ->
            when (event) {
                is RunningEvent.Toast ->
                    Toast.makeText(context, event.message, Toast.LENGTH_SHORT).show()
                is RunningEvent.AnnounceSaved ->
                    view.announceForAccessibility(savedAnnouncement)
            }
        }
    }

    var previousStatus by remember { mutableStateOf<RunningSnapshotStatus?>(null) }
    LaunchedEffect(state.snapshot.status) {
        val previous = previousStatus
        val current = state.snapshot.status
        previousStatus = current
        if (previous == null || previous == current ||
            state.finishing || state.summary != null || state.error != null
        ) {
            return@LaunchedEffect
        }
        val message = when (current) {
            RunningSnapshotStatus.RUNNING -> if (previous == RunningSnapshotStatus.PAUSED) {
                resumedAnnouncement
            } else {
                startedAnnouncement
            }
            RunningSnapshotStatus.PAUSED -> pausedAnnouncement
            RunningSnapshotStatus.INTERRUPTED -> interruptedAnnouncement
            else -> null
        } ?: return@LaunchedEffect
        view.announceForAccessibility(message)
    }

    val keepScreenOn = state.snapshot.status == RunningSnapshotStatus.RUNNING &&
        !state.finishing && state.summary == null && state.error == null
    DisposableEffect(keepScreenOn) {
        view.keepScreenOn = keepScreenOn
        onDispose { view.keepScreenOn = false }
    }

    val activityPermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { viewModel.onPermissionsChanged() }
    val notificationPermissionLauncher = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { viewModel.onPermissionsChanged() }

    RunningContent(
        state = state,
        enabled = state.connected,
        onClose = onClose,
        onStartRun = viewModel::startRun,
        onTogglePauseResume = viewModel::togglePauseResume,
        onStopRun = viewModel::requestStopConfirmation,
        onRecoveryResume = viewModel::resumeInterruptedRun,
        onRecoveryFinish = viewModel::requestStopConfirmation,
        onRecoveryDiscard = viewModel::requestDiscardConfirmation,
        onSummaryDone = onClose,
        onRetry = viewModel::retry,
        onGrantActivity = {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
                ContextCompat.checkSelfPermission(
                    context,
                    Manifest.permission.ACTIVITY_RECOGNITION,
                ) == PackageManager.PERMISSION_GRANTED
            ) {
                viewModel.onPermissionsChanged()
            } else {
                activityPermissionLauncher.launch(Manifest.permission.ACTIVITY_RECOGNITION)
            }
        },
        onOpenNotificationSettings = {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                ContextCompat.checkSelfPermission(
                    context,
                    Manifest.permission.POST_NOTIFICATIONS,
                ) != PackageManager.PERMISSION_GRANTED
            ) {
                notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
            } else {
                try {
                    context.startActivity(
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName),
                    )
                } catch (e: RuntimeException) {
                    Toast.makeText(
                        context,
                        R.string.running_status_notifications_body,
                        Toast.LENGTH_LONG,
                    ).show()
                }
            }
        },
    )

    state.stopConfirmation?.let { confirmation ->
        val stepsText = if (confirmation.stepCount == null) {
            stringResource(R.string.running_stop_steps_unknown)
        } else {
            stringResource(R.string.running_stop_steps, FormatUtils.intText(confirmation.stepCount))
        }
        AlertDialog(
            onDismissRequest = viewModel::dismissStopConfirmation,
            title = { Text(stringResource(R.string.running_stop_confirm_title)) },
            text = {
                Text(
                    stringResource(
                        R.string.running_stop_confirm_message,
                        FormatUtils.clockText(confirmation.durationMs),
                        stepsText,
                    ),
                )
            },
            confirmButton = {
                TextButton(onClick = viewModel::confirmFinish) {
                    Text(
                        text = stringResource(R.string.running_confirm_button),
                        color = WiseColors.Ink,
                    )
                }
            },
            dismissButton = {
                TextButton(onClick = viewModel::dismissStopConfirmation) {
                    Text(
                        text = stringResource(
                            if (confirmation.interrupted) {
                                R.string.action_cancel
                            } else {
                                R.string.running_keep_running
                            },
                        ),
                        color = WiseColors.Ink,
                    )
                }
            },
            containerColor = WiseColors.Canvas,
        )
    }

    if (state.discardConfirmation) {
        AlertDialog(
            onDismissRequest = viewModel::dismissDiscardConfirmation,
            title = { Text(stringResource(R.string.running_discard_title)) },
            text = { Text(stringResource(R.string.running_discard_message)) },
            confirmButton = {
                TextButton(onClick = viewModel::confirmDiscard) {
                    Text(
                        text = stringResource(R.string.running_discard_confirm),
                        color = WiseColors.NegativeDeep,
                    )
                }
            },
            dismissButton = {
                TextButton(onClick = viewModel::dismissDiscardConfirmation) {
                    Text(
                        text = stringResource(R.string.action_cancel),
                        color = WiseColors.Ink,
                    )
                }
            },
            containerColor = WiseColors.Canvas,
        )
    }
}

@Composable
fun RunningContent(
    state: RunningUiState,
    enabled: Boolean,
    onClose: () -> Unit,
    onStartRun: () -> Unit,
    onTogglePauseResume: () -> Unit,
    onStopRun: () -> Unit,
    onRecoveryResume: () -> Unit,
    onRecoveryFinish: () -> Unit,
    onRecoveryDiscard: () -> Unit,
    onSummaryDone: () -> Unit,
    onRetry: () -> Unit,
    onGrantActivity: () -> Unit,
    onOpenNotificationSettings: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val status = state.snapshot.status
    val ready = status == RunningSnapshotStatus.READY
    val running = status == RunningSnapshotStatus.RUNNING
    val paused = status == RunningSnapshotStatus.PAUSED
    val interrupted = status == RunningSnapshotStatus.INTERRUPTED
    val session = running || paused || interrupted

    val summary = state.summary
    val terminal = state.finishing || summary != null || state.error != null

    val timerMs = summary?.durationMs ?: state.snapshot.durationMs
    val steps = if (summary != null) summary.stepCount else state.snapshot.stepCount
    val cadence = if (summary != null) null else state.snapshot.cadence

    val navBottomInset = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft),
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .statusBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceXl,
                    bottom = WiseDimens.SpaceXxl + navBottomInset,
                ),
        ) {
            RunHeader(onClose)
            Text(
                text = stringResource(R.string.running_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.padding(top = WiseDimens.SpaceXs),
            )
            StateLabel(state, modifier = Modifier.padding(top = WiseDimens.SpaceMd))
            Spacer(Modifier.height(WiseDimens.SpaceMd))
            TimerCard(timerMs)

            Spacer(Modifier.height(WiseDimens.SpaceXl))
            if (ready && !terminal) {
                WisePrimaryButton(
                    text = stringResource(R.string.running_start),
                    onClick = onStartRun,
                    enabled = enabled,
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("running_start"),
                )
            }
            if ((running || paused) && !terminal) {
                Row(Modifier.fillMaxWidth()) {
                    WisePrimaryButton(
                        text = stringResource(
                            if (paused) R.string.running_resume else R.string.running_pause,
                        ),
                        onClick = onTogglePauseResume,
                        enabled = enabled,
                        modifier = Modifier
                            .weight(1f)
                            .testTag("running_pause_resume"),
                    )
                    Spacer(Modifier.size(WiseDimens.SpaceMd))
                    WiseDestructiveButton(
                        text = stringResource(R.string.running_stop),
                        onClick = onStopRun,
                        enabled = enabled,
                        modifier = Modifier
                            .weight(1f)
                            .testTag("running_stop"),
                    )
                }
            }

            if (interrupted && !terminal) {
                RecoveryCard(
                    enabled = enabled,
                    onResume = onRecoveryResume,
                    onFinish = onRecoveryFinish,
                    onDiscard = onRecoveryDiscard,
                    modifier = Modifier.padding(top = WiseDimens.SpaceMd),
                )
            }

            MetricsRow(
                steps = steps,
                cadence = cadence,
                modifier = Modifier.padding(top = WiseDimens.SpaceMd),
            )

            if (!terminal && (ready || session)) {
                StatusCard(
                    state = state,
                    onGrantActivity = onGrantActivity,
                    onOpenNotificationSettings = onOpenNotificationSettings,
                    modifier = Modifier.padding(top = WiseDimens.SpaceMd),
                )
            }

            if (state.finishing) {
                FinishingCard(Modifier.padding(top = WiseDimens.SpaceMd))
            }

            if (summary != null && !state.finishing) {
                SummaryCard(
                    summary = summary,
                    onDone = onSummaryDone,
                    modifier = Modifier.padding(top = WiseDimens.SpaceMd),
                )
            }

            state.error?.takeIf { !state.finishing }?.let { error ->
                ErrorCard(
                    error = error,
                    onRetry = onRetry,
                    modifier = Modifier.padding(top = WiseDimens.SpaceMd),
                )
            }

            if (session && !terminal) {
                Text(
                    text = stringResource(R.string.running_back_note),
                    style = MaterialTheme.typography.bodySmall,
                    modifier = Modifier
                        .padding(top = WiseDimens.SpaceMd)
                        .testTag("running_back_note"),
                )
            }
        }
    }
}

@Composable
private fun RunHeader(onClose: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconButton(
            onClick = onClose,
            modifier = Modifier.testTag("running_close"),
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_chevron_left),
                contentDescription = stringResource(R.string.running_close),
                tint = WiseColors.Ink,
            )
        }
        Text(
            text = stringResource(R.string.title_run),
            style = MaterialTheme.typography.headlineLarge,
            modifier = Modifier
                .weight(1f)
                .padding(start = WiseDimens.SpaceXs)
                .semantics { heading() },
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        Box(
            modifier = Modifier.size(WiseDimens.TouchMin),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_run),
                contentDescription = null,
                tint = WiseColors.Ink,
                modifier = Modifier.size(WiseDimens.NavIcon),
            )
        }
    }
}

@Composable
private fun StateLabel(state: RunningUiState, modifier: Modifier = Modifier) {
    val textRes: Int
    val background: androidx.compose.ui.graphics.Color
    when {
        state.error != null -> {
            textRes = R.string.running_state_error
            background = WiseColors.CanvasSoft
        }
        state.finishing -> {
            textRes = R.string.running_state_saving
            background = WiseColors.CanvasSoft
        }
        state.summary != null -> {
            textRes = R.string.running_state_saved
            background = WiseColors.PrimaryPale
        }
        state.snapshot.status == RunningSnapshotStatus.RUNNING -> {
            textRes = R.string.running_state_running
            background = WiseColors.PrimaryPale
        }
        state.snapshot.status == RunningSnapshotStatus.PAUSED -> {
            textRes = R.string.running_state_paused
            background = WiseColors.CanvasSoft
        }
        state.snapshot.status == RunningSnapshotStatus.INTERRUPTED -> {
            textRes = R.string.running_state_interrupted
            background = WiseColors.CanvasSoft
        }
        else -> {
            textRes = R.string.running_state_ready
            background = WiseColors.PrimaryPale
        }
    }
    Text(
        text = stringResource(textRes),
        style = WiseType.Label,
        modifier = modifier
            .clip(RoundedCornerShape(WiseDimens.RadiusPill))
            .background(background)
            .padding(horizontal = WiseDimens.SpaceMd, vertical = WiseDimens.SpaceXs)
            .testTag("running_state_label"),
    )
}

@Composable
private fun TimerCard(durationMs: Long) {
    val clock = FormatUtils.clockText(durationMs)
    val description = stringResource(R.string.running_timer_accessibility, clock)
    WiseCard(
        containerColor = WiseColors.Ink,
        contentPadding = PaddingValues(WiseDimens.SpaceLg),
    ) {
        Text(
            text = stringResource(R.string.running_timer_label),
            style = MaterialTheme.typography.bodySmall.copy(color = WiseColors.CanvasSoft),
        )
        Text(
            text = clock,
            style = WiseType.Hero.copy(color = WiseColors.Primary),
            autoSize = TextAutoSize.StepBased(
                minFontSize = 30.sp,
                maxFontSize = 56.sp,
                stepSize = 2.sp,
            ),
            maxLines = 1,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceXs)
                .semantics { contentDescription = description }
                .testTag("running_timer"),
        )
    }
}

@Composable
private fun MetricsRow(
    steps: Int?,
    cadence: Int?,
    modifier: Modifier = Modifier,
) {
    Row(modifier = modifier.fillMaxWidth()) {
        MetricCard(
            label = stringResource(R.string.running_steps_label),
            value = if (steps == null) {
                stringResource(R.string.running_dash)
            } else {
                FormatUtils.intText(steps)
            },
            description = if (steps == null) {
                stringResource(R.string.running_steps_unavailable_accessibility)
            } else {
                stringResource(R.string.running_steps_accessibility, FormatUtils.intText(steps))
            },
            helper = stringResource(R.string.running_steps_helper),
            tag = "running_steps",
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.size(WiseDimens.SpaceMd))
        MetricCard(
            label = stringResource(R.string.running_cadence_label),
            value = if (cadence == null) {
                stringResource(R.string.running_dash)
            } else {
                FormatUtils.intText(cadence)
            },
            description = if (cadence == null) {
                stringResource(R.string.running_cadence_unavailable_accessibility)
            } else {
                pluralStringResource(
                    R.plurals.running_cadence_accessibility,
                    cadence,
                    cadence,
                )
            },
            helper = stringResource(R.string.running_cadence_helper),
            tag = "running_cadence",
            modifier = Modifier.weight(1f),
        )
    }
}

@Composable
private fun MetricCard(
    label: String,
    value: String,
    description: String,
    helper: String,
    tag: String,
    modifier: Modifier = Modifier,
) {
    WiseCard(
        modifier = modifier,
        contentPadding = PaddingValues(WiseDimens.SpaceMd),
    ) {
        Text(text = label, style = MaterialTheme.typography.bodySmall)
        Text(
            text = value,
            style = WiseType.Hero,
            autoSize = TextAutoSize.StepBased(
                minFontSize = 24.sp,
                maxFontSize = 40.sp,
                stepSize = 2.sp,
            ),
            maxLines = 1,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceXs)
                .semantics { contentDescription = description }
                .testTag(tag),
        )
        Text(
            text = helper,
            style = MaterialTheme.typography.bodySmall,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
    }
}

@Composable
private fun StatusCard(
    state: RunningUiState,
    onGrantActivity: () -> Unit,
    onOpenNotificationSettings: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val context = LocalContext.current
    val sensorPresent = ActivityTrackingService.hasStepCounter(context)
    val activityGranted = ActivityTrackingService.hasActivityPermission(context)
    val notificationsAllowed = NotificationHelper.areTrackingNotificationsEnabled(context)
    val runState = state.snapshot.status != RunningSnapshotStatus.READY

    val title: Int
    val body: Int
    var showActivity = false
    var showNotificationSettings = false
    when {
        !sensorPresent -> {
            title = R.string.running_status_timer_only_title
            body = R.string.running_status_no_sensor_body
        }
        !activityGranted -> {
            title = R.string.running_status_timer_only_title
            body = R.string.running_status_activity_body
            showActivity = true
        }
        !notificationsAllowed -> {
            title = R.string.running_status_notifications_title
            body = R.string.running_status_notifications_body
            showNotificationSettings = true
        }
        runState && state.snapshot.foregroundTracking -> {
            title = R.string.running_status_background_on_title
            body = R.string.running_status_background_on_body
        }
        runState -> {
            title = R.string.running_status_background_off_title
            body = R.string.running_status_background_off_body
        }
        else -> {
            title = R.string.running_status_ready_title
            body = R.string.running_status_ready_body
        }
    }

    WiseCard(
        modifier = modifier
            .fillMaxWidth()
            .testTag("running_status_card"),
        contentPadding = PaddingValues(WiseDimens.SpaceLg),
    ) {
        Text(
            text = stringResource(title),
            style = MaterialTheme.typography.titleLarge,
            modifier = Modifier.testTag("running_status_title"),
        )
        Text(
            text = stringResource(body),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        if (showActivity) {
            WiseSecondaryButton(
                text = stringResource(R.string.running_grant_activity),
                onClick = onGrantActivity,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceMd)
                    .testTag("running_grant_activity"),
            )
        }
        if (showNotificationSettings) {
            WiseSecondaryButton(
                text = stringResource(R.string.running_open_notification_settings),
                onClick = onOpenNotificationSettings,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceMd)
                    .testTag("running_notification_settings"),
            )
        }
    }
}

@Composable
private fun RecoveryCard(
    enabled: Boolean,
    onResume: () -> Unit,
    onFinish: () -> Unit,
    onDiscard: () -> Unit,
    modifier: Modifier = Modifier,
) {
    WiseCard(
        modifier = modifier
            .fillMaxWidth()
            .testTag("running_recovery_card"),
        containerColor = WiseColors.CanvasSoft,
    ) {
        Text(
            text = stringResource(R.string.running_recovery_title),
            style = MaterialTheme.typography.titleLarge,
        )
        Text(
            text = stringResource(R.string.running_recovery_body),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceSm),
        )
        WisePrimaryButton(
            text = stringResource(R.string.running_resume),
            onClick = onResume,
            enabled = enabled,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("running_recovery_resume"),
        )
        WiseSecondaryButton(
            text = stringResource(R.string.running_recovery_finish),
            onClick = onFinish,
            enabled = enabled,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceSm)
                .testTag("running_recovery_finish"),
        )
        WiseDestructiveButton(
            text = stringResource(R.string.running_recovery_discard),
            onClick = onDiscard,
            enabled = enabled,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceSm)
                .testTag("running_recovery_discard"),
        )
    }
}

@Composable
private fun FinishingCard(modifier: Modifier = Modifier) {
    val reduceMotion = UiAnimations.isReduceMotion(LocalContext.current)
    WiseCard(
        modifier = modifier
            .fillMaxWidth()
            .testTag("running_finishing_card"),
        contentPadding = PaddingValues(WiseDimens.SpaceLg),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (!reduceMotion) {
                CircularProgressIndicator(
                    modifier = Modifier
                        .size(32.dp)
                        .testTag("running_finishing_progress"),
                    color = WiseColors.Ink,
                    strokeWidth = 3.dp,
                )
            }
            Text(
                text = stringResource(R.string.running_saving),
                style = WiseType.BodyStrong,
                modifier = Modifier.padding(start = WiseDimens.SpaceMd),
            )
        }
    }
}

@Composable
private fun SummaryCard(
    summary: io.github.praneetx.motionfit.viewmodels.RunningSummary,
    onDone: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val stepsText = if (summary.stepCount == null) {
        stringResource(R.string.running_stop_steps_unknown)
    } else {
        stringResource(R.string.running_stop_steps, FormatUtils.intText(summary.stepCount))
    }
    WiseCard(
        modifier = modifier
            .fillMaxWidth()
            .testTag("running_summary_card"),
        containerColor = WiseColors.PrimaryPale,
    ) {
        Text(
            text = stringResource(R.string.running_saved_title),
            style = MaterialTheme.typography.titleLarge,
        )
        Text(
            text = stringResource(
                R.string.running_saved_details,
                FormatUtils.clockText(summary.durationMs),
                stepsText,
            ),
            style = WiseType.BodyStrong,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceSm)
                .testTag("running_summary_details"),
        )
        Text(
            text = stringResource(R.string.running_saved_body),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceSm),
        )
        WisePrimaryButton(
            text = stringResource(R.string.running_done),
            onClick = onDone,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("running_summary_done"),
        )
    }
}

@Composable
private fun ErrorCard(
    error: io.github.praneetx.motionfit.viewmodels.RunningScreenError,
    onRetry: () -> Unit,
    modifier: Modifier = Modifier,
) {
    WiseCard(
        modifier = modifier
            .fillMaxWidth()
            .testTag("running_error_card"),
        contentPadding = PaddingValues(WiseDimens.SpaceLg),
    ) {
        Text(
            text = error.title,
            style = MaterialTheme.typography.titleLarge.copy(color = WiseColors.NegativeDeep),
            modifier = Modifier.testTag("running_error_title"),
        )
        Text(
            text = error.body,
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier
                .padding(top = WiseDimens.SpaceXs)
                .testTag("running_error_body"),
        )
        WiseSecondaryButton(
            text = stringResource(R.string.running_retry),
            onClick = onRetry,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceMd)
                .testTag("running_retry"),
        )
    }
}

@Composable
private fun WisePrimaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.Primary,
            contentColor = WiseColors.Ink,
            disabledContainerColor = WiseColors.Primary.copy(alpha = 0.4f),
            disabledContentColor = WiseColors.Ink.copy(alpha = 0.5f),
        ),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        Text(
            text = text,
            style = WiseType.Button,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
        )
    }
}

@Composable
private fun WiseSecondaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.CanvasSoft,
            contentColor = WiseColors.Ink,
        ),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        Text(
            text = text,
            style = WiseType.Button,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
        )
    }
}

@Composable
private fun WiseDestructiveButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.heightIn(min = WiseDimens.TouchMin),
        shape = RoundedCornerShape(WiseDimens.RadiusXl),
        colors = ButtonDefaults.buttonColors(
            containerColor = WiseColors.Canvas,
            contentColor = WiseColors.Negative,
            disabledContainerColor = WiseColors.Canvas,
            disabledContentColor = WiseColors.Negative.copy(alpha = 0.5f),
        ),
        border = BorderStroke(WiseDimens.Hairline, WiseColors.Negative),
        contentPadding = PaddingValues(
            horizontal = WiseDimens.SpaceXl,
            vertical = WiseDimens.SpaceMd,
        ),
    ) {
        Text(
            text = text,
            style = WiseType.Button.copy(color = WiseColors.Negative),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center,
        )
    }
}

private fun previewState(status: RunningSnapshotStatus): RunningUiState = RunningUiState(
    snapshot = RunningSnapshot(
        status = status,
        durationMs = if (status == RunningSnapshotStatus.READY) 0L else 754_000L,
        stepCount = if (status == RunningSnapshotStatus.READY) null else 1234,
        cadence = if (status == RunningSnapshotStatus.RUNNING) 164 else null,
        sensorAvailable = true,
        foregroundTracking = status == RunningSnapshotStatus.RUNNING,
        notificationsAllowed = true,
        startedAt = null,
    ),
    connected = true,
)

@Preview(widthDp = 360, heightDp = 900, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun RunningReadyPreview() {
    MotionfitTheme {
        RunningContent(
            state = previewState(RunningSnapshotStatus.READY),
            enabled = true,
            onClose = {},
            onStartRun = {},
            onTogglePauseResume = {},
            onStopRun = {},
            onRecoveryResume = {},
            onRecoveryFinish = {},
            onRecoveryDiscard = {},
            onSummaryDone = {},
            onRetry = {},
            onGrantActivity = {},
            onOpenNotificationSettings = {},
        )
    }
}

@Preview(widthDp = 360, heightDp = 900, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun RunningActivePreview() {
    MotionfitTheme {
        RunningContent(
            state = previewState(RunningSnapshotStatus.RUNNING),
            enabled = true,
            onClose = {},
            onStartRun = {},
            onTogglePauseResume = {},
            onStopRun = {},
            onRecoveryResume = {},
            onRecoveryFinish = {},
            onRecoveryDiscard = {},
            onSummaryDone = {},
            onRetry = {},
            onGrantActivity = {},
            onOpenNotificationSettings = {},
        )
    }
}
