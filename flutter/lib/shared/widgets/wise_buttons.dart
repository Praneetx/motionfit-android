import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';
import 'wise_motion.dart';

enum _WiseButtonKind { primary, secondary, tertiary, destructive }

/// The Motionfit button treatments: amber primary, tonal secondary, hairline
/// tertiary and tonal destructive. Every button is a pill with a 48dp touch
/// target.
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
          ? WiseColors.accent
          : WiseColors.accent.withValues(alpha: 0.28),
    _WiseButtonKind.secondary =>
      _isEnabled
          ? WiseColors.surfaceTop
          : WiseColors.surfaceTop.withValues(alpha: 0.5),
    _WiseButtonKind.tertiary => WiseColors.transparent,
    _WiseButtonKind.destructive =>
      _isEnabled
          ? WiseColors.negativeSoft
          : WiseColors.negativeSoft.withValues(alpha: 0.45),
  };

  Color get _foreground {
    final base = switch (_kind) {
      _WiseButtonKind.primary => WiseColors.onAccent,
      _WiseButtonKind.secondary => WiseColors.textPrimary,
      _WiseButtonKind.tertiary => WiseColors.textPrimary,
      _WiseButtonKind.destructive => WiseColors.negative,
    };
    return _isEnabled ? base : base.withValues(alpha: 0.5);
  }

  Color? get _borderColor => switch (_kind) {
    _WiseButtonKind.tertiary =>
      _isEnabled ? WiseColors.hairline : WiseColors.hairline.withValues(alpha: 0.4),
    _WiseButtonKind.primary ||
    _WiseButtonKind.secondary ||
    _WiseButtonKind.destructive => null,
  };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(WiseDimens.radiusPill);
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
                    maxLines: 2,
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

/// Visual weight of a circular [WiseIconButton].
enum WiseIconButtonTone { tonal, accent, ghost }

/// A circular icon button with a 48dp target and a required screen-reader
/// label. Tonal is the quiet default, accent marks the primary header action.
class WiseIconButton extends StatelessWidget {
  const WiseIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.tone = WiseIconButtonTone.tonal,
    this.size = WiseDimens.touchMin,
    this.iconSize = 22,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final WiseIconButtonTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final background = switch (tone) {
      WiseIconButtonTone.tonal => WiseColors.surfaceRaised,
      WiseIconButtonTone.accent => isEnabled
          ? WiseColors.accent
          : WiseColors.accent.withValues(alpha: 0.28),
      WiseIconButtonTone.ghost => WiseColors.transparent,
    };
    final foreground = switch (tone) {
      WiseIconButtonTone.tonal => WiseColors.textPrimary,
      WiseIconButtonTone.accent => WiseColors.onAccent,
      WiseIconButtonTone.ghost => WiseColors.textSecondary,
    };
    final side = tone == WiseIconButtonTone.tonal
        ? const BorderSide(color: WiseColors.hairline, width: WiseDimens.hairline)
        : BorderSide.none;
    return WisePressScale(
      enabled: isEnabled,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: semanticLabel,
        child: Material(
          color: background,
          shape: CircleBorder(side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: iconSize,
                color: isEnabled
                    ? foreground
                    : foreground.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
      ),
    );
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
