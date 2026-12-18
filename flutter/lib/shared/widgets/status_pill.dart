import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// A compact status pill: a coloured dot (or icon) plus a short label. The
/// label always spells out the state, so colour is never the only signal.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.labelKey,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WiseDimens.spaceMd,
        vertical: WiseDimens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(WiseDimens.radiusPill),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: WiseDimens.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null)
            Icon(icon, size: 14, color: color)
          else
            Container(
              width: WiseDimens.statusDot,
              height: WiseDimens.statusDot,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          const SizedBox(width: WiseDimens.spaceSm),
          Flexible(
            child: Text(
              label,
              key: labelKey,
              style: WiseType.pillLabel.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
