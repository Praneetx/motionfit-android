package io.github.praneetx.motionfit.ui.theme

import androidx.compose.ui.graphics.Color

/**
 * Compose mirror of res/values/colors.xml. The XML file stays the source of
 * truth until the last screen moves off XML.
 */
object WiseColors {
    // Brand & accent
    val Primary = Color(0xFF9FE870)
    val OnPrimary = Color(0xFF0E0F0C)
    val PrimaryActive = Color(0xFFCDFFAD)
    val PrimaryNeutral = Color(0xFFC5EDAB)
    val PrimaryPale = Color(0xFFE2F6D5)

    // Surface
    val Canvas = Color(0xFFFFFFFF)
    val CanvasSoft = Color(0xFFE8EBE6)

    // Text
    val Ink = Color(0xFF0E0F0C)
    val InkDeep = Color(0xFF163300)
    val Body = Color(0xFF454745)
    val Mute = Color(0xFF5F615F)

    // Semantic
    val Positive = Color(0xFF2EAD4B)
    val PositiveDeep = Color(0xFF054D28)
    val Warning = Color(0xFFFFD11A)
    val WarningDeep = Color(0xFFB86700)
    val WarningContent = Color(0xFF4A3B1C)
    val Negative = Color(0xFFD03238)
    val NegativeDeep = Color(0xFFA72027)
    val NegativeDarkest = Color(0xFFA7000D)
    val NegativeBg = Color(0xFF320707)

    // Chart / data accents (never buttons or navigation)
    val AccentOrange = Color(0xFFB85F14)
    val AccentCyan = Color(0xFF0B7FA6)
    val RingTrack = Color(0xFF5A7046)

    // Absolute neutrals
    val White = Color(0xFFFFFFFF)
    val Black = Color(0xFF000000)
    val Transparent = Color(0x00000000)

    // 70% white, used for inactive floating-nav icons and labels.
    val NavInactive = Color(0xB3FFFFFF)
}
