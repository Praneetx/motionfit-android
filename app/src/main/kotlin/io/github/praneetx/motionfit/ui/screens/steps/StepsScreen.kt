package io.github.praneetx.motionfit.ui.screens.steps

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.widget.Toast
import androidx.annotation.StringRes
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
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
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.logic.TrackingMode
import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.services.ActivityTrackingService
import io.github.praneetx.motionfit.services.NotificationHelper
import io.github.praneetx.motionfit.ui.components.StepHistoryRow
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WiseSecondaryButton
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils
import io.github.praneetx.motionfit.utils.ValidationUtils
import io.github.praneetx.motionfit.viewmodels.StepsViewModel

/**
 * Steps detail: one day's total, the service's effective tracking status and
 * the recent history. Manual corrections go through
 * [ActivityTrackingService.calibrate] so the live checkpoint cannot race the
 * user's total.
 */
@Composable
fun StepsRouteScreen(
    dateIso: String,
    onBack: () -> Unit,
    onManageTracking: () -> Unit,
    viewModel: StepsViewModel = hiltViewModel(),
) {
    val context = LocalContext.current.applicationContext
    val state by viewModel.state.collectAsStateWithLifecycle()
    var selectedDate by rememberSaveable {
        mutableStateOf(if (DateUtils.isValidIsoDate(dateIso)) dateIso else DateUtils.todayIso())
    }
    var statusToken by rememberSaveable { mutableStateOf(0) }
    var showDialog by rememberSaveable { mutableStateOf(false) }

    LaunchedEffect(selectedDate) {
        viewModel.load(selectedDate)
    }

    // Resumes re-read Room and ask the service for a fresh reading; the first
    // resume is the initial composition, already covered by the load above.
    val lifecycleOwner = LocalLifecycleOwner.current
    val latestDate by rememberUpdatedState(selectedDate)
    val skipFirstResume = remember { mutableStateOf(true) }
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME) {
                if (skipFirstResume.value) {
                    skipFirstResume.value = false
                } else {
                    ActivityTrackingService.refresh(context)
                    viewModel.load(latestDate)
                    statusToken++
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    DisposableEffect(context) {
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(receiverContext: Context?, intent: Intent?) {
                viewModel.load(latestDate)
                statusToken++
            }
        }
        val filter = IntentFilter().apply {
            addAction(ActivityTrackingService.ACTION_DAILY_STEPS_CHANGED)
            addAction(ActivityTrackingService.ACTION_TRACKING_STATUS_CHANGED)
        }
        ContextCompat.registerReceiver(
            context,
            receiver,
            filter,
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        onDispose { context.unregisterReceiver(receiver) }
    }

    val status = remember(statusToken, context) { resolveTrackingStatus(context) }
    val errorEmpty = stringResource(R.string.steps_error_empty)
    val errorNegative = stringResource(R.string.steps_error_negative)
    val errorTooLarge = stringResource(R.string.steps_error_too_large)
    val errorNotNumber = stringResource(R.string.steps_error_not_number)

    fun stepErrorMessage(error: ValidationUtils.ValidationError): String = when (error) {
        ValidationUtils.ValidationError.EMPTY -> errorEmpty
        ValidationUtils.ValidationError.NEGATIVE -> errorNegative
        ValidationUtils.ValidationError.TOO_LARGE -> errorTooLarge
        else -> errorNotNumber
    }

    StepsContent(
        selectedDate = selectedDate,
        steps = if (state.loading) 0 else state.selectedSteps,
        history = state.history,
        trackingStatus = status,
        onBack = onBack,
        onAddSteps = { showDialog = true },
        onManageTracking = onManageTracking,
        onSelectRecord = { record -> record.activityDate?.let { selectedDate = it } },
    )

    if (showDialog) {
        StepEntryDialog(
            initialSteps = state.selectedSteps,
            dateLabel = DateUtils.formatForDisplay(selectedDate),
            helperRes = if (state.autoStepsEnabled) {
                R.string.steps_dialog_helper_auto
            } else {
                R.string.steps_dialog_helper_manual
            },
            onDismiss = { showDialog = false },
            onSave = { raw ->
                val parsed = ValidationUtils.parseNonNegative(raw, ValidationUtils.MAX_STEPS)
                if (!parsed.isValid()) {
                    stepErrorMessage(parsed.error)
                } else {
                    val result = ActivityTrackingService.calibrate(
                        context,
                        selectedDate,
                        parsed.value,
                    )
                    if (result.isSuccess()) {
                        showDialog = false
                        Toast.makeText(context, R.string.steps_saved, Toast.LENGTH_SHORT).show()
                        viewModel.load(selectedDate)
                        statusToken++
                        null
                    } else {
                        Toast.makeText(
                            context,
                            R.string.steps_save_failed,
                            Toast.LENGTH_LONG,
                        ).show()
                        // Keep the dialog open so the value is not lost.
                        ""
                    }
                }
            },
        )
    }
}

private class TrackingStatusUi(
    @StringRes val labelRes: Int,
    @StringRes val detailRes: Int,
)

private fun resolveTrackingStatus(context: Context): TrackingStatusUi = when (
    ActivityTrackingService.getEffectiveStatus(context)
) {
    TrackingMode.ACTIVE -> TrackingStatusUi(
        R.string.tracking_status_active,
        R.string.steps_tracking_active_detail,
    )
    TrackingMode.APP_OPEN_ONLY -> TrackingStatusUi(
        R.string.tracking_status_app_open_only,
        if (NotificationHelper.areTrackingNotificationsEnabled(context)) {
            R.string.steps_tracking_app_open_fallback
        } else {
            R.string.steps_tracking_app_open_notifications
        },
    )
    TrackingMode.UNAVAILABLE -> TrackingStatusUi(
        R.string.tracking_status_unavailable,
        if (!ActivityTrackingService.hasStepCounter(context)) {
            R.string.steps_tracking_unavailable_sensor
        } else {
            R.string.steps_tracking_unavailable_permission
        },
    )
    else -> TrackingStatusUi(
        R.string.tracking_status_off,
        R.string.steps_tracking_off_detail,
    )
}

@Composable
private fun StepsContent(
    selectedDate: String,
    steps: Int,
    history: List<DailySteps>,
    trackingStatus: TrackingStatusUi,
    onBack: () -> Unit,
    onAddSteps: () -> Unit,
    onManageTracking: () -> Unit,
    onSelectRecord: (DailySteps) -> Unit,
    modifier: Modifier = Modifier,
) {
    val displayDate = DateUtils.formatForDisplay(selectedDate)
    val stepsText = FormatUtils.intText(steps)
    Column(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft)
            .statusBarsPadding()
            .verticalScroll(rememberScrollState())
            .navigationBarsPadding()
            .padding(
                start = WiseDimens.ScreenMargin,
                end = WiseDimens.ScreenMargin,
                top = WiseDimens.SpaceXl,
                bottom = WiseDimens.SpaceXxl,
            ),
    ) {
        StepHeader(
            addDescription = stringResource(R.string.dashboard_edit_steps_on_date, displayDate),
            onBack = onBack,
            onAddSteps = onAddSteps,
        )

        WiseCard(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceXl),
        ) {
            val dateDescription = stringResource(
                R.string.dashboard_date_description,
                displayDate,
            )
            Text(
                text = displayDate,
                style = WiseType.Secondary,
                modifier = Modifier
                    .semantics { contentDescription = dateDescription }
                    .testTag("steps_date"),
            )
            val valueDescription = stringResource(
                R.string.steps_selected_value_description,
                stepsText,
                displayDate,
            )
            Text(
                text = stepsText,
                style = WiseType.Hero,
                autoSize = TextAutoSize.StepBased(
                    minFontSize = 24.sp,
                    maxFontSize = 64.sp,
                    stepSize = 2.sp,
                ),
                maxLines = 1,
                overflow = TextOverflow.Clip,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXs)
                    .semantics { contentDescription = valueDescription }
                    .testTag("steps_value"),
            )
            Text(
                text = stringResource(R.string.steps_go_hint),
                style = WiseType.Caption,
                modifier = Modifier.padding(top = WiseDimens.SpaceSm),
            )
        }

        WiseCard(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("steps_tracking_card"),
        ) {
            Text(
                text = stringResource(R.string.steps_tracking_title),
                style = WiseType.SectionTitle,
            )
            val statusLabel = stringResource(trackingStatus.labelRes)
            val statusDescription = stringResource(
                R.string.tracking_status_description,
                statusLabel,
            )
            Text(
                text = statusLabel,
                style = WiseType.Metric,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceSm)
                    .semantics { contentDescription = statusDescription }
                    .testTag("steps_tracking_status"),
            )
            Text(
                text = stringResource(trackingStatus.detailRes),
                style = WiseType.Secondary,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXs)
                    .testTag("steps_tracking_detail"),
            )
            WiseSecondaryButton(
                text = stringResource(R.string.steps_tracking_manage),
                onClick = onManageTracking,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceLg)
                    .testTag("steps_manage_tracking"),
            )
        }

        WiseCard(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceLg)
                .testTag("steps_history_card"),
        ) {
            Text(
                text = stringResource(R.string.steps_history_title),
                style = WiseType.SectionTitle,
            )
            if (history.isEmpty()) {
                Text(
                    text = stringResource(R.string.steps_empty),
                    style = WiseType.Secondary,
                    modifier = Modifier
                        .padding(top = WiseDimens.SpaceSm)
                        .testTag("steps_history_empty"),
                )
            } else {
                Column(
                    modifier = Modifier
                        .padding(top = WiseDimens.SpaceSm)
                        .testTag("steps_history_list"),
                ) {
                    history.forEachIndexed { index, record ->
                        StepHistoryRow(
                            record = record,
                            onClick = { onSelectRecord(record) },
                        )
                        if (index != history.lastIndex) {
                            Box(
                                Modifier
                                    .fillMaxWidth()
                                    .height(WiseDimens.Hairline)
                                    .background(WiseColors.CanvasSoft),
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun StepHeader(
    addDescription: String,
    onBack: () -> Unit,
    onAddSteps: () -> Unit,
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconButton(
            onClick = onBack,
            modifier = Modifier.testTag("steps_back"),
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_arrow_back),
                contentDescription = stringResource(R.string.action_back),
                tint = WiseColors.Ink,
            )
        }
        Text(
            text = stringResource(R.string.title_steps),
            style = WiseType.ScreenTitle,
            modifier = Modifier
                .weight(1f)
                .padding(horizontal = WiseDimens.SpaceXs)
                .semantics { heading() },
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        IconButton(
            onClick = onAddSteps,
            modifier = Modifier.testTag("steps_add"),
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_add),
                contentDescription = addDescription,
                tint = WiseColors.Ink,
            )
        }
    }
}

/**
 * The same validation as the old dialog: the dialog only closes when the value
 * is accepted and the service write succeeds.
 */
@Composable
private fun StepEntryDialog(
    initialSteps: Int,
    dateLabel: String,
    @StringRes helperRes: Int,
    onDismiss: () -> Unit,
    onSave: (String) -> String?,
) {
    var input by remember { mutableStateOf(initialSteps.toString()) }
    var error by remember { mutableStateOf<String?>(null) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(stringResource(R.string.steps_dialog_title)) },
        text = {
            Column {
                Text(text = dateLabel, style = WiseType.SectionTitle)
                Text(
                    text = stringResource(helperRes),
                    style = WiseType.Secondary,
                    modifier = Modifier.padding(top = WiseDimens.SpaceXs),
                )
                OutlinedTextField(
                    value = input,
                    onValueChange = {
                        input = it
                        error = null
                    },
                    label = { Text(stringResource(R.string.steps_field_label)) },
                    singleLine = true,
                    isError = error != null,
                    supportingText = error?.let { message -> { Text(message) } },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    textStyle = WiseType.Body,
                    shape = RoundedCornerShape(WiseDimens.RadiusMd),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = WiseColors.Ink,
                        unfocusedBorderColor = WiseColors.Ink,
                        errorBorderColor = WiseColors.Negative,
                        focusedLabelColor = WiseColors.Mute,
                        unfocusedLabelColor = WiseColors.Mute,
                        focusedTextColor = WiseColors.Ink,
                        unfocusedTextColor = WiseColors.Ink,
                        cursorColor = WiseColors.Ink,
                        errorTextColor = WiseColors.Negative,
                    ),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = WiseDimens.SpaceLg)
                        .testTag("steps_dialog_input"),
                )
            }
        },
        confirmButton = {
            TextButton(
                onClick = {
                    val message = onSave(input)
                    if (message != null) {
                        error = message.ifEmpty { null }
                    }
                },
                modifier = Modifier.testTag("steps_dialog_save"),
            ) {
                Text(stringResource(R.string.action_save))
            }
        },
        dismissButton = {
            TextButton(
                onClick = onDismiss,
                modifier = Modifier.testTag("steps_dialog_cancel"),
            ) {
                Text(stringResource(R.string.action_cancel))
            }
        },
    )
}

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun StepsPreview() {
    MotionfitTheme {
        StepsContent(
            selectedDate = "2026-11-20",
            steps = 8234,
            history = listOf(
                DailySteps("2026-11-20", 8234, DailySteps.SOURCE_MANUAL),
                DailySteps("2026-11-19", 10421, DailySteps.SOURCE_SENSOR),
            ),
            trackingStatus = TrackingStatusUi(
                R.string.tracking_status_active,
                R.string.steps_tracking_active_detail,
            ),
            onBack = {},
            onAddSteps = {},
            onManageTracking = {},
            onSelectRecord = {},
        )
    }
}
