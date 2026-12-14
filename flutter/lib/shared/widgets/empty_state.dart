import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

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
            style: WiseType.sectionTitle.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: WiseDimens.spaceSm),
          Text(
            message,
            style: WiseType.secondary.copyWith(color: WiseColors.body),
            textAlign: TextAlign.center,
          ),
          if (showAction) ...<Widget>[
            const SizedBox(height: WiseDimens.spaceSm),
            Semantics(
              button: true,
              child: Material(
                color: WiseColors.primary,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onAction,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: WiseDimens.touchMin,
                      minWidth: WiseDimens.touchMin,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: WiseDimens.spaceXl,
                        vertical: WiseDimens.spaceMd,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          actionLabel!,
                          style: WiseType.button,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
