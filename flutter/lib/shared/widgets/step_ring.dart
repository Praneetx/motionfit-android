import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import 'wise_motion.dart';

/// The steps ring. The ring itself is decorative to screen readers: only the
/// text passed as [child] carries semantics (value, percentage and goal).
///
/// The fill animates once per load (800ms, decelerate); reduced-motion users
/// see the final value immediately. A small bright marker sits at the arc tip.
class StepRing extends StatelessWidget {
  const StepRing({
    super.key,
    required this.progress,
    this.size = WiseDimens.ringSize,
    this.strokeWidth = WiseDimens.ringStroke,
    this.trackColor = WiseColors.accentTrack,
    this.progressColor = WiseColors.accent,
    this.child,
  });

  /// Fraction in `0..1`.
  final double progress;
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final target = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: target),
                  duration: WiseMotion.duration(context, WiseMotion.ringFill),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double value, Widget? _) {
                    return CustomPaint(
                      painter: _StepRingPainter(
                        progress: value,
                        strokeWidth: strokeWidth,
                        trackColor: trackColor,
                        progressColor: progressColor,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          if (child != null)
            Padding(
              padding: EdgeInsets.all(size * 0.2),
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
        ],
      ),
    );
  }
}

class _StepRingPainter extends CustomPainter {
  const _StepRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      final sweep = math.pi * 2 * progress;
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, progressPaint);
      if (progress < 0.999) {
        final angle = -math.pi / 2 + sweep;
        final radius = rect.width / 2;
        final center =
            rect.center +
            Offset(math.cos(angle) * radius, math.sin(angle) * radius);
        canvas.drawCircle(
          center,
          strokeWidth * 0.3,
          Paint()..color = Color.lerp(progressColor, WiseColors.white, 0.6)!,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StepRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
