import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import 'wise_motion.dart';

enum _WiseButtonKind { primary, secondary, tertiary, destructive }

/// The Wise button treatments: lime primary, quiet secondary, outlined
/// tertiary and outlined destructive. Every button keeps a 48dp touch target
/// and its 24dp rounded shape.
class WiseButton extends StatelessWidget {
  const WiseButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  }) : _kind = _WiseButtonKind.primary;

  const WiseButton.secondary({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  }) : _kind = _WiseButtonKind.secondary;

  const WiseButton.tertiary({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  }) : _kind = _WiseButtonKind.tertiary;

  const WiseButton.destructive({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  }) : _kind = _WiseButtonKind.destructive;

  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool expand;
  final _WiseButtonKind _kind;

  bool get _isEnabled => enabled && onPressed != null;

  Color get _background => switch (_kind) {
    _WiseButtonKind.primary =>
      _isEnabled
          ? WiseColors.primary
          : WiseColors.primary.withValues(alpha: 0.4),
    _WiseButtonKind.secondary => WiseColors.canvasSoft,
    _WiseButtonKind.tertiary ||
    _WiseButtonKind.destructive => WiseColors.canvas,
  };

  Color get _foreground {
    final base = switch (_kind) {
      _WiseButtonKind.primary => WiseColors.ink,
      _WiseButtonKind.secondary => WiseColors.ink,
      _WiseButtonKind.tertiary => WiseColors.ink,
      _WiseButtonKind.destructive => WiseColors.negative,
    };
    return _isEnabled ? base : base.withValues(alpha: 0.5);
  }

  Color? get _borderColor => switch (_kind) {
    _WiseButtonKind.tertiary => WiseColors.ink,
    _WiseButtonKind.destructive => WiseColors.negative,
    _WiseButtonKind.primary || _WiseButtonKind.secondary => null,
  };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(WiseDimens.radiusXl);
    final border = _borderColor == null
        ? null
        : Border.all(color: _borderColor!, width: WiseDimens.hairline);
    final button = WisePressScale(
      enabled: _isEnabled,
      child: Semantics(
        button: true,
        enabled: _isEnabled,
        child: Material(
          color: _background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: border?.top ?? BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _isEnabled ? onPressed : null,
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
                    text,
                    style: WiseType.button.copyWith(color: _foreground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}

/// Convenience aliases matching the native component names.
class WisePrimaryButton extends StatelessWidget {
  const WisePrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) => WiseButton(
    text: text,
    onPressed: onPressed,
    enabled: enabled,
    expand: expand,
  );
}

class WiseSecondaryButton extends StatelessWidget {
  const WiseSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) => WiseButton.secondary(
    text: text,
    onPressed: onPressed,
    enabled: enabled,
    expand: expand,
  );
}

class WiseTertiaryButton extends StatelessWidget {
  const WiseTertiaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) => WiseButton.tertiary(
    text: text,
    onPressed: onPressed,
    enabled: enabled,
    expand: expand,
  );
}

class WiseDestructiveButton extends StatelessWidget {
  const WiseDestructiveButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.expand = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) => WiseButton.destructive(
    text: text,
    onPressed: onPressed,
    enabled: enabled,
    expand: expand,
  );
}
