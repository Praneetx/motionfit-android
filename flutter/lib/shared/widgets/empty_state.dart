import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import 'wise_buttons.dart';

/// Real empty state: a short title, one sentence of guidance and, when there
/// is something the user can do, a single primary action with a 48dp target.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final showAction = actionLabel != null && onAction != null;
    return Padding(
      padding: const EdgeInsets.all(WiseDimens.cardPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            style: WiseType.sectionTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: WiseDimens.spaceSm),
          Text(
            message,
            style: WiseType.secondary,
            textAlign: TextAlign.center,
          ),
          if (showAction) ...<Widget>[
            const SizedBox(height: WiseDimens.spaceLg),
            WisePrimaryButton(text: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
