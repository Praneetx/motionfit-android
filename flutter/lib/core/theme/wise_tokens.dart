import 'package:material_ui/material_ui.dart';

import 'wise_colors.dart';
import 'wise_dimens.dart';

/// Motionfit design tokens as a [ThemeExtension].
///
/// Values mirror [WiseColors] so screens can read them from
/// `Theme.of(context).extension<WiseTokens>()` (or [WiseTokens.of]).
@immutable
class WiseTokens extends ThemeExtension<WiseTokens> {
  const WiseTokens({
    this.bg = WiseColors.bg,
    this.surface = WiseColors.surface,
    this.surfaceRaised = WiseColors.surfaceRaised,
    this.surfaceTop = WiseColors.surfaceTop,
    this.heroSurface = WiseColors.heroSurface,
    this.hairline = WiseColors.hairline,
    this.textPrimary = WiseColors.textPrimary,
    this.textSecondary = WiseColors.textSecondary,
    this.textMuted = WiseColors.textMuted,
    this.accent = WiseColors.accent,
    this.onAccent = WiseColors.onAccent,
    this.accentStrong = WiseColors.accentStrong,
    this.accentSoft = WiseColors.accentSoft,
    this.accentTrack = WiseColors.accentTrack,
    this.accentMuted = WiseColors.accentMuted,
    this.minutes = WiseColors.minutes,
    this.count = WiseColors.count,
    this.positive = WiseColors.positive,
    this.positiveSoft = WiseColors.positiveSoft,
    this.warning = WiseColors.warning,
    this.negative = WiseColors.negative,
    this.negativeSoft = WiseColors.negativeSoft,
  });

  static const WiseTokens dark = WiseTokens();

  final Color bg;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceTop;
  final Color heroSurface;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color accentStrong;
  final Color accentSoft;
  final Color accentTrack;
  final Color accentMuted;
  final Color minutes;
  final Color count;
  final Color positive;
  final Color positiveSoft;
  final Color warning;
  final Color negative;
  final Color negativeSoft;

  static WiseTokens of(BuildContext context) =>
      Theme.of(context).extension<WiseTokens>() ?? dark;

  static const double spaceXxs = WiseDimens.spaceXxs;
  static const double spaceXs = WiseDimens.spaceXs;
  static const double spaceSm = WiseDimens.spaceSm;
  static const double spaceMd = WiseDimens.spaceMd;
  static const double spaceLg = WiseDimens.spaceLg;
  static const double spaceXl = WiseDimens.spaceXl;
  static const double spaceXxl = WiseDimens.spaceXxl;
  static const double spaceXxxl = WiseDimens.spaceXxxl;

  @override
  WiseTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceTop,
    Color? heroSurface,
    Color? hairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? onAccent,
    Color? accentStrong,
    Color? accentSoft,
    Color? accentTrack,
    Color? accentMuted,
    Color? minutes,
    Color? count,
    Color? positive,
    Color? positiveSoft,
    Color? warning,
    Color? negative,
    Color? negativeSoft,
  }) {
    return WiseTokens(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceTop: surfaceTop ?? this.surfaceTop,
      heroSurface: heroSurface ?? this.heroSurface,
      hairline: hairline ?? this.hairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentStrong: accentStrong ?? this.accentStrong,
      accentSoft: accentSoft ?? this.accentSoft,
      accentTrack: accentTrack ?? this.accentTrack,
      accentMuted: accentMuted ?? this.accentMuted,
      minutes: minutes ?? this.minutes,
      count: count ?? this.count,
      positive: positive ?? this.positive,
      positiveSoft: positiveSoft ?? this.positiveSoft,
      warning: warning ?? this.warning,
      negative: negative ?? this.negative,
      negativeSoft: negativeSoft ?? this.negativeSoft,
    );
  }

  @override
  WiseTokens lerp(ThemeExtension<WiseTokens>? other, double t) {
    if (other is! WiseTokens) {
      return this;
    }
    return WiseTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceTop: Color.lerp(surfaceTop, other.surfaceTop, t)!,
      heroSurface: Color.lerp(heroSurface, other.heroSurface, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentTrack: Color.lerp(accentTrack, other.accentTrack, t)!,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t)!,
      minutes: Color.lerp(minutes, other.minutes, t)!,
      count: Color.lerp(count, other.count, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveSoft: Color.lerp(positiveSoft, other.positiveSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeSoft: Color.lerp(negativeSoft, other.negativeSoft, t)!,
    );
  }
}
