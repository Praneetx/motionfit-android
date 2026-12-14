import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import '../navigation/top_destination.dart';
import 'wise_motion.dart';

/// The floating Wise pill navigation: an ink pill holding five destinations
/// with a lime highlight that slides to the active one (220ms). The shell
/// positions it above the system navigation inset.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final TopDestination selected;
  final ValueChanged<TopDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    const destinations = TopDestination.values;
    return Container(
      height: WiseDimens.navHeight,
      decoration: BoxDecoration(
        color: WiseColors.ink,
        borderRadius: BorderRadius.circular(32),
      ),
      padding: const EdgeInsets.all(WiseDimens.spaceXs),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final itemWidth = constraints.maxWidth / destinations.length;
          final highlightOffset = itemWidth * selected.index;
          final highlightDuration = WiseMotion.duration(
            context,
            WiseMotion.navHighlight,
          );
          return Stack(
            children: <Widget>[
              AnimatedPositioned(
                duration: highlightDuration,
                curve: Curves.fastOutSlowIn,
                left: highlightOffset,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: WiseColors.primary,
                    borderRadius: BorderRadius.all(Radius.circular(999)),
                  ),
                ),
              ),
              Row(
                children: destinations
                    .map(
                      (TopDestination destination) => Expanded(
                        child: _NavItem(
                          destination: destination,
                          selected: destination == selected,
                          onTap: () => onSelect(destination),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final TopDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final contentColor = selected ? WiseColors.ink : WiseColors.navInactive;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        key: ValueKey<String>(destination.testTag),
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: WiseDimens.touchMin,
            minWidth: WiseDimens.touchMin,
          ),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WiseDimens.spaceXs,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    destination.icon,
                    size: WiseDimens.navIcon,
                    color: contentColor,
                  ),
                  const SizedBox(height: WiseDimens.spaceXxs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      destination.label,
                      style: WiseType.navLabel.copyWith(color: contentColor),
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
