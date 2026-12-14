import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// Elevation in this app is surface contrast, never a shadow: a white (or ink)
/// rounded card on the sage canvas.
class WiseCard extends StatelessWidget {
  const WiseCard({
    super.key,
    this.containerColor = WiseColors.canvas,
    this.borderRadius = WiseDimens.radiusXl,
    this.padding = const EdgeInsets.all(WiseDimens.cardPadding),
    this.child,
  });

  final Color containerColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: ColoredBox(
        color: containerColor,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// A value-driven card: one label, one heavy figure and an optional caption.
/// The hero variant passes the ink container with lime values.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.containerColor = WiseColors.canvas,
    this.valueColor = WiseColors.ink,
    this.labelColor = WiseColors.mute,
  });

  final String label;
  final String value;
  final String? caption;
  final Color containerColor;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return WiseCard(
      containerColor: containerColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: WiseType.label.copyWith(color: labelColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: WiseDimens.spaceSm),
          Text(
            value,
            style: WiseType.screenTitle.copyWith(color: valueColor),
          ),
          if (caption != null) ...<Widget>[
            const SizedBox(height: WiseDimens.spaceXs),
            Text(
              caption!,
              style: WiseType.caption.copyWith(color: labelColor),
            ),
          ],
        ],
      ),
    );
  }
}
