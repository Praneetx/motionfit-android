import 'package:material_ui/material_ui.dart';

/// Glass-surface tokens for the Motionfit dark design system.
///
/// Glass is a restrained dark treatment: a cool translucent fill with a
/// hairline highlight and a soft ambient shadow, blurred over the dark
/// [WiseGlassBackdrop] aurora. Three presets cover standard cards, focal hero
/// panels and the floating navigation bar.
@immutable
class WiseGlassTokens extends ThemeExtension<WiseGlassTokens> {
  const WiseGlassTokens({
    this.surfaceTop = const Color(0xEB1C2633),
    this.surfaceBottom = const Color(0xE6111821),
    this.heroTop = const Color(0xF2253447),
    this.heroBottom = const Color(0xEB111925),
    this.navTop = const Color(0xF218212D),
    this.navBottom = const Color(0xEB0C121A),
    this.borderSurface = const Color(0x14FFFFFF),
    this.borderHero = const Color(0x24FFFFFF),
    this.navBorder = const Color(0x26FFFFFF),
    this.highlight = const Color(0x1FFFFFFF),
    this.shadow = const Color(0x4D000000),
    this.bloomIndigo = const Color(0x9E1D2E50),
    this.bloomTeal = const Color(0x6B12383A),
    this.bloomAmber = const Color(0x80352514),
    this.blur = 20,
    this.navBlur = 30,
    this.shadowBlur = 28,
    this.shadowOffsetY = 12,
  });

  static const WiseGlassTokens dark = WiseGlassTokens();

  static WiseGlassTokens of(BuildContext context) =>
      Theme.of(context).extension<WiseGlassTokens>() ?? dark;

  /// Translucent fill for standard surfaces.
  final Color surfaceTop;
  final Color surfaceBottom;

  /// Deeper, slightly brighter fill for focal hero panels.
  final Color heroTop;
  final Color heroBottom;

  /// Floating navigation glass.
  final Color navTop;
  final Color navBottom;

  /// Hairline borders.
  final Color borderSurface;
  final Color borderHero;
  final Color navBorder;

  /// Top-edge light catch that sells the glass thickness.
  final Color highlight;

  /// Ambient lift; wide and soft on the dark base.
  final Color shadow;

  /// Backdrop aurora blooms painted behind the glass surfaces.
  final Color bloomIndigo;
  final Color bloomTeal;
  final Color bloomAmber;

  final double blur;
  final double navBlur;
  final double shadowBlur;
  final double shadowOffsetY;

  @override
  WiseGlassTokens copyWith({
    Color? surfaceTop,
    Color? surfaceBottom,
    Color? heroTop,
    Color? heroBottom,
    Color? navTop,
    Color? navBottom,
    Color? borderSurface,
    Color? borderHero,
    Color? navBorder,
    Color? highlight,
    Color? shadow,
    Color? bloomIndigo,
    Color? bloomTeal,
    Color? bloomAmber,
    double? blur,
    double? navBlur,
    double? shadowBlur,
    double? shadowOffsetY,
  }) {
    return WiseGlassTokens(
      surfaceTop: surfaceTop ?? this.surfaceTop,
      surfaceBottom: surfaceBottom ?? this.surfaceBottom,
      heroTop: heroTop ?? this.heroTop,
      heroBottom: heroBottom ?? this.heroBottom,
      navTop: navTop ?? this.navTop,
      navBottom: navBottom ?? this.navBottom,
      borderSurface: borderSurface ?? this.borderSurface,
      borderHero: borderHero ?? this.borderHero,
      navBorder: navBorder ?? this.navBorder,
      highlight: highlight ?? this.highlight,
      shadow: shadow ?? this.shadow,
      bloomIndigo: bloomIndigo ?? this.bloomIndigo,
      bloomTeal: bloomTeal ?? this.bloomTeal,
      bloomAmber: bloomAmber ?? this.bloomAmber,
      blur: blur ?? this.blur,
      navBlur: navBlur ?? this.navBlur,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
    );
  }

  @override
  WiseGlassTokens lerp(ThemeExtension<WiseGlassTokens>? other, double t) {
    if (other is! WiseGlassTokens) {
      return this;
    }
    return WiseGlassTokens(
      surfaceTop: Color.lerp(surfaceTop, other.surfaceTop, t)!,
      surfaceBottom: Color.lerp(surfaceBottom, other.surfaceBottom, t)!,
      heroTop: Color.lerp(heroTop, other.heroTop, t)!,
      heroBottom: Color.lerp(heroBottom, other.heroBottom, t)!,
      navTop: Color.lerp(navTop, other.navTop, t)!,
      navBottom: Color.lerp(navBottom, other.navBottom, t)!,
      borderSurface: Color.lerp(borderSurface, other.borderSurface, t)!,
      borderHero: Color.lerp(borderHero, other.borderHero, t)!,
      navBorder: Color.lerp(navBorder, other.navBorder, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      bloomIndigo: Color.lerp(bloomIndigo, other.bloomIndigo, t)!,
      bloomTeal: Color.lerp(bloomTeal, other.bloomTeal, t)!,
      bloomAmber: Color.lerp(bloomAmber, other.bloomAmber, t)!,
      blur: blur + (other.blur - blur) * t,
      navBlur: navBlur + (other.navBlur - navBlur) * t,
      shadowBlur: shadowBlur + (other.shadowBlur - shadowBlur) * t,
      shadowOffsetY: shadowOffsetY + (other.shadowOffsetY - shadowOffsetY) * t,
    );
  }
}
