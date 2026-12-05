package io.github.praneetx.motionfit.ui.screens.workouts

import android.app.DatePickerDialog
import android.widget.Toast

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle

import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.ui.components.WiseCard
import io.github.praneetx.motionfit.ui.components.WiseDestructiveButton
import io.github.praneetx.motionfit.ui.components.WiseDropdownField
import io.github.praneetx.motionfit.ui.components.WisePrimaryButton
import io.github.praneetx.motionfit.ui.components.WiseTertiaryButton
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils
import io.github.praneetx.motionfit.utils.ValidationUtils
import io.github.praneetx.motionfit.viewmodels.WorkoutEditViewModel

import java.time.LocalDate
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter

private const val MAX_NOTES_LENGTH = 500
private const val MAX_DURATION_DIGITS = 4

/**
 * Add / edit / details for a single workout.
 *
 * The same screen handles "details": an existing record is shown in full with
 * its read-only Running values, so there is no separate screen to maintain.
 */
@Composable
fun WorkoutEditRouteScreen(
    workoutId: Long,
    dateIso: String,
    onDone: () -> Unit,
    viewModel: WorkoutEditViewModel = hiltViewModel(),
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val context = LocalContext.current

    var typeName by rememberSaveable { mutableStateOf(Workout.TYPES.first()) }
    var durationText by rememberSaveable { mutableStateOf("") }
    var notesText by rememberSaveable { mutableStateOf("") }
    var selectedDate by rememberSaveable {
        mutableStateOf(if (DateUtils.isValidIsoDate(dateIso)) dateIso else DateUtils.todayIso())
    }
    var populated by rememberSaveable { mutableStateOf(false) }
    var durationError by rememberSaveable { mutableStateOf(false) }
    var notesError by rememberSaveable { mutableStateOf(false) }
    var showDeleteConfirmation by remember { mutableStateOf(false) }
    var datePickerRequest by remember { mutableStateOf(0) }
    var missingHandled by remember { mutableStateOf(false) }

    val existing = state.workout

    LaunchedEffect(workoutId) {
        if (workoutId > 0L) {
            viewModel.load(workoutId)
        }
    }

    // The stored workout is written into the form exactly once.
    LaunchedEffect(existing?.id) {
        val loaded = existing ?: return@LaunchedEffect
        if (populated) {
            return@LaunchedEffect
        }
        populated = true
        typeName = loaded.workoutType ?: typeName
        durationText = loaded.durationMinutes.toString()
        notesText = loaded.notes.orEmpty()
        selectedDate = loaded.workoutDate ?: selectedDate
    }

    LaunchedEffect(state.missing) {
        if (state.missing && !missingHandled) {
            missingHandled = true
            Toast.makeText(context, R.string.workout_missing, Toast.LENGTH_LONG).show()
            onDone()
        }
    }

    LaunchedEffect(Unit) {
        viewModel.events.collect { result ->
            if (result.isSuccess()) {
                val saved = if (viewModel.state.value.workout != null) {
                    R.string.workout_updated
                } else {
                    R.string.workout_saved
                }
                Toast.makeText(context, saved, Toast.LENGTH_SHORT).show()
                onDone()
            } else {
                Toast.makeText(context, result.message, Toast.LENGTH_LONG).show()
            }
        }
    }

    // The platform date picker keeps the same dialog the old screen used.
    LaunchedEffect(datePickerRequest) {
        if (datePickerRequest <= 0) {
            return@LaunchedEffect
        }
        val current = DateUtils.parseIsoDate(selectedDate)
        DatePickerDialog(
            context,
            { _, year, month, dayOfMonth ->
                selectedDate = LocalDate.of(year, month + 1, dayOfMonth)
                    .format(DateUtils.ISO_DATE)
            },
            current.getYear(),
            current.getMonthValue() - 1,
            current.getDayOfMonth(),
        ).show()
    }

    fun save() {
        // An edit must never turn into an insert while the record is still loading.
        if (workoutId > 0L && existing == null) {
            return
        }
        if (!DateUtils.isValidIsoDate(selectedDate)) {
            Toast.makeText(context, R.string.workout_date_invalid, Toast.LENGTH_SHORT).show()
            return
        }
        val parsed = ValidationUtils.parsePositive(durationText, ValidationUtils.MAX_MINUTES)
        if (!parsed.isValid()) {
            durationError = true
            return
        }
        val notes = notesText.trim().takeIf { it.isNotEmpty() }
        if (notes != null && notes.length > MAX_NOTES_LENGTH) {
            notesError = true
            return
        }

        val workout = Workout(typeName, selectedDate, parsed.value, notes)
        if (existing != null && existing.durationSeconds != null) {
            // Keep the exact recorded values while the whole-minute field is
            // unchanged. A real minute edit becomes the new exact duration.
            workout.durationSeconds = if (parsed.value == existing.durationMinutes) {
                existing.durationSeconds
            } else {
                parsed.value * 60
            }
            workout.stepCount = existing.stepCount
        }
        if (existing != null) {
            workout.id = existing.id
        }
        viewModel.save(workout)
    }

    val metaCaption = existing?.let { workout ->
        val created = formatTimestamp(workout.createdAt)
        val updated = formatTimestamp(workout.updatedAt)
        when {
            created == null -> null
            updated != null && updated != created -> stringResource(
                R.string.workout_added,
                created,
            ) + "   " + stringResource(R.string.workout_updated_at, updated)
            else -> stringResource(R.string.workout_added, created)
        }
    }

    WorkoutEditContent(
        title = if (existing != null) {
            stringResource(R.string.title_edit_workout)
        } else {
            stringResource(R.string.title_add_workout)
        },
        metaCaption = metaCaption,
        recordedDuration = existing?.durationSeconds?.let {
            FormatUtils.clockText(it * 1000L)
        },
        recordedSteps = existing?.stepCount?.let { FormatUtils.intText(it) },
        selectedType = typeName,
        onTypeChange = { typeName = it },
        selectedDate = selectedDate,
        onPickDate = { datePickerRequest++ },
        durationText = durationText,
        onDurationChange = {
            durationError = false
            durationText = it.filter { character -> character.isDigit() }
                .take(MAX_DURATION_DIGITS)
        },
        durationError = durationError,
        notesText = notesText,
        onNotesChange = {
            notesError = false
            notesText = it.take(MAX_NOTES_LENGTH)
        },
        notesError = notesError,
        showDelete = existing != null,
        onDelete = { showDeleteConfirmation = true },
        onSave = { save() },
        onBack = onDone,
    )

    if (showDeleteConfirmation) {
        AlertDialog(
            onDismissRequest = { showDeleteConfirmation = false },
            title = { Text(stringResource(R.string.workout_delete_title)) },
            text = { Text(stringResource(R.string.workout_delete_message)) },
            confirmButton = {
                TextButton(
                    onClick = {
                        showDeleteConfirmation = false
                        val id = existing?.id ?: return@TextButton
                        viewModel.delete(id)
                    },
                    modifier = Modifier.testTag("workout_edit_delete_confirm"),
                ) {
                    Text(
                        text = stringResource(R.string.action_delete),
                        color = WiseColors.NegativeDeep,
                    )
                }
            },
            dismissButton = {
                TextButton(
                    onClick = { showDeleteConfirmation = false },
                    modifier = Modifier.testTag("workout_edit_delete_cancel"),
                ) {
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

/** Formats a stored `YYYY-MM-DDTHH:mm:ss` timestamp for display. */
private fun formatTimestamp(iso: String?): String? {
    if (iso.isNullOrBlank()) {
        return null
    }
    return try {
        LocalDateTime.parse(iso, DateUtils.TIMESTAMP)
            .format(DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm"))
    } catch (runtime: RuntimeException) {
        iso
    }
}

@Composable
fun WorkoutEditContent(
    title: String,
    metaCaption: String?,
    recordedDuration: String?,
    recordedSteps: String?,
    selectedType: String,
    onTypeChange: (String) -> Unit,
    selectedDate: String,
    onPickDate: () -> Unit,
    durationText: String,
    onDurationChange: (String) -> Unit,
    durationError: Boolean,
    notesText: String,
    onNotesChange: (String) -> Unit,
    notesError: Boolean,
    showDelete: Boolean,
    onDelete: () -> Unit,
    onSave: () -> Unit,
    onBack: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxSize()
            .background(WiseColors.CanvasSoft),
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f)
                .statusBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceXl,
                    bottom = WiseDimens.SpaceXl,
                ),
        ) {
            EditorHeader(title = title, onBack = onBack)

            if (metaCaption != null) {
                Text(
                    text = metaCaption,
                    style = WiseType.Caption,
                    modifier = Modifier
                        .padding(top = WiseDimens.SpaceSm)
                        .testTag("workout_edit_meta"),
                )
            }

            if (recordedDuration != null) {
                RecordedRunCard(
                    duration = recordedDuration,
                    steps = recordedSteps,
                    modifier = Modifier.padding(top = WiseDimens.SpaceLg),
                )
            }

            WiseDropdownField(
                label = stringResource(R.string.workout_type_label),
                value = selectedType,
                options = Workout.TYPES.toList(),
                onSelect = onTypeChange,
                modifier = Modifier
                    .padding(top = WiseDimens.SpaceXl)
                    .testTag("workout_edit_type"),
            )

            Text(
                text = stringResource(R.string.label_date),
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.padding(top = WiseDimens.SpaceLg),
            )
            WiseTertiaryButton(
                text = DateUtils.formatForDisplay(selectedDate),
                onClick = onPickDate,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceSm)
                    .testTag("workout_edit_date"),
            )

            OutlinedTextField(
                value = durationText,
                onValueChange = onDurationChange,
                label = { Text(stringResource(R.string.workout_duration_label)) },
                singleLine = true,
                isError = durationError,
                supportingText = if (durationError) {
                    { Text(stringResource(R.string.workout_duration_required)) }
                } else {
                    null
                },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                textStyle = WiseType.Body,
                shape = RoundedCornerShape(WiseDimens.RadiusMd),
                colors = wiseFieldColors(),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceLg)
                    .testTag("workout_edit_duration"),
            )

            OutlinedTextField(
                value = notesText,
                onValueChange = onNotesChange,
                label = { Text(stringResource(R.string.workout_notes_field)) },
                isError = notesError,
                supportingText = if (notesError) {
                    { Text(stringResource(R.string.workout_notes_too_long)) }
                } else {
                    null
                },
                minLines = 3,
                maxLines = 6,
                textStyle = WiseType.Body,
                shape = RoundedCornerShape(WiseDimens.RadiusMd),
                colors = wiseFieldColors(),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceLg)
                    .testTag("workout_edit_notes"),
            )

            if (showDelete) {
                WiseDestructiveButton(
                    text = stringResource(R.string.workout_delete_workout),
                    onClick = onDelete,
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = WiseDimens.SpaceXl)
                        .testTag("workout_edit_delete"),
                )
            }
        }

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(
                    start = WiseDimens.ScreenMargin,
                    end = WiseDimens.ScreenMargin,
                    top = WiseDimens.SpaceMd,
                    bottom = WiseDimens.SpaceLg,
                ),
        ) {
            WisePrimaryButton(
                text = stringResource(R.string.workout_btn_save),
                onClick = onSave,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("workout_edit_save"),
            )
        }
    }
}

@Composable
private fun EditorHeader(title: String, onBack: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconButton(
            onClick = onBack,
            modifier = Modifier.testTag("workout_edit_back"),
        ) {
            Icon(
                painter = painterResource(R.drawable.ic_arrow_back),
                contentDescription = stringResource(R.string.action_back),
                tint = WiseColors.Ink,
            )
        }
        Text(
            text = title,
            style = WiseType.ScreenTitle,
            modifier = Modifier
                .weight(1f)
                .padding(start = WiseDimens.SpaceXs)
                .semantics { heading() },
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
    }
}

@Composable
private fun RecordedRunCard(
    duration: String,
    steps: String?,
    modifier: Modifier = Modifier,
) {
    val stepsText = if (steps == null) {
        stringResource(R.string.workout_recorded_steps_unavailable)
    } else {
        steps
    }
    WiseCard(
        modifier = modifier
            .fillMaxWidth()
            .testTag("workout_edit_recorded_card"),
        containerColor = WiseColors.PrimaryPale,
    ) {
        Text(
            text = stringResource(R.string.workout_running_metrics_title),
            style = MaterialTheme.typography.titleLarge,
        )
        Text(
            text = stringResource(R.string.workout_running_metrics_caption),
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(top = WiseDimens.SpaceXs),
        )
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceMd),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = stringResource(R.string.workout_recorded_duration_label),
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.weight(1f),
            )
            Text(
                text = duration,
                style = WiseType.Metric,
                modifier = Modifier.testTag("workout_edit_recorded_duration"),
            )
        }
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = WiseDimens.SpaceSm),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = stringResource(R.string.workout_recorded_steps_label),
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.weight(1f),
            )
            Text(
                text = stepsText,
                style = WiseType.Metric,
                modifier = Modifier.testTag("workout_edit_recorded_steps"),
            )
        }
    }
}

@Composable
private fun wiseFieldColors() = OutlinedTextFieldDefaults.colors(
    focusedBorderColor = WiseColors.Ink,
    unfocusedBorderColor = WiseColors.Ink,
    errorBorderColor = WiseColors.Negative,
    focusedLabelColor = WiseColors.Mute,
    unfocusedLabelColor = WiseColors.Mute,
    focusedTextColor = WiseColors.Ink,
    unfocusedTextColor = WiseColors.Ink,
    cursorColor = WiseColors.Ink,
    errorTextColor = WiseColors.Negative,
)

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun WorkoutEditNewPreview() {
    MotionfitTheme {
        WorkoutEditContent(
            title = "Add Workout",
            metaCaption = null,
            recordedDuration = null,
            recordedSteps = null,
            selectedType = "Running",
            onTypeChange = {},
            selectedDate = "2026-11-20",
            onPickDate = {},
            durationText = "",
            onDurationChange = {},
            durationError = false,
            notesText = "",
            onNotesChange = {},
            notesError = false,
            showDelete = false,
            onDelete = {},
            onSave = {},
            onBack = {},
        )
    }
}

@Preview(widthDp = 360, heightDp = 820, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun WorkoutEditDetailsPreview() {
    MotionfitTheme {
        WorkoutEditContent(
            title = "Edit Workout",
            metaCaption = "Added 20 Nov 2026, 10:05",
            recordedDuration = "32:25",
            recordedSteps = "4,321",
            selectedType = "Running",
            onTypeChange = {},
            selectedDate = "2026-11-20",
            onPickDate = {},
            durationText = "32",
            onDurationChange = {},
            durationError = false,
            notesText = "Evening run",
            onNotesChange = {},
            notesError = false,
            showDelete = true,
            onDelete = {},
            onSave = {},
            onBack = {},
        )
    }
}
