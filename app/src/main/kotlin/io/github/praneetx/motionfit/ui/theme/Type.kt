package io.github.praneetx.motionfit.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp
import io.github.praneetx.motionfit.R

/**
 * Inter is bundled under res/font, so the app stays fully offline.
 * Text.Wise in res/values/styles.xml defines the roles.
 */
val Inter = FontFamily(
    Font(R.font.inter_regular, FontWeight.Normal),
    Font(R.font.inter_semibold, FontWeight.SemiBold),
    Font(R.font.inter_black, FontWeight.Black),
)

object WiseType {
    val Hero = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Black,
        fontSize = 64.sp,
        letterSpacing = (-0.02).em,
        color = WiseColors.Ink,
        fontFeatureSettings = "tnum",
    )

    val ScreenTitle = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Black,
        fontSize = 32.sp,
        letterSpacing = (-0.02).em,
        color = WiseColors.Ink,
    )

    val SectionTitle = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 24.sp,
        letterSpacing = (-0.01).em,
        color = WiseColors.Ink,
    )

    val AppBarTitle = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        color = WiseColors.Ink,
    )

    val Body = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Normal,
        fontSize = 16.sp,
        color = WiseColors.Body,
    )

    val BodyStrong = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        color = WiseColors.Ink,
    )

    val Secondary = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Normal,
        fontSize = 14.sp,
        color = WiseColors.Body,
    )

    val Caption = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Normal,
        fontSize = 12.sp,
        color = WiseColors.Mute,
    )

    val Metric = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        color = WiseColors.Ink,
        fontFeatureSettings = "tnum",
    )

    val MetricLarge = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Black,
        fontSize = 24.sp,
        color = WiseColors.Ink,
        fontFeatureSettings = "tnum",
    )

    val Label = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 14.sp,
        color = WiseColors.Ink,
    )

    val Button = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        color = WiseColors.OnPrimary,
    )

    // Auto-size from 12sp down to 11sp is handled where the nav is built.
    val NavLabel = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.SemiBold,
        fontSize = 12.sp,
        color = WiseColors.OnPrimary,
    )

    val BareNumberInput = TextStyle(
        fontFamily = Inter,
        fontWeight = FontWeight.Black,
        fontSize = 28.sp,
        color = WiseColors.Ink,
        fontFeatureSettings = "tnum",
    )
}

/** Material 3 slots mapped onto the Wise roles. */
val MotionfitTypography = Typography(
    displayLarge = WiseType.Hero,
    displayMedium = WiseType.Hero.copy(fontSize = 40.sp),
    displaySmall = WiseType.ScreenTitle,
    headlineLarge = WiseType.ScreenTitle,
    headlineMedium = WiseType.SectionTitle,
    headlineSmall = WiseType.SectionTitle.copy(fontSize = 22.sp),
    titleLarge = WiseType.SectionTitle,
    titleMedium = WiseType.BodyStrong.copy(fontSize = 18.sp),
    titleSmall = WiseType.AppBarTitle,
    bodyLarge = WiseType.Body,
    bodyMedium = WiseType.Secondary,
    bodySmall = WiseType.Caption,
    labelLarge = WiseType.Button,
    labelMedium = WiseType.Label.copy(color = WiseColors.Ink),
    labelSmall = WiseType.Label.copy(fontSize = 12.sp),
)
