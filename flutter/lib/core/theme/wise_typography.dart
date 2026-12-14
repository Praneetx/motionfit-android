import 'package:material_ui/material_ui.dart';

import 'wise_colors.dart';

/// Bundled Inter family (400, 600, 900). No runtime font download: the app
/// stays fully offline.
const String wiseFontFamily = 'Inter';

const List<FontFeature> _tabularFigures = <FontFeature>[
  FontFeature.tabularFigures(),
];

/// Wise text roles mirrored from the native `WiseType`.
class WiseType {
  const WiseType._();

  static const TextStyle hero = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 64,
    letterSpacing: -64 * 0.02,
    color: WiseColors.ink,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 32,
    letterSpacing: -32 * 0.02,
    color: WiseColors.ink,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    letterSpacing: -24 * 0.01,
    color: WiseColors.ink,
  );

  static const TextStyle appBarTitle = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: WiseColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: WiseColors.body,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: WiseColors.ink,
  );

  static const TextStyle secondary = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: WiseColors.body,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: WiseColors.mute,
  );

  static const TextStyle metric = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: WiseColors.ink,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle metricLarge = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 24,
    color: WiseColors.ink,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle label = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 14,
    color: WiseColors.ink,
  );

  static const TextStyle button = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: WiseColors.onPrimary,
  );

  static const TextStyle navLabel = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: WiseColors.onPrimary,
  );

  static const TextStyle bareNumberInput = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 28,
    color: WiseColors.ink,
    fontFeatures: _tabularFigures,
  );

  /// Material text theme slots mapped onto the Wise roles.
  static TextTheme get textTheme => TextTheme(
    displayLarge: hero,
    displayMedium: hero.copyWith(fontSize: 40),
    displaySmall: screenTitle,
    headlineLarge: screenTitle,
    headlineMedium: sectionTitle,
    headlineSmall: sectionTitle.copyWith(fontSize: 22),
    titleLarge: sectionTitle,
    titleMedium: bodyStrong.copyWith(fontSize: 18),
    titleSmall: appBarTitle,
    bodyLarge: body,
    bodyMedium: secondary,
    bodySmall: caption,
    labelLarge: button,
    labelMedium: label,
    labelSmall: label.copyWith(fontSize: 12),
  );
}
