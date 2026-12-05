package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.selection.toggleable
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType

/** One labelled switch row; the whole row toggles so TalkBack reads label and state together. */
@Composable
fun WiseSwitchRow(
    label: String,
    checked: Boolean,
    onToggle: (Boolean) -> Unit,
    toggleTag: String,
    switchTag: String,
    modifier: Modifier = Modifier,
) {
    Row(
        modifier = modifier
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
