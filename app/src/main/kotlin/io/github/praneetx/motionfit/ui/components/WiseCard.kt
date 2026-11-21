package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens

/**
 * Elevation in this app is surface contrast, never a shadow: a white (or ink)
 * rounded card on the sage canvas.
 */
@Composable
fun WiseCard(
    modifier: Modifier = Modifier,
    containerColor: Color = WiseColors.Canvas,
    shape: RoundedCornerShape = RoundedCornerShape(WiseDimens.RadiusXl),
    contentPadding: PaddingValues = PaddingValues(WiseDimens.CardPadding),
    content: @Composable ColumnScope.() -> Unit,
) {
    Column(
        modifier = modifier
            .clip(shape)
            .background(containerColor)
            .padding(contentPadding),
        content = content,
    )
}

/**
 * A value-driven card: one label, one heavy figure and an optional caption.
 * The hero variant passes the ink container with lime values.
 */
@Composable
fun StatCard(
    label: String,
    value: String,
    modifier: Modifier = Modifier,
    caption: String? = null,
    containerColor: Color = WiseColors.Canvas,
    valueColor: Color = WiseColors.Ink,
    labelColor: Color = WiseColors.Mute,
) {
    WiseCard(modifier = modifier, containerColor = containerColor) {
        Text(
            text = label,
            style = MaterialTheme.typography.labelMedium.copy(color = labelColor),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        Spacer(Modifier.height(WiseDimens.SpaceSm))
        Text(text = value, style = MaterialTheme.typography.displaySmall, color = valueColor)
        if (caption != null) {
            Spacer(Modifier.height(WiseDimens.SpaceXs))
            Text(
                text = caption,
                style = MaterialTheme.typography.bodySmall,
                color = labelColor,
            )
        }
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun StatCardPreview() {
    MotionfitTheme {
        Column(Modifier.padding(WiseDimens.ScreenMargin)) {
            StatCard(label = "Workout time", value = "45 min", caption = "75% of 60 min goal")
            Spacer(Modifier.height(WiseDimens.SpaceMd))
            StatCard(
                label = "Steps today",
                value = "8,240",
                caption = "of 8,000 steps",
                containerColor = WiseColors.Ink,
                valueColor = WiseColors.Primary,
                labelColor = WiseColors.NavInactive,
            )
        }
    }
}
