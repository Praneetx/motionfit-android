import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// One labelled switch row; the whole row toggles so screen readers announce
/// the label and state together.
class WiseSwitchRow extends StatelessWidget {
  const WiseSwitchRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onToggle,
    this.toggleKey,
    this.switchKey,
    this.subtitle,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onToggle;
  final Key? toggleKey;
  final Key? switchKey;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      value: subtitle,
      toggled: checked,
      child: InkWell(
        key: toggleKey,
        onTap: () => onToggle(!checked),
        borderRadius: BorderRadius.circular(WiseDimens.radiusMd),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WiseDimens.touchMin),
          child: Row(
            children: <Widget>[
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(label, style: WiseType.cardTitle),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: WiseDimens.spaceXxs),
                        Text(subtitle!, style: WiseType.caption),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: WiseDimens.spaceMd),
              IgnorePointer(
                child: Semantics(
                  key: switchKey,
                  child: Switch(
                    value: checked,
                    onChanged: (_) {},
                    activeThumbColor: WiseColors.onAccent,
                    activeTrackColor: WiseColors.accent,
                    inactiveThumbColor: WiseColors.textSecondary,
                    inactiveTrackColor: WiseColors.surfaceTop,
                    trackOutlineColor: const WidgetStatePropertyAll<Color>(
                      WiseColors.transparent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
