import 'package:material_ui/material_ui.dart';

import 'wise_colors.dart';
import 'wise_typography.dart';
import 'wise_tokens.dart';

/// Light-only Wise theme mirroring the native `MotionfitTheme`.
///
/// Dark mode is deliberately absent because docs/ui-design.md defines a single
/// light theme. Elevation is surface contrast, never a shadow.
ThemeData motionfitTheme() {
  const colorScheme = ColorScheme.light(
    primary: WiseColors.primary,
    onPrimary: WiseColors.onPrimary,
    primaryContainer: WiseColors.primaryPale,
    onPrimaryContainer: WiseColors.inkDeep,
    inversePrimary: WiseColors.primaryNeutral,
    secondary: WiseColors.ink,
    onSecondary: WiseColors.canvas,
    secondaryContainer: WiseColors.canvasSoft,
    onSecondaryContainer: WiseColors.ink,
    tertiary: WiseColors.accentCyan,
    onTertiary: WiseColors.canvas,
    tertiaryContainer: WiseColors.canvasSoft,
    onTertiaryContainer: WiseColors.ink,
    error: WiseColors.negative,
    onError: WiseColors.canvas,
    errorContainer: WiseColors.canvasSoft,
    onErrorContainer: WiseColors.negativeDeep,
    surface: WiseColors.canvas,
    onSurface: WiseColors.ink,
    onSurfaceVariant: WiseColors.body,
    surfaceContainerLowest: WiseColors.canvas,
    surfaceContainerLow: WiseColors.canvas,
    surfaceContainer: WiseColors.canvas,
    surfaceContainerHigh: WiseColors.canvas,
    surfaceContainerHighest: WiseColors.canvasSoft,
    outline: WiseColors.ink,
    outlineVariant: WiseColors.canvasSoft,
    scrim: WiseColors.black,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    fontFamily: wiseFontFamily,
    textTheme: WiseType.textTheme,
    scaffoldBackgroundColor: WiseColors.canvasSoft,
    canvasColor: WiseColors.canvasSoft,
    splashFactory: NoSplash.splashFactory,
    highlightColor: WiseColors.transparent,
    dividerColor: WiseColors.canvasSoft,
    extensions: const <ThemeExtension<dynamic>>[WiseTokens.light],
  );
}
