import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_glass_tokens.dart';

/// Which part of the glass family a surface belongs to.
enum GlassTone { surface, hero, nav }

/// A static, low-cost atmospheric canvas for the glass surfaces.
///
/// It paints the deep base plus a few very soft indigo/amber/teal radial
/// blooms. Frosted panels need something gentle behind them to pick up light,
/// and the blooms stay dark enough to keep text contrast high.
///
/// The painting is static (no animation), so it is reduced-motion friendly and
/// costs one cached layer per screen.
class WiseGlassBackdrop extends StatelessWidget {
  const WiseGlassBackdrop({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final tokens = WiseGlassTokens.of(context);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _WiseGlassBackdropPainter(
                indigo: tokens.bloomIndigo,
                teal: tokens.bloomTeal,
                amber: tokens.bloomAmber,
              ),
            ),
          ),
        ),
        ?child,
      ],
    );
  }
}

class _WiseGlassBackdropPainter extends CustomPainter {
  const _WiseGlassBackdropPainter({
    required this.indigo,
    required this.teal,
    required this.amber,
  });

  final Color indigo;
  final Color teal;
  final Color amber;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = WiseColors.bg);

    _bloom(
      canvas,
      size,
      const Alignment(-0.95, -1.05),
      size.width * 1.0,
      indigo,
    );
    _bloom(
      canvas,
      size,
      const Alignment(1.1, -0.75),
      size.width * 0.72,
      WiseColors.accent.withValues(alpha: 0.12),
    );
    _bloom(
      canvas,
      size,
      const Alignment(1.05, 0.95),
      size.width * 0.85,
      teal,
    );
    _bloom(
      canvas,
      size,
      const Alignment(-1.1, 0.85),
      size.width * 0.8,
      amber,
    );
  }

  void _bloom(
    Canvas canvas,
    Size size,
    Alignment alignment,
    double radius,
    Color color,
  ) {
    final center = alignment.alongSize(size);
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _WiseGlassBackdropPainter oldDelegate) =>
      oldDelegate.indigo != indigo ||
      oldDelegate.teal != teal ||
      oldDelegate.amber != amber;
}

/// A reusable frosted surface: translucent fill, backdrop blur, hairline
/// border/highlight and a restrained ambient shadow.
///
/// The blur is clipped to the rounded shape, so it never bleeds outside the
/// card. Content, semantics and touch behaviour are entirely the caller's.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.tone = GlassTone.surface,
    this.borderRadius = WiseDimens.radiusXl,
    this.padding = EdgeInsets.zero,
    this.showShadow = true,
  });

  final Widget child;
  final GlassTone tone;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final tokens = WiseGlassTokens.of(context);
    final radius = BorderRadius.circular(borderRadius);

    final (
      Color top,
      Color bottom,
      Color border,
      Color highlight,
      double blur,
    ) = switch (tone) {
      GlassTone.surface => (
        tokens.surfaceTop,
        tokens.surfaceBottom,
        tokens.borderSurface,
        tokens.highlight,
        tokens.blur,
      ),
      GlassTone.hero => (
        tokens.heroTop,
        tokens.heroBottom,
        tokens.borderHero,
        tokens.highlight,
        tokens.blur,
      ),
      GlassTone.nav => (
        tokens.navTop,
        tokens.navBottom,
        tokens.navBorder,
        tokens.highlight,
        tokens.navBlur,
      ),
    };

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: tokens.shadow,
                  blurRadius: tokens.shadowBlur,
                  offset: Offset(0, tokens.shadowOffsetY),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[top, bottom],
                    ),
                    border: Border.all(
                      color: border,
                      width: WiseDimens.hairline,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: borderRadius,
                right: borderRadius,
                child: IgnorePointer(
                  child: Container(height: 1, color: highlight),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// A [GlassSurface] with the standard card padding and radius.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.tone = GlassTone.surface,
    this.padding = const EdgeInsets.all(WiseDimens.cardPadding),
    this.borderRadius = WiseDimens.radiusXl,
    this.showShadow = true,
  });

  final Widget child;
  final GlassTone tone;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      tone: tone,
      borderRadius: borderRadius,
      padding: padding,
      showShadow: showShadow,
      child: child,
    );
  }
}
