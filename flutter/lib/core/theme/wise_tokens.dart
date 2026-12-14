import 'package:material_ui/material_ui.dart';

import 'wise_colors.dart';
import 'wise_dimens.dart';

/// Wise design tokens as a [ThemeExtension].
///
/// Values mirror the native `colors.xml` / `WiseColors` palette so screens read
/// them from `Theme.of(context).extension<WiseTokens>()` (or [WiseTokens.of]).
@immutable
class WiseTokens extends ThemeExtension<WiseTokens> {
  const WiseTokens({
    this.primary = WiseColors.primary,
    this.onPrimary = WiseColors.onPrimary,
    this.primaryActive = WiseColors.primaryActive,
    this.primaryNeutral = WiseColors.primaryNeutral,
    this.primaryPale = WiseColors.primaryPale,
    this.canvas = WiseColors.canvas,
    this.canvasSoft = WiseColors.canvasSoft,
    this.ink = WiseColors.ink,
    this.inkDeep = WiseColors.inkDeep,
    this.body = WiseColors.body,
    this.mute = WiseColors.mute,
    this.positive = WiseColors.positive,
    this.positiveDeep = WiseColors.positiveDeep,
    this.warning = WiseColors.warning,
    this.warningDeep = WiseColors.warningDeep,
    this.warningContent = WiseColors.warningContent,
    this.negative = WiseColors.negative,
    this.negativeDeep = WiseColors.negativeDeep,
    this.negativeDarkest = WiseColors.negativeDarkest,
    this.negativeBg = WiseColors.negativeBg,
    this.accentOrange = WiseColors.accentOrange,
    this.accentCyan = WiseColors.accentCyan,
    this.ringTrack = WiseColors.ringTrack,
    this.navInactive = WiseColors.navInactive,
  });

  static const WiseTokens light = WiseTokens();

  final Color primary;
  final Color onPrimary;
  final Color primaryActive;
  final Color primaryNeutral;
  final Color primaryPale;
  final Color canvas;
  final Color canvasSoft;
  final Color ink;
  final Color inkDeep;
  final Color body;
  final Color mute;
  final Color positive;
  final Color positiveDeep;
  final Color warning;
  final Color warningDeep;
  final Color warningContent;
  final Color negative;
  final Color negativeDeep;
  final Color negativeDarkest;
  final Color negativeBg;
  final Color accentOrange;
  final Color accentCyan;
  final Color ringTrack;
  final Color navInactive;

  static WiseTokens of(BuildContext context) =>
      Theme.of(context).extension<WiseTokens>() ?? light;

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
    Color? primary,
    Color? onPrimary,
    Color? primaryActive,
    Color? primaryNeutral,
    Color? primaryPale,
    Color? canvas,
    Color? canvasSoft,
    Color? ink,
    Color? inkDeep,
    Color? body,
    Color? mute,
    Color? positive,
    Color? positiveDeep,
    Color? warning,
    Color? warningDeep,
    Color? warningContent,
    Color? negative,
    Color? negativeDeep,
    Color? negativeDarkest,
    Color? negativeBg,
    Color? accentOrange,
    Color? accentCyan,
    Color? ringTrack,
    Color? navInactive,
  }) {
    return WiseTokens(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryActive: primaryActive ?? this.primaryActive,
      primaryNeutral: primaryNeutral ?? this.primaryNeutral,
      primaryPale: primaryPale ?? this.primaryPale,
      canvas: canvas ?? this.canvas,
      canvasSoft: canvasSoft ?? this.canvasSoft,
      ink: ink ?? this.ink,
      inkDeep: inkDeep ?? this.inkDeep,
      body: body ?? this.body,
      mute: mute ?? this.mute,
      positive: positive ?? this.positive,
      positiveDeep: positiveDeep ?? this.positiveDeep,
      warning: warning ?? this.warning,
      warningDeep: warningDeep ?? this.warningDeep,
      warningContent: warningContent ?? this.warningContent,
      negative: negative ?? this.negative,
      negativeDeep: negativeDeep ?? this.negativeDeep,
      negativeDarkest: negativeDarkest ?? this.negativeDarkest,
      negativeBg: negativeBg ?? this.negativeBg,
      accentOrange: accentOrange ?? this.accentOrange,
      accentCyan: accentCyan ?? this.accentCyan,
      ringTrack: ringTrack ?? this.ringTrack,
      navInactive: navInactive ?? this.navInactive,
    );
  }

  @override
  WiseTokens lerp(ThemeExtension<WiseTokens>? other, double t) {
    if (other is! WiseTokens) {
      return this;
    }
    return WiseTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryActive: Color.lerp(primaryActive, other.primaryActive, t)!,
      primaryNeutral: Color.lerp(primaryNeutral, other.primaryNeutral, t)!,
      primaryPale: Color.lerp(primaryPale, other.primaryPale, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasSoft: Color.lerp(canvasSoft, other.canvasSoft, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkDeep: Color.lerp(inkDeep, other.inkDeep, t)!,
      body: Color.lerp(body, other.body, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveDeep: Color.lerp(positiveDeep, other.positiveDeep, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningDeep: Color.lerp(warningDeep, other.warningDeep, t)!,
      warningContent: Color.lerp(warningContent, other.warningContent, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeDeep: Color.lerp(negativeDeep, other.negativeDeep, t)!,
      negativeDarkest: Color.lerp(negativeDarkest, other.negativeDarkest, t)!,
      negativeBg: Color.lerp(negativeBg, other.negativeBg, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      accentCyan: Color.lerp(accentCyan, other.accentCyan, t)!,
      ringTrack: Color.lerp(ringTrack, other.ringTrack, t)!,
      navInactive: Color.lerp(navInactive, other.navInactive, t)!,
    );
  }
}
