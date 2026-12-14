import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// Section title with an optional trailing action slot, e.g. "Step history"
/// and a "View all" text button.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
  });

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(title, style: WiseType.sectionTitle)),
        if (action != null) ...<Widget>[
          const SizedBox(width: WiseDimens.spaceSm),
          action!,
        ],
      ],
    );
  }
}
