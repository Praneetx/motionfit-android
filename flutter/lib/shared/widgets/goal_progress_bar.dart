import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import 'wise_motion.dart';

/// Rounded progress bar used for goal percentages. The filled width is clamped
/// to 100% even when the goal was exceeded; the printed percentage stays
/// truthful.
class GoalProgressBar extends StatelessWidget {
  const GoalProgressBar({
    super.key,
    required this.progress,
    this.color = WiseColors.accentCyan,
    this.trackColor = WiseColors.canvasSoft,
    this.height = WiseDimens.progressBarHeight,
    this.contentDescription,
  });

  /// Fraction in `0..1` (values outside the range are clamped).
  final double progress;
  final Color color;
  final Color trackColor;
  final double height;
  final String? contentDescription;

  @override
  Widget build(BuildContext context) {
    final target = progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0);
    final bar = SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: ColoredBox(
          color: trackColor,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: target),
              duration: WiseMotion.duration(context, WiseMotion.progressFill),
              curve: Curves.easeOut,
              builder: (BuildContext context, double value, Widget? child) {
                return FractionallySizedBox(
                  widthFactor: value,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    if (contentDescription == null) {
      return bar;
    }
    return Semantics(
      container: true,
      label: contentDescription,
      child: ExcludeSemantics(child: bar),
    );
  }
}
