package io.github.praneetx.motionfit.ui.components

import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens

/**
 * The steps ring. It is decorative to TalkBack: the text inside carries the
 * value, percentage and goal, exactly like the XML `StepsRingView`.
 *
 * The fill animates once per load; Compose honours the system animator duration
 * scale, so reduce-motion users see the final value immediately.
 *
 * @param progress fraction in `0..1` (already clamped by the caller)
 */
@Composable
fun StepRing(
    progress: Float,
    modifier: Modifier = Modifier,
    size: Dp = WiseDimens.RingSize,
    strokeWidth: Dp = WiseDimens.RingStroke,
    trackColor: Color = WiseColors.RingTrack,
    progressColor: Color = WiseColors.Primary,
    content: @Composable BoxScope.() -> Unit = {},
) {
    val target = progress.coerceIn(0f, 1f)
    val animated by animateFloatAsState(
        targetValue = target,
        animationSpec = tween(durationMillis = 800, easing = LinearOutSlowInEasing),
        label = "step-ring",
    )

    Box(
        modifier = modifier.size(size),
        contentAlignment = Alignment.Center,
    ) {
        Canvas(Modifier.fillMaxSize()) {
            val stroke = strokeWidth.toPx()
            val inset = stroke / 2f
            val arcSize = Size(
                width = this.size.width - stroke,
                height = this.size.height - stroke,
            )
            drawArc(
                color = trackColor,
                startAngle = -90f,
                sweepAngle = 360f,
                useCenter = false,
                topLeft = Offset(inset, inset),
                size = arcSize,
                style = Stroke(width = stroke, cap = StrokeCap.Round),
            )
            if (animated > 0f) {
                drawArc(
                    color = progressColor,
                    startAngle = -90f,
                    sweepAngle = animated * 360f,
                    useCenter = false,
                    topLeft = Offset(inset, inset),
                    size = arcSize,
                    style = Stroke(width = stroke, cap = StrokeCap.Round),
                )
            }
        }
        content()
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFF0E0F0C)
@Composable
private fun StepRingPreview() {
    MotionfitTheme {
        Column(Modifier.padding(WiseDimens.SpaceXl)) {
            StepRing(progress = 0.68f) {
                Text(
                    text = "8,240",
                    style = MaterialTheme.typography.displayLarge,
                    color = WiseColors.Primary,
                )
            }
        }
    }
}
