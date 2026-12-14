import 'dart:ui' show Color;

/// Wise palette mirrored from the native `res/values/colors.xml`.
///
/// Light theme only: docs/ui-design.md defines a single light theme. The same
/// values are exposed through [WiseTokens] as a [ThemeExtension] so widgets can
/// read them from the active theme while tests can reference the constants.
class WiseColors {
  const WiseColors._();

  // Brand & accent
  static const Color primary = Color(0xFF9FE870);
  static const Color onPrimary = Color(0xFF0E0F0C);
  static const Color primaryActive = Color(0xFFCDFFAD);
  static const Color primaryNeutral = Color(0xFFC5EDAB);
  static const Color primaryPale = Color(0xFFE2F6D5);

  // Surface
  static const Color canvas = Color(0xFFFFFFFF);
  static const Color canvasSoft = Color(0xFFE8EBE6);

  // Text
  static const Color ink = Color(0xFF0E0F0C);
  static const Color inkDeep = Color(0xFF163300);
  static const Color body = Color(0xFF454745);
  static const Color mute = Color(0xFF5F615F);

  // Semantic
  static const Color positive = Color(0xFF2EAD4B);
  static const Color positiveDeep = Color(0xFF054D28);
  static const Color warning = Color(0xFFFFD11A);
  static const Color warningDeep = Color(0xFFB86700);
  static const Color warningContent = Color(0xFF4A3B1C);
  static const Color negative = Color(0xFFD03238);
  static const Color negativeDeep = Color(0xFFA72027);
  static const Color negativeDarkest = Color(0xFFA7000D);
  static const Color negativeBg = Color(0xFF320707);

  // Chart / data accents (never buttons or navigation)
  static const Color accentOrange = Color(0xFFB85F14);
  static const Color accentCyan = Color(0xFF0B7FA6);
  static const Color ringTrack = Color(0xFF5A7046);

  // Absolute neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  /// 70% white, used for inactive floating-nav icons and labels.
  static const Color navInactive = Color(0xB3FFFFFF);
}
