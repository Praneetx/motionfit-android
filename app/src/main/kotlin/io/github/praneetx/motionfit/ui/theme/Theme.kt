package io.github.praneetx.motionfit.ui.theme

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview

/**
 * Mirrors Theme.Motionfit in res/values/themes.xml: light-only, no dynamic
 * color, sage background, lime primary, ink outlines. Dark mode is deliberately
 * absent because docs/ui-design.md defines a single light theme.
 */
private val MotionfitColorScheme = lightColorScheme(
    primary = WiseColors.Primary,
    onPrimary = WiseColors.OnPrimary,
    primaryContainer = WiseColors.PrimaryPale,
    onPrimaryContainer = WiseColors.InkDeep,
    inversePrimary = WiseColors.PrimaryNeutral,

    secondary = WiseColors.Ink,
    onSecondary = WiseColors.Canvas,
    secondaryContainer = WiseColors.CanvasSoft,
    onSecondaryContainer = WiseColors.Ink,

    tertiary = WiseColors.AccentCyan,
    onTertiary = WiseColors.Canvas,
    tertiaryContainer = WiseColors.CanvasSoft,
    onTertiaryContainer = WiseColors.Ink,

    background = WiseColors.CanvasSoft,
    onBackground = WiseColors.Ink,
    surface = WiseColors.Canvas,
    onSurface = WiseColors.Ink,
    surfaceVariant = WiseColors.CanvasSoft,
    onSurfaceVariant = WiseColors.Body,
    surfaceTint = WiseColors.Primary,
    inverseSurface = WiseColors.Ink,
    inverseOnSurface = WiseColors.Canvas,

    error = WiseColors.Negative,
    onError = WiseColors.Canvas,
    errorContainer = WiseColors.CanvasSoft,
    onErrorContainer = WiseColors.NegativeDeep,

    outline = WiseColors.Ink,
    outlineVariant = WiseColors.CanvasSoft,
    scrim = WiseColors.Black,

    surfaceBright = WiseColors.Canvas,
    surfaceDim = WiseColors.CanvasSoft,
    surfaceContainerLowest = WiseColors.Canvas,
    surfaceContainerLow = WiseColors.Canvas,
    surfaceContainer = WiseColors.Canvas,
    surfaceContainerHigh = WiseColors.Canvas,
    surfaceContainerHighest = WiseColors.CanvasSoft,

    primaryFixed = WiseColors.PrimaryPale,
    primaryFixedDim = WiseColors.PrimaryNeutral,
    onPrimaryFixed = WiseColors.InkDeep,
    onPrimaryFixedVariant = WiseColors.InkDeep,
    secondaryFixed = WiseColors.CanvasSoft,
    secondaryFixedDim = WiseColors.CanvasSoft,
    onSecondaryFixed = WiseColors.Ink,
    onSecondaryFixedVariant = WiseColors.Body,
    tertiaryFixed = WiseColors.CanvasSoft,
    tertiaryFixedDim = WiseColors.CanvasSoft,
    onTertiaryFixed = WiseColors.Ink,
    onTertiaryFixedVariant = WiseColors.Body,
)

@Composable
fun MotionfitTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = MotionfitColorScheme,
        typography = MotionfitTypography,
        shapes = MotionfitShapes,
        content = content,
    )
}

@Preview(showBackground = true, backgroundColor = 0xFFE8EBE6, widthDp = 360, heightDp = 480)
@Composable
private fun MotionfitThemePreview() {
    MotionfitTheme {
        Surface(
            modifier = Modifier.fillMaxSize(),
            color = MaterialTheme.colorScheme.background,
        ) {
            Column(modifier = Modifier.padding(WiseDimens.ScreenMargin)) {
                Text("12,480", style = MaterialTheme.typography.displayLarge)
                Text("Steps today", style = MaterialTheme.typography.headlineMedium)
                Text("Body copy in Inter.", style = MaterialTheme.typography.bodyLarge)
                Text("Caption", style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}
