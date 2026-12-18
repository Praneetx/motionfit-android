import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import '../navigation/top_destination.dart';
import 'glass_surface.dart';
import 'wise_motion.dart';

/// The floating Motionfit pill navigation: rounded glass holding five
/// destinations with an amber highlight that slides to the active one
/// (220ms). The shell positions it above the system navigation inset.
///
/// [glass] switches the pill to the frosted treatment. The default keeps a
/// solid raised-surface pill for tests and previews; the app enables glass on
/// every tab.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.selected,
    required this.onSelect,
    this.glass = false,
  });

  final TopDestination selected;
  final ValueChanged<TopDestination> onSelect;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    const destinations = TopDestination.values;
    final content = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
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
                    color: WiseColors.accent,
                    borderRadius: BorderRadius.all(
                      Radius.circular(WiseDimens.radiusPill),
                    ),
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

    final Widget bar;
    if (glass) {
      bar = SizedBox(
        height: WiseDimens.navHeight,
        child: GlassSurface(
          tone: GlassTone.nav,
          borderRadius: WiseDimens.navHeight / 2,
          child: Padding(
            padding: const EdgeInsets.all(WiseDimens.spaceXs),
            child: content,
          ),
        ),
      );
    } else {
      bar = Container(
        height: WiseDimens.navHeight,
        decoration: BoxDecoration(
          color: WiseColors.surfaceRaised,
          borderRadius: BorderRadius.circular(WiseDimens.navHeight / 2),
          border: Border.all(
            color: WiseColors.hairline,
            width: WiseDimens.hairline,
          ),
        ),
        padding: const EdgeInsets.all(WiseDimens.spaceXs),
        child: content,
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: WiseDimens.navMaxWidth),
        child: bar,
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
    final contentColor = selected
        ? WiseColors.onAccent
        : WiseColors.textSecondary;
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
