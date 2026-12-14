import 'package:material_ui/material_ui.dart';

/// Motion helpers shared by the design system.
///
/// Reduced motion is honoured through [MediaQueryData.disableAnimations] (the
/// Flutter mapping of the platform animator duration scale = 0): animated
/// widgets jump straight to their final value instead of animating.
class WiseMotion {
  const WiseMotion._();

  static const Duration press = Duration(milliseconds: 90);
  static const Duration navHighlight = Duration(milliseconds: 220);
  static const Duration ringFill = Duration(milliseconds: 800);
  static const Duration progressFill = Duration(milliseconds: 600);
  static const Duration screenFade = Duration(milliseconds: 250);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}

/// Press feedback (scale to 0.97 over 90ms) used by taps in the design system.
class WisePressScale extends StatefulWidget {
  const WisePressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<WisePressScale> createState() => _WisePressScaleState();
}

class _WisePressScaleState extends State<WisePressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(covariant WisePressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pressed) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final animate = !WiseMotion.reduced(context);
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: animate ? WiseMotion.press : Duration.zero,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
