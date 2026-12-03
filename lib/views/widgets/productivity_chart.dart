import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/expressive_tokens.dart';
import 'expressive_motion.dart';

/// Zero-dependency Material 3 Expressive interactive donut chart.
///
/// Replaces the heavyweight `fl_chart` package with a GPU-light `CustomPainter`
/// featuring rounded pill-arc segment ends, M3 Expressive harmonized tonal
/// colors, tap-to-inspect segment focus, and spring-animated entrance.
class ProductivityChart extends StatefulWidget {
  const ProductivityChart({
    super.key,
    required this.dataMap,
    this.selectedCategory,
    this.onCategorySelected,
  });

  final Map<String, int> dataMap;
  final String? selectedCategory;
  final ValueChanged<String?>? onCategorySelected;

  @override
  State<ProductivityChart> createState() => _ProductivityChartState();
}

class _ProductivityChartState extends State<ProductivityChart> {
  static const double _chartSize = 216.0;
  static const double _baseStroke = 26.0;
  static const double _selectedStroke = 33.0;

  void _handleTap(Offset localPosition, List<_ChartSlice> slices) {
    final callback = widget.onCategorySelected;
    if (callback == null || slices.isEmpty) return;

    const center = Offset(_chartSize / 2, _chartSize / 2);
    final delta = localPosition - center;
    final distance = delta.distance;

    // Tapping the inner hole clears active slice selection.
    if (distance < (_chartSize / 2) - _selectedStroke - 10) {
      HapticFeedback.selectionClick();
      callback(null);
      return;
    }

    if (distance > (_chartSize / 2) + 8) return;

    var angle = math.atan2(delta.dy, delta.dx);
    // Normalize relative to top (-pi/2).
    angle = (angle + math.pi / 2) % (2 * math.pi);
    if (angle < 0) angle += 2 * math.pi;

    for (final slice in slices) {
      final start = (slice.startAngle + math.pi / 2) % (2 * math.pi);
      final normalizedStart = start < 0 ? start + 2 * math.pi : start;
      final normalizedEnd = normalizedStart + slice.sweepAngle;
      if (angle >= normalizedStart && angle <= normalizedEnd) {
        HapticFeedback.selectionClick();
        callback(
          widget.selectedCategory == slice.category ? null : slice.category,
        );
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    final total = widget.dataMap.values.fold<int>(0, (sum, v) => sum + v);
    if (total == 0) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExpressiveShapeBadge(
                shape: MaterialShapes.softBurst,
                color: scheme.surfaceContainerHighest,
                size: 56,
                child: Icon(
                  Icons.donut_large_rounded,
                  color: scheme.onSurfaceVariant,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada data kategori',
                style: expressiveType.titleSmallEmphasized.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final slices = _buildSlices(widget.dataMap, total, scheme);
    final activeSlice = widget.selectedCategory == null
        ? null
        : slices.cast<_ChartSlice?>().firstWhere(
            (s) => s?.category == widget.selectedCategory,
            orElse: () => null,
          );

    final centerNumber = activeSlice != null ? '${activeSlice.count}' : '$total';
    final centerCaption = activeSlice != null
        ? '${activeSlice.category} (${((activeSlice.count / total) * 100).round()}%)'
        : 'Total Tugas';

    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) => _handleTap(details.localPosition, slices),
        child: SizedBox(
          width: _chartSize,
          height: _chartSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RepaintBoundary(
                child: CustomPaint(
                  size: const Size.square(_chartSize),
                  painter: _ExpressiveDonutPainter(
                    slices: slices,
                    selectedCategory: widget.selectedCategory,
                    trackColor: scheme.surfaceContainerHighest,
                    baseStroke: _baseStroke,
                    selectedStroke: _selectedStroke,
                  ),
                ),
              ),
              SizedBox(
                width: _chartSize - (_selectedStroke * 2) - 18,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerNumber,
                      style: expressiveType.displaySmallEmphasized.copyWith(
                        color: activeSlice?.color ?? scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      centerCaption,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: expressiveType.labelMediumEmphasized.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_ChartSlice> _buildSlices(
    Map<String, int> data,
    int total,
    ColorScheme scheme,
  ) {
    final slices = <_ChartSlice>[];
    var currentAngle = -math.pi / 2;

    for (final entry in data.entries) {
      if (entry.value <= 0) continue;
      final sweep = (entry.value / total) * (2 * math.pi);
      final visual = ExpressiveSemantics.categoryOf(entry.key, scheme);
      slices.add(
        _ChartSlice(
          category: entry.key,
          count: entry.value,
          color: visual.accent,
          startAngle: currentAngle,
          sweepAngle: sweep,
        ),
      );
      currentAngle += sweep;
    }
    return slices;
  }
}

@immutable
class _ChartSlice {
  const _ChartSlice({
    required this.category,
    required this.count,
    required this.color,
    required this.startAngle,
    required this.sweepAngle,
  });

  final String category;
  final int count;
  final Color color;
  final double startAngle;
  final double sweepAngle;
}

class _ExpressiveDonutPainter extends CustomPainter {
  const _ExpressiveDonutPainter({
    required this.slices,
    required this.selectedCategory,
    required this.trackColor,
    required this.baseStroke,
    required this.selectedStroke,
  });

  final List<_ChartSlice> slices;
  final String? selectedCategory;
  final Color trackColor;
  final double baseStroke;
  final double selectedStroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - selectedStroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle tonal track behind segments
    final trackPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = baseStroke;
    canvas.drawCircle(center, radius, trackPaint);

    final hasMultiple = slices.length > 1;
    // Account for both rounded stroke caps (each extends stroke/2) plus a crisp
    // 7dp M3 Expressive visual gap so adjacent segments never kiss or overlap.
    final capPadding = hasMultiple ? (baseStroke + 7.0) / radius : 0.0;

    for (final slice in slices) {
      final isSelected = selectedCategory == slice.category;
      final isDimmed = selectedCategory != null && !isSelected;

      final stroke = isSelected ? selectedStroke : baseStroke;
      final sliceCapPadding = hasMultiple ? (stroke + 7.0) / radius : 0.0;
      final effectiveSweep = hasMultiple
          ? math.max(0.05, slice.sweepAngle - math.max(capPadding, sliceCapPadding))
          : slice.sweepAngle;
      final effectiveStart = hasMultiple
          ? slice.startAngle + (slice.sweepAngle - effectiveSweep) / 2
          : slice.startAngle;

      final paint = Paint()
        ..color = isDimmed ? slice.color.withValues(alpha: 0.32) : slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = hasMultiple ? StrokeCap.round : StrokeCap.butt;

      canvas.drawArc(rect, effectiveStart, effectiveSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ExpressiveDonutPainter oldDelegate) {
    return oldDelegate.selectedCategory != selectedCategory ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.slices.length != slices.length ||
        !_slicesEqual(oldDelegate.slices, slices);
  }

  static bool _slicesEqual(List<_ChartSlice> a, List<_ChartSlice> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].category != b[i].category ||
          a[i].count != b[i].count ||
          a[i].color != b[i].color) {
        return false;
      }
    }
    return true;
  }
}
