import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/expressive_tokens.dart';
import 'expressive_motion.dart';

/// Descriptor for an option inside [ExpressiveConnectedButtonGroup].
@immutable
class ConnectedButtonOption<T> {
  const ConnectedButtonOption({
    required this.value,
    required this.label,
    this.icon,
    this.count,
    this.selectedContainerColor,
    this.selectedContentColor,
  });

  final T value;
  final String label;
  final IconData? icon;
  final int? count;
  final Color? selectedContainerColor;
  final Color? selectedContentColor;
}

/// Strict Material 3 Expressive Connected Button Group.
///
/// Replaces deprecated SegmentedButton / isolated FilterChips per M3E spec:
/// - Standardized 2dp inner gap between adjacent buttons.
/// - Outer buttons use `full` pill outer corners; unselected inner corners use
///   `small (8dp)`.
/// - Selected segment morphs all corners to `full` pill with spring physics
///   and switches to tonal container fill with emphasized typography.
class ExpressiveConnectedButtonGroup<T> extends StatelessWidget {
  const ExpressiveConnectedButtonGroup({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.height = 44.0,
    this.showCheckmarkWhenSelected = true,
  });

  final List<ConnectedButtonOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final double height;
  final bool showCheckmarkWhenSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Row(
      children: List<Widget>.generate(options.length, (index) {
        final option = options[index];
        final isSelected = option.value == selectedValue;
        final isFirst = index == 0;
        final isLast = index == options.length - 1;

        final targetOuter = Radius.circular(height / 2);
        final targetInner = Radius.circular(
          isSelected ? height / 2 : ExpressiveRadius.small,
        );

        final borderRadius = BorderRadius.horizontal(
          left: isFirst ? targetOuter : targetInner,
          right: isLast ? targetOuter : targetInner,
        );

        final bgColor = isSelected
            ? (option.selectedContainerColor ?? scheme.secondaryContainer)
            : scheme.surfaceContainerHigh;
        final fgColor = isSelected
            ? (option.selectedContentColor ?? scheme.onSecondaryContainer)
            : scheme.onSurfaceVariant;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: isFirst ? 0 : ExpressiveSpacing.groupedGap / 2,
              right: isLast ? 0 : ExpressiveSpacing.groupedGap / 2,
            ),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: option.count != null
                  ? '${option.label}, ${option.count}'
                  : option.label,
              child: ExpressivePressScale(
                pressedScale: 0.97,
                child: AnimatedContainer(
                  duration: disableMotion ? Duration.zero : Durations.short4,
                  curve: Easing.emphasizedDecelerate,
                  height: height,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: borderRadius,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: borderRadius,
                      onTap: () {
                        if (!isSelected) {
                          HapticFeedback.selectionClick();
                          onSelected(option.value);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected && showCheckmarkWhenSelected) ...[
                              Icon(Icons.check_rounded, size: 16, color: fgColor),
                              const SizedBox(width: 5),
                            ] else if (option.icon != null) ...[
                              Icon(option.icon, size: 16, color: fgColor),
                              const SizedBox(width: 5),
                            ],
                            Flexible(
                              child: Text(
                                option.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: (isSelected
                                        ? expressiveType.labelLargeEmphasized
                                        : Theme.of(context).textTheme.labelLarge)
                                    ?.copyWith(color: fgColor),
                              ),
                            ),
                            if (option.count != null) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? fgColor.withValues(alpha: 0.14)
                                      : scheme.surfaceContainerHighest,
                                  borderRadius: ExpressiveRadius.fullAll,
                                ),
                                child: Text(
                                  '${option.count}',
                                  style: expressiveType.labelSmallEmphasized
                                      .copyWith(
                                        color: fgColor,
                                        fontFeatures:
                                            ExpressiveTypography.tabularFigures,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Destination metadata for [ExpressiveShortNavigationBar].
@immutable
class ExpressiveNavDestination {
  const ExpressiveNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int? badgeCount;
}

/// Strict Material 3 Expressive Short / Flexible Navigation Bar.
///
/// Follows official M3E specifications:
/// - Reduced `64dp` container height on compact screens (superseding legacy
///   80dp baseline NavigationBar and deprecated M2 notched BottomAppBar).
/// - Uses `surfaceContainer` tonal fill.
/// - Active indicator is a `56x32dp` pill in `secondaryContainer`.
/// - Active label maps to `secondary` color with `labelMediumEmphasized`.
/// - Adapts automatically to horizontal icon+label items on medium/wide windows.
class ExpressiveShortNavigationBar extends StatelessWidget {
  const ExpressiveShortNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.destinations,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final List<ExpressiveNavDestination> destinations;
  final ValueChanged<int> onDestinationSelected;

  static const double barHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: scheme.surfaceContainer,
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
              width: 0.75,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: barHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(destinations.length, (index) {
                final dest = destinations[index];
                final isSelected = index == selectedIndex;

                return Expanded(
                  flex: isWide ? 0 : 1,
                  child: Semantics(
                    selected: isSelected,
                    button: true,
                    label: dest.label,
                    child: InkWell(
                      onTap: () {
                        if (!isSelected) {
                          HapticFeedback.selectionClick();
                          onDestinationSelected(index);
                        }
                      },
                      splashColor: scheme.secondary.withValues(alpha: 0.12),
                      highlightColor: Colors.transparent,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 24 : 8,
                        ),
                        child: isWide
                            ? _buildHorizontalItem(
                                dest: dest,
                                isSelected: isSelected,
                                scheme: scheme,
                                expressiveType: expressiveType,
                                disableMotion: disableMotion,
                              )
                            : _buildVerticalItem(
                                context: context,
                                dest: dest,
                                isSelected: isSelected,
                                scheme: scheme,
                                expressiveType: expressiveType,
                                disableMotion: disableMotion,
                              ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalItem({
    required BuildContext context,
    required ExpressiveNavDestination dest,
    required bool isSelected,
    required ColorScheme scheme,
    required ExpressiveTypography expressiveType,
    required bool disableMotion,
  }) {
    final iconColor =
        isSelected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    final labelColor =
        isSelected ? scheme.secondary : scheme.onSurfaceVariant;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExpressiveSpringBuilder(
          value: isSelected ? 1.0 : 0.0,
          spring: Springs.expressiveFastSpatial,
          builder: (context, t, _) {
            final clamped = t.clamp(0.0, 1.0);
            final pillWidth = 36.0 + (20.0 * t).clamp(0.0, 26.0);
            return SizedBox(
              width: 64,
              height: 32,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (clamped > 0.02)
                    Container(
                      width: pillWidth,
                      height: 32,
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer.withValues(
                          alpha: clamped,
                        ),
                        borderRadius: ExpressiveRadius.fullAll,
                      ),
                    ),
                  _NavIconWithBadge(
                    icon: isSelected ? dest.selectedIcon : dest.icon,
                    color: iconColor,
                    badgeCount: dest.badgeCount,
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 3),
        AnimatedDefaultTextStyle(
          duration: disableMotion ? Duration.zero : Durations.short3,
          style: (isSelected
                  ? expressiveType.labelMediumEmphasized
                  : Theme.of(context).textTheme.labelMedium!)
              .copyWith(color: labelColor),
          child: Text(
            dest.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalItem({
    required ExpressiveNavDestination dest,
    required bool isSelected,
    required ColorScheme scheme,
    required ExpressiveTypography expressiveType,
    required bool disableMotion,
  }) {
    final fgColor =
        isSelected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return Center(
      child: AnimatedContainer(
        duration: disableMotion ? Duration.zero : Durations.short4,
        curve: Easing.emphasizedDecelerate,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? scheme.secondaryContainer : Colors.transparent,
          borderRadius: ExpressiveRadius.fullAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NavIconWithBadge(
              icon: isSelected ? dest.selectedIcon : dest.icon,
              color: fgColor,
              badgeCount: dest.badgeCount,
            ),
            const SizedBox(width: 8),
            Text(
              dest.label,
              style: expressiveType.labelLargeEmphasized.copyWith(
                color: isSelected ? scheme.secondary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIconWithBadge extends StatelessWidget {
  const _NavIconWithBadge({
    required this.icon,
    required this.color,
    this.badgeCount,
  });

  final IconData icon;
  final Color color;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 22, color: color);
    final count = badgeCount;
    if (count == null || count <= 0) {
      return iconWidget;
    }
    return Badge.count(
      count: count,
      maxCount: 99,
      offset: const Offset(7, -5),
      child: iconWidget,
    );
  }
}

/// Signature Material 3 Expressive Wavy Linear Progress Indicator.
///
/// Renders a smooth sinusoidal active wave with rounded caps, a 4dp track gap,
/// an inactive pill track, and an M3 stop dot. Progress transitions smoothly
/// using [Springs.expressiveDefaultSpatial] with zero idle ticker overhead.
class ExpressiveWavyLinearProgress extends StatelessWidget {
  const ExpressiveWavyLinearProgress({
    super.key,
    required this.value,
    this.activeColor,
    this.trackColor,
    this.height = 12.0,
    this.strokeWidth = 4.0,
    this.wavelength = 22.0,
    this.amplitude = 2.8,
  });

  final double value;
  final Color? activeColor;
  final Color? trackColor;
  final double height;
  final double strokeWidth;
  final double wavelength;
  final double amplitude;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveActive = activeColor ?? scheme.primary;
    final effectiveTrack = trackColor ?? scheme.surfaceContainerHighest;

    return ExpressiveSpringBuilder(
      value: value.clamp(0.0, 1.0),
      spring: Springs.expressiveDefaultSpatial,
      builder: (context, animatedValue, _) {
        return SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _WavyLinearProgressPainter(
              progress: animatedValue.clamp(0.0, 1.0),
              activeColor: effectiveActive,
              trackColor: effectiveTrack,
              strokeWidth: strokeWidth,
              wavelength: wavelength,
              amplitude: amplitude,
            ),
          ),
        );
      },
    );
  }
}

class _WavyLinearProgressPainter extends CustomPainter {
  const _WavyLinearProgressPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
    required this.wavelength,
    required this.amplitude,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;
  final double wavelength;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final capRadius = strokeWidth / 2;
    final usableWidth = math.max(0.0, size.width - strokeWidth);
    final activeEndX = capRadius + usableWidth * progress;
    const gap = 6.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Inactive straight track + M3 stop indicator dot
    final trackStartX = progress > 0.01 ? activeEndX + gap : capRadius;
    if (trackStartX < size.width - capRadius) {
      canvas.drawLine(
        Offset(trackStartX, centerY),
        Offset(size.width - capRadius, centerY),
        trackPaint,
      );
      canvas.drawCircle(
        Offset(size.width - capRadius, centerY),
        capRadius * 0.85,
        Paint()..color = activeColor,
      );
    }

    if (progress <= 0.005) return;

    // Flatten amplitude smoothly near 0% and 100% per M3E wavy indicator spec.
    final edgeFade = progress > 0.96
        ? ((1.0 - progress) / 0.04).clamp(0.0, 1.0)
        : (progress < 0.06 ? (progress / 0.06).clamp(0.0, 1.0) : 1.0);
    final effectiveAmp =
        math.min(amplitude, (size.height - strokeWidth) / 2) * edgeFade;

    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(capRadius, centerY);
    final activeLength = activeEndX - capRadius;
    const step = 2.5;
    final steps = math.max(1, (activeLength / step).ceil());
    final twoPiOverLambda = (2 * math.pi) / wavelength;

    for (var i = 1; i <= steps; i++) {
      final dx = (i / steps) * activeLength;
      final x = capRadius + dx;
      // Taper the wave gently into endpoints so caps stay cleanly aligned.
      final localTaper = math.sin((i / steps) * math.pi).clamp(0.0, 1.0);
      final y =
          centerY + math.sin(dx * twoPiOverLambda) * effectiveAmp * localTaper;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, activePaint);
  }

  @override
  bool shouldRepaint(covariant _WavyLinearProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Official Material 3 Expressive Contained Morphing Loading Indicator.
///
/// Morphs smoothly through official [MaterialShapes] rounded polygons
/// (`softBurst -> cookie9Sided -> clover4Leaf -> sunny -> cookie7Sided`)
/// inside a tonal container while rotating.
class ExpressiveLoadingIndicator extends StatefulWidget {
  const ExpressiveLoadingIndicator({
    super.key,
    this.size = 52.0,
    this.contained = true,
  });

  final double size;
  final bool contained;

  @override
  State<ExpressiveLoadingIndicator> createState() =>
      _ExpressiveLoadingIndicatorState();
}

class _ExpressiveLoadingIndicatorState extends State<ExpressiveLoadingIndicator>
    with SingleTickerProviderStateMixin {
  static final List<RoundedPolygon> _shapes = <RoundedPolygon>[
    MaterialShapes.softBurst,
    MaterialShapes.cookie9Sided,
    MaterialShapes.clover4Leaf,
    MaterialShapes.sunny,
    MaterialShapes.cookie7Sided,
  ];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final innerSize = widget.contained ? widget.size * 0.68 : widget.size;

    final morphingShape = disableMotion
        ? SizedBox(
            width: innerSize,
            height: innerSize,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: scheme.primary,
                shape: MaterialShapeBorder(shape: _shapes.first),
              ),
            ),
          )
        : AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final total = _shapes.length;
              final scaled = _controller.value * total;
              final idx = scaled.floor() % total;
              final nextIdx = (idx + 1) % total;
              final localT = Easing.emphasizedDecelerate.transform(
                scaled - scaled.floor(),
              );
              final border = ShapeBorder.lerp(
                MaterialShapeBorder(shape: _shapes[idx]),
                MaterialShapeBorder(shape: _shapes[nextIdx]),
                localT,
              )!;
              return Transform.rotate(
                angle: _controller.value * 2 * math.pi,
                child: SizedBox(
                  width: innerSize,
                  height: innerSize,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.primary,
                      shape: border,
                    ),
                  ),
                ),
              );
            },
          );

    if (!widget.contained) {
      return morphingShape;
    }

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: morphingShape,
    );
  }
}

/// Reusable M3 Expressive Grouped Card container applying official
/// `20dp` outer / `4dp` inner corner geometry and tonal surface hierarchy.
class ExpressiveGroupedCard extends StatelessWidget {
  const ExpressiveGroupedCard({
    super.key,
    required this.index,
    required this.count,
    required this.child,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final int index;
  final int count;
  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = ExpressiveGroupedShape.borderRadiusFor(index, count);

    final content = Padding(padding: padding, child: child);

    return Material(
      color: color ?? scheme.surfaceContainerLow,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: content,
            )
          : content,
    );
  }
}
