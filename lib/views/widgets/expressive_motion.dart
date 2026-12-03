import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Drives a numeric value using Material 3 Expressive spring physics
/// ([Springs]) with continuous interruption and velocity preservation.
///
/// Automatically snaps to [value] when the user enables reduced motion
/// (`MediaQuery.disableAnimationsOf(context)`).
class ExpressiveSpringBuilder extends StatefulWidget {
  const ExpressiveSpringBuilder({
    super.key,
    required this.value,
    this.spring = Springs.expressiveFastSpatial,
    required this.builder,
    this.child,
  });

  final double value;
  final SpringDescription spring;
  final Widget Function(BuildContext context, double value, Widget? child)
      builder;
  final Widget? child;

  @override
  State<ExpressiveSpringBuilder> createState() =>
      _ExpressiveSpringBuilderState();
}

class _ExpressiveSpringBuilderState extends State<ExpressiveSpringBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.value,
    );
  }

  @override
  void didUpdateWidget(covariant ExpressiveSpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = widget.value;
      } else {
        final simulation = SpringSimulation(
          widget.spring,
          _controller.value,
          widget.value,
          _controller.velocity,
          tolerance: const Tolerance(distance: 0.001, velocity: 0.001),
        );
        _controller.animateWith(simulation);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) =>
          widget.builder(context, _controller.value, child),
    );
  }
}

/// Lightweight tactile spring wrapper that applies M3 Expressive press
/// compression (`scale -> pressedScale`) and rebounds with
/// [Springs.expressiveFastSpatial].
class ExpressivePressScale extends StatefulWidget {
  const ExpressivePressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
    this.enableHaptics = false,
  });

  final Widget child;
  final double pressedScale;
  final bool enableHaptics;

  @override
  State<ExpressivePressScale> createState() => _ExpressivePressScaleState();
}

class _ExpressivePressScaleState extends State<ExpressivePressScale> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed == pressed) return;
    if (pressed && widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    setState(() => _isPressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: ExpressiveSpringBuilder(
        value: _isPressed ? widget.pressedScale : 1.0,
        spring: Springs.expressiveFastSpatial,
        child: widget.child,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
      ),
    );
  }
}

/// Renders an official M3 Expressive [MaterialShapes] rounded polygon badge
/// backed by [MaterialShapeBorder]. Smoothly morphs when [shape] changes.
class ExpressiveShapeBadge extends StatelessWidget {
  const ExpressiveShapeBadge({
    super.key,
    required this.shape,
    required this.color,
    required this.child,
    this.size = 44.0,
    this.duration = Durations.medium2,
  });

  final RoundedPolygon shape;
  final Color color;
  final Widget child;
  final double size;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : duration;

    return AnimatedContainer(
      duration: effectiveDuration,
      curve: Easing.emphasizedDecelerate,
      width: size,
      height: size,
      decoration: ShapeDecoration(
        color: color,
        shape: MaterialShapeBorder(shape: shape),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}
