package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.models.Workout
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils

/**
 * One workout row. Running records show the exact clock duration and recorded
 * steps; manual records keep whole-minute metadata. The row itself opens the
 * editor; deleting is a separate 48dp action.
 */
@Composable
fun WorkoutRow(
    workout: Workout,
    modifier: Modifier = Modifier,
    onClick: () -> Unit = {},
    onDelete: (() -> Unit)? = null,
) {
    val displayDate = DateUtils.formatForDisplay(workout.workoutDate)
    val exactSeconds = workout.durationSeconds
    val meta = when {
        exactSeconds != null && workout.stepCount != null -> stringResource(
            R.string.workout_row_meta_running,
            displayDate,
            FormatUtils.clockText(exactSeconds * 1000L),
            FormatUtils.intText(workout.stepCount ?: 0),
        )
        exactSeconds != null -> stringResource(
            R.string.workout_row_meta_running_no_steps,
            displayDate,
            FormatUtils.clockText(exactSeconds * 1000L),
        )
        else -> stringResource(
            R.string.workout_row_meta,
            displayDate,
            stringResource(R.string.workout_duration_value, workout.durationMinutes),
        )
    }
    val note = workout.notes?.takeIf { it.isNotBlank() }

    Row(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(WiseDimens.RadiusXl))
            .background(WiseColors.Canvas)
            .clickable(onClick = onClick)
            .padding(
                start = WiseDimens.SpaceLg,
                end = if (onDelete != null) WiseDimens.SpaceXs else WiseDimens.SpaceLg,
                top = WiseDimens.SpaceMd,
                bottom = WiseDimens.SpaceMd,
            )
            .heightIn(min = WiseDimens.RowHeight),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(WiseDimens.SpaceSm),
    ) {
        Column(Modifier.weight(1f)) {
            Text(
                text = workout.workoutType.orEmpty(),
                style = MaterialTheme.typography.titleMedium,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = meta,
                style = MaterialTheme.typography.bodySmall,
                color = WiseColors.Body,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            if (note != null) {
                Text(
                    text = note,
                    style = MaterialTheme.typography.bodySmall,
                    color = WiseColors.Mute,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }
        if (onDelete != null) {
            val description = stringResource(
                R.string.workout_delete_action_description,
                workout.workoutType.orEmpty(),
                displayDate,
            )
            TextButton(
                onClick = onDelete,
                modifier = Modifier
                    .heightIn(min = WiseDimens.TouchMin)
                    .semantics { contentDescription = description },
                contentPadding = PaddingValues(horizontal = WiseDimens.SpaceMd),
            ) {
                Text(
                    text = stringResource(R.string.action_delete),
                    style = MaterialTheme.typography.labelMedium.copy(color = WiseColors.Negative),
                )
            }
        }
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun WorkoutRowPreview() {
    MotionfitTheme {
        Column(
            Modifier.padding(WiseDimens.ScreenMargin),
            verticalArrangement = Arrangement.spacedBy(WiseDimens.SpaceSm),
        ) {
            val run = Workout("Running", "2026-11-20", 32, null).apply {
                durationSeconds = 1945
                stepCount = 4321
            }
            val manual = Workout("Yoga", "2026-11-19", 45, "Evening flow")
            WorkoutRow(workout = run, onDelete = {})
            WorkoutRow(workout = manual)
        }
    }
}
