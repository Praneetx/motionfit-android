package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.models.DailySteps
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType
import io.github.praneetx.motionfit.utils.DateUtils
import io.github.praneetx.motionfit.utils.FormatUtils

/** One day's step total with a readable source label; shared by Progress and Steps. */
@Composable
fun StepHistoryRow(
    record: DailySteps,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    testTag: String = "steps_history_row",
) {
    val date = DateUtils.formatForDisplay(record.activityDate)
    val source = stringResource(stepSourceLabel(record.source))
    val steps = FormatUtils.intText(record.steps)
    val description = stringResource(
        R.string.steps_history_row_description,
        date,
        source,
        steps,
    )

    Row(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = WiseDimens.RowHeight)
            .clickable(role = Role.Button, onClick = onClick)
            .semantics { contentDescription = description }
            .testTag(testTag)
            .padding(vertical = WiseDimens.SpaceMd),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            Text(text = date, style = WiseType.BodyStrong)
            Text(
                text = source,
                style = MaterialTheme.typography.bodySmall,
                modifier = Modifier.padding(top = WiseDimens.SpaceXxs),
            )
        }
        Text(text = steps, style = WiseType.MetricLarge)
    }
}

@Composable
fun stepSourceLabel(source: String?): Int = when (source) {
    DailySteps.SOURCE_SENSOR -> R.string.steps_source_sensor
    DailySteps.SOURCE_SENSOR_ADJUSTED -> R.string.steps_source_adjusted
    else -> R.string.steps_source_manual
}
