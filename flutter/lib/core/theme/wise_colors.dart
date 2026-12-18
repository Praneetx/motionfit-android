import 'dart:ui' show Color;

/// Motionfit dark palette.
///
/// A deep blue-charcoal base with one warm amber accent for progress and
/// primary actions, plus three restrained category hues (coral for workout
/// minutes, periwinkle for workout count, mint for positive status).
/// The same values are exposed through [WiseTokens] as a [ThemeExtension] so
/// widgets can read them from the active theme while tests reference the
/// constants.
class WiseColors {
  const WiseColors._();

  // Base surfaces
  static const Color bg = Color(0xFF0A0E13);
  static const Color surface = Color(0xFF131A22);
  static const Color surfaceRaised = Color(0xFF1A232E);
  static const Color surfaceTop = Color(0xFF232F3D);
  static const Color heroSurface = Color(0xFF182230);
  static const Color hairline = Color(0xFF2A3644);

  // Text tiers
  static const Color textPrimary = Color(0xFFF3F6FA);
  static const Color textSecondary = Color(0xFFA9B4C4);
  static const Color textMuted = Color(0xFF8795A8);

  // Accent — amber for steps progress and primary actions
  static const Color accent = Color(0xFFFFB454);
  static const Color onAccent = Color(0xFF1A1206);
  static const Color accentStrong = Color(0xFFFFD08A);
  static const Color accentSoft = Color(0xFF3B2B15);
  static const Color accentTrack = Color(0xFF8A6B3C);
  static const Color accentMuted = Color(0x80FFB454);

  // Data / semantic accents
  static const Color minutes = Color(0xFFFF7F6E);
  static const Color count = Color(0xFF93A9FF);
  static const Color positive = Color(0xFF3ED8B5);
  static const Color positiveSoft = Color(0xFF12332E);
  static const Color warning = Color(0xFFFFD166);
  static const Color negative = Color(0xFFFF6B81);
  static const Color negativeSoft = Color(0xFF3A1A22);

  // Absolute neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
}
