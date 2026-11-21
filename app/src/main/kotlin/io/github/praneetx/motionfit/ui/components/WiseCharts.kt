package io.github.praneetx.motionfit.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import io.github.praneetx.motionfit.ui.theme.MotionfitTheme
import io.github.praneetx.motionfit.ui.theme.WiseColors
import io.github.praneetx.motionfit.ui.theme.WiseDimens
import kotlin.math.min

/**
 * Lightweight bar chart drawn with Canvas (no chart dependency). The dashed
 * goal line uses a data accent; `highlightIndex` keeps today's bar at full
 * strength while the rest dim. Labels sit under the plot so they stay real text
 * for accessibility instead of painted glyphs.
 */
@Composable
fun WiseBarChart(
    values: List<Float>,
    modifier: Modifier = Modifier,
    labels: List<String> = emptyList(),
    goalValue: Float = 0f,
    highlightIndex: Int = -1,
    barColor: Color = WiseColors.Primary,
    dimmedBarColor: Color = barColor.copy(alpha = 0.45f),
    goalLineColor: Color = WiseColors.PrimaryActive,
    labelColor: Color = WiseColors.Mute,
    chartHeight: Dp = WiseDimens.ChartHeight,
    contentDescription: String? = null,
) {
    ChartColumn(
        labels = labels,
        labelColor = labelColor,
        contentDescription = contentDescription,
        modifier = modifier,
    ) {
        Canvas(Modifier.fillMaxWidth().height(chartHeight)) {
            if (values.isEmpty()) {
                return@Canvas
            }
            val maxValue = maxOf(values.maxOrNull() ?: 0f, goalValue, 1f)
            val slot = size.width / values.size
            val barWidth = slot * 0.55f
            values.forEachIndexed { index, value ->
                val barHeight = (value / maxValue) * size.height
                val left = index * slot + (slot - barWidth) / 2f
                val radius = min(barWidth / 2f, barHeight / 2f)
                val color = if (highlightIndex >= 0 && index != highlightIndex) {
                    dimmedBarColor
                } else {
                    barColor
                }
                drawRoundRect(
                    color = color,
                    topLeft = Offset(left, size.height - barHeight),
                    size = Size(barWidth, barHeight),
                    cornerRadius = CornerRadius(radius, radius),
                )
            }
            if (goalValue > 0f) {
                val goalY = size.height - (goalValue / maxValue) * size.height
                drawLine(
                    color = goalLineColor,
                    start = Offset(0f, goalY),
                    end = Offset(size.width, goalY),
                    strokeWidth = 1.5.dp.toPx(),
                    pathEffect = PathEffect.dashPathEffect(floatArrayOf(10f, 8f)),
                )
            }
        }
    }
}

/**
 * Lightweight line chart for a single series. Used for trend cards; values are
 * scaled against their own maximum (and an optional goal).
 */
@Composable
fun WiseLineChart(
    values: List<Float>,
    modifier: Modifier = Modifier,
    labels: List<String> = emptyList(),
    goalValue: Float = 0f,
    lineColor: Color = WiseColors.AccentCyan,
    goalLineColor: Color = WiseColors.PrimaryActive,
    labelColor: Color = WiseColors.Mute,
    chartHeight: Dp = WiseDimens.ChartHeightSmall,
    contentDescription: String? = null,
) {
    ChartColumn(
        labels = labels,
        labelColor = labelColor,
        contentDescription = contentDescription,
        modifier = modifier,
    ) {
        Canvas(Modifier.fillMaxWidth().height(chartHeight)) {
            if (values.isEmpty()) {
                return@Canvas
            }
            val maxValue = maxOf(values.maxOrNull() ?: 0f, goalValue, 1f)
            val stepX = if (values.size == 1) 0f else size.width / (values.size - 1)
            val points = values.mapIndexed { index, value ->
                Offset(
                    x = if (values.size == 1) size.width / 2f else index * stepX,
                    y = size.height - (value / maxValue) * size.height,
                )
            }
            if (points.size > 1) {
                val path = Path().apply {
                    moveTo(points.first().x, points.first().y)
                    points.drop(1).forEach { lineTo(it.x, it.y) }
                }
                drawPath(
                    path = path,
                    color = lineColor,
                    style = Stroke(
                        width = 2.dp.toPx(),
                        cap = StrokeCap.Round,
                        join = StrokeJoin.Round,
                    ),
                )
            }
            val dotRadius = 3.dp.toPx()
            points.forEach { drawCircle(lineColor, dotRadius, it) }
            if (goalValue > 0f) {
                val goalY = size.height - (goalValue / maxValue) * size.height
                drawLine(
                    color = goalLineColor,
                    start = Offset(0f, goalY),
                    end = Offset(size.width, goalY),
                    strokeWidth = 1.5.dp.toPx(),
                    pathEffect = PathEffect.dashPathEffect(floatArrayOf(10f, 8f)),
                )
            }
        }
    }
}

@Composable
private fun ChartColumn(
    labels: List<String>,
    labelColor: Color,
    contentDescription: String?,
    modifier: Modifier,
    plot: @Composable () -> Unit,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .then(
                if (contentDescription != null) {
                    Modifier.semantics(mergeDescendants = true) {
                        this.contentDescription = contentDescription
                    }
                } else {
                    Modifier
                }
            ),
    ) {
        plot()
        if (labels.isNotEmpty()) {
            Row(
                Modifier
                    .fillMaxWidth()
                    .padding(top = WiseDimens.SpaceXs),
            ) {
                labels.forEach { label ->
                    Text(
                        text = label,
                        modifier = Modifier.weight(1f),
                        style = MaterialTheme.typography.bodySmall,
                        color = labelColor,
                        textAlign = TextAlign.Center,
                        maxLines = 1,
                    )
                }
            }
        }
    }
}

@Preview(widthDp = 360, showBackground = true, backgroundColor = 0xFF0E0F0C)
@Composable
private fun WiseChartsPreview() {
    MotionfitTheme {
        Column(Modifier.padding(WiseDimens.SpaceXl)) {
            WiseBarChart(
                values = listOf(4200f, 7800f, 3100f, 9600f, 5400f, 8200f, 6100f),
                labels = listOf("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"),
                goalValue = 8000f,
                highlightIndex = 5,
            )
        }
    }
}
