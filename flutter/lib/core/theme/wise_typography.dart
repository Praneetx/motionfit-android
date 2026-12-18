import 'package:material_ui/material_ui.dart';

import 'wise_colors.dart';

/// Bundled Inter family (400, 600, 900). No runtime font download: the app
/// stays fully offline.
const String wiseFontFamily = 'Inter';

const List<FontFeature> _tabularFigures = <FontFeature>[
  FontFeature.tabularFigures(),
];

/// Motionfit text roles built on Inter 400 / 600 / 900.
class WiseType {
  const WiseType._();

  static const TextStyle hero = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 68,
    letterSpacing: -68 * 0.03,
    height: 1.0,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle metricHero = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 64,
    letterSpacing: -64 * 0.03,
    height: 1.0,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle timer = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 38,
    letterSpacing: -38 * 0.03,
    height: 1.0,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 34,
    letterSpacing: -34 * 0.025,
    height: 1.1,
    color: WiseColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    letterSpacing: -20 * 0.012,
    color: WiseColors.textPrimary,
  );

  static const TextStyle sectionTitleCompact = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    letterSpacing: -18 * 0.012,
    color: WiseColors.textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: WiseColors.textPrimary,
  );

  static const TextStyle ringPercent = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 18,
    letterSpacing: -0.2,
    height: 1.0,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle overline = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    letterSpacing: 0.8,
    color: WiseColors.textSecondary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 1.35,
    color: WiseColors.textSecondary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 1.3,
    color: WiseColors.textPrimary,
  );

  static const TextStyle secondary = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.35,
    color: WiseColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    letterSpacing: 0.2,
    color: WiseColors.textMuted,
  );

  static const TextStyle metric = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle metricLarge = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 30,
    letterSpacing: -0.6,
    height: 1.05,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle statMetric = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 34,
    letterSpacing: -0.6,
    height: 1.05,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle metricCompact = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 28,
    letterSpacing: -0.56,
    height: 1.05,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle metricSmall = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 24,
    letterSpacing: -0.48,
    height: 1.05,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  static const TextStyle unit = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 13,
    color: WiseColors.textMuted,
  );

  static const TextStyle label = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 14,
    color: WiseColors.textPrimary,
  );

  static const TextStyle pillLabel = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: WiseColors.textPrimary,
  );

  static const TextStyle button = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    letterSpacing: 0.1,
    color: WiseColors.onAccent,
  );

  static const TextStyle navLabel = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 11,
    letterSpacing: 0.1,
    color: WiseColors.textSecondary,
  );

  static const TextStyle bareNumberInput = TextStyle(
    fontFamily: wiseFontFamily,
    fontWeight: FontWeight.w900,
    fontSize: 32,
    letterSpacing: -0.6,
    color: WiseColors.textPrimary,
    fontFeatures: _tabularFigures,
  );

  /// Material text theme slots mapped onto the Motionfit roles.
  static TextTheme get textTheme => TextTheme(
    displayLarge: hero,
    displayMedium: hero.copyWith(fontSize: 44, letterSpacing: -1.2),
    displaySmall: screenTitle,
    headlineLarge: screenTitle,
    headlineMedium: sectionTitle,
    headlineSmall: sectionTitleCompact,
    titleLarge: sectionTitle,
    titleMedium: bodyStrong.copyWith(fontSize: 17),
    titleSmall: cardTitle,
    bodyLarge: body,
    bodyMedium: secondary,
    bodySmall: caption,
    labelLarge: button,
    labelMedium: label,
    labelSmall: caption.copyWith(fontWeight: FontWeight.w600),
  );
}
