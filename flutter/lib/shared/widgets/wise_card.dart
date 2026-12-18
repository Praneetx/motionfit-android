import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// Elevation in this app is surface contrast, never a shadow: a soft rounded
/// tonal card on the deep base.
class WiseCard extends StatelessWidget {
  const WiseCard({
    super.key,
    this.containerColor = WiseColors.surface,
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
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A value-driven card: one label, one heavy figure and an optional caption.
/// The hero variant passes the hero container with an accent value colour.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.containerColor = WiseColors.surface,
    this.valueColor = WiseColors.textPrimary,
    this.labelColor = WiseColors.textMuted,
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
            style: WiseType.overline.copyWith(color: labelColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: WiseDimens.spaceSm),
          Text(
            value,
            style: WiseType.statMetric.copyWith(color: valueColor),
          ),
          if (caption != null) ...<Widget>[
            const SizedBox(height: WiseDimens.spaceXs),
            Text(caption!, style: WiseType.caption.copyWith(color: labelColor)),
          ],
        ],
      ),
    );
  }
}
