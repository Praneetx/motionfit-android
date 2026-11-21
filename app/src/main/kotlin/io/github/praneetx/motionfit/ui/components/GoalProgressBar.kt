package io.github.praneetx.motionfit.ui.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens

/**
 * Rounded progress bar used for goal percentages. The width is clamped to 100%
 * even when the goal was exceeded; the printed percentage stays truthful.
 *
 * @param progress fraction in `0..1`
 */
@Composable
fun GoalProgressBar(
    progress: Float,
    modifier: Modifier = Modifier,
    color: Color = WiseColors.AccentCyan,
    trackColor: Color = WiseColors.CanvasSoft,
    height: Dp = WiseDimens.ProgressBarHeight,
    contentDescription: String? = null,
) {
    val target = progress.coerceIn(0f, 1f)
    val animated by animateFloatAsState(
        targetValue = target,
        animationSpec = tween(durationMillis = 600),
        label = "goal-progress",
    )

    val barShape = RoundedCornerShape(percent = 50)
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(height)
            .clip(barShape)
            .background(trackColor)
            .then(
                if (contentDescription != null) {
                    Modifier.semantics { this.contentDescription = contentDescription }
                } else {
                    Modifier
                }
            ),
    ) {
        Box(
            Modifier
                .fillMaxHeight()
                .fillMaxWidth(animated)
                .clip(barShape)
                .background(color),
        )
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFFE8EBE6)
@Composable
private fun GoalProgressBarPreview() {
    MotionfitTheme {
        Column(Modifier.padding(WiseDimens.ScreenMargin)) {
            GoalProgressBar(progress = 0.72f)
            Box(Modifier.height(12.dp))
            GoalProgressBar(progress = 1f, color = WiseColors.AccentOrange)
        }
    }
}
