import 'package:material_ui/material_ui.dart';

import 'wise_colors.dart';
import 'wise_dimens.dart';
import 'wise_glass_tokens.dart';
import 'wise_tokens.dart';
import 'wise_typography.dart';

/// Motionfit dark theme.
///
/// A single dark theme: deep blue-charcoal base, soft tonal surfaces and a
/// warm amber accent. Elevation is surface tone, never a hard shadow; focus
/// rings and pickers inherit the dark [ColorScheme].
ThemeData motionfitTheme() {
  const colorScheme = ColorScheme.dark(
    primary: WiseColors.accent,
    onPrimary: WiseColors.onAccent,
    primaryContainer: WiseColors.accentSoft,
    onPrimaryContainer: WiseColors.accent,
    inversePrimary: WiseColors.accentStrong,
    secondary: WiseColors.count,
    onSecondary: WiseColors.bg,
    secondaryContainer: WiseColors.surfaceRaised,
    onSecondaryContainer: WiseColors.textPrimary,
    tertiary: WiseColors.minutes,
    onTertiary: WiseColors.bg,
    tertiaryContainer: WiseColors.surfaceRaised,
    onTertiaryContainer: WiseColors.textPrimary,
    error: WiseColors.negative,
    onError: WiseColors.bg,
    errorContainer: WiseColors.negativeSoft,
    onErrorContainer: WiseColors.negative,
    surface: WiseColors.surface,
    onSurface: WiseColors.textPrimary,
    onSurfaceVariant: WiseColors.textSecondary,
    surfaceContainerLowest: WiseColors.bg,
    surfaceContainerLow: WiseColors.surface,
    surfaceContainer: WiseColors.surface,
    surfaceContainerHigh: WiseColors.surfaceRaised,
    surfaceContainerHighest: WiseColors.surfaceTop,
    outline: WiseColors.hairline,
    outlineVariant: WiseColors.hairline,
    scrim: WiseColors.black,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    fontFamily: wiseFontFamily,
    textTheme: WiseType.textTheme,
    scaffoldBackgroundColor: WiseColors.bg,
    canvasColor: WiseColors.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: WiseColors.transparent,
    dividerColor: WiseColors.hairline,
    iconTheme: const IconThemeData(color: WiseColors.textSecondary),
    dialogTheme: DialogThemeData(
      backgroundColor: WiseColors.surfaceRaised,
      surfaceTintColor: WiseColors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WiseDimens.radiusXl),
      ),
      titleTextStyle: WiseType.sectionTitle,
      contentTextStyle: WiseType.secondary,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: WiseColors.accent,
      selectionColor: WiseColors.accent.withValues(alpha: 0.3),
      selectionHandleColor: WiseColors.accent,
    ),
    extensions: const <ThemeExtension<dynamic>>[
      WiseTokens.dark,
      WiseGlassTokens.dark,
    ],
  );
}
