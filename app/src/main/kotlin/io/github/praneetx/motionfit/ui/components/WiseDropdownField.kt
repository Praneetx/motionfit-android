package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import io.github.praneetx.motionfit.R
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import io.github.praneetx.motionfit.ui.theme.WiseType

/**
 * A text-input shaped dropdown: the Wise input field with a caption on top and
 * the selected value below it. Replaces the platform spinner while keeping the
 * same look and touch target.
 */
@Composable
fun WiseDropdownField(
    label: String,
    value: String,
    options: List<String>,
    onSelect: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    var expanded by remember { mutableStateOf(false) }

    Box(modifier = modifier) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(WiseDimens.RadiusMd))
                .background(WiseColors.Canvas)
                .border(
                    width = WiseDimens.Hairline,
                    color = WiseColors.Ink,
                    shape = RoundedCornerShape(WiseDimens.RadiusMd),
                )
                .heightIn(min = WiseDimens.TouchMin)
                .clickable { expanded = true }
                .padding(horizontal = WiseDimens.SpaceLg, vertical = WiseDimens.SpaceSm),
        ) {
            Text(text = label, style = WiseType.Caption)
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    text = value,
                    style = WiseType.BodyStrong,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f),
                )
                Icon(
                    painter = painterResource(R.drawable.ic_chevron_right),
                    contentDescription = null,
                    tint = WiseColors.Ink,
                    modifier = Modifier
                        .size(WiseDimens.NavIcon)
                        .rotate(90f),
                )
            }
        }

        DropdownMenu(
            expanded = expanded,
            onDismissRequest = { expanded = false },
        ) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(text = option, style = WiseType.Body) },
                    onClick = {
                        expanded = false
                        onSelect(option)
                    },
                )
            }
        }
    }
}
