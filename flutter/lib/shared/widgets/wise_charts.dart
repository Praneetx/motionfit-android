import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/wise_colors.dart';
import '../../core/theme/wise_dimens.dart';
import '../../core/theme/wise_typography.dart';

/// Lightweight bar chart drawn with a [CustomPaint] (no chart dependency).
/// Bars are thin capsules; the dashed goal line uses a muted accent tint.
/// [highlightIndex] keeps today's bar at full strength while the rest dim.
/// Labels sit under the plot as real text for accessibility instead of painted
/// glyphs.
class WiseBarChart extends StatelessWidget {
  const WiseBarChart({
    super.key,
    required this.values,
    this.labels = const <String>[],
    this.goalValue = 0,
    this.highlightIndex = -1,
    this.barColor = WiseColors.accent,
    this.dimmedBarColor,
    this.goalLineColor = WiseColors.accentMuted,
    this.labelColor = WiseColors.textMuted,
    this.chartHeight = WiseDimens.chartHeight,
    this.contentDescription,
  });

  final List<double> values;
  final List<String> labels;
  final double goalValue;
  final int highlightIndex;
  final Color barColor;
  final Color? dimmedBarColor;
  final Color goalLineColor;
  final Color labelColor;
  final double chartHeight;
  final String? contentDescription;

  @override
  Widget build(BuildContext context) {
    return _ChartColumn(
      labels: labels,
      labelColor: labelColor,
      contentDescription: contentDescription,
      child: RepaintBoundary(
        child: SizedBox(
          height: chartHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: _BarChartPainter(
              values: values,
              goalValue: goalValue,
              highlightIndex: highlightIndex,
              barColor: barColor,
              dimmedBarColor: dimmedBarColor ?? barColor.withValues(alpha: 0.3),
              goalLineColor: goalLineColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// Lightweight line chart for a single series. Values are scaled against their
/// own maximum (and an optional goal).
class WiseLineChart extends StatelessWidget {
  const WiseLineChart({
    super.key,
    required this.values,
    this.labels = const <String>[],
    this.goalValue = 0,
    this.lineColor = WiseColors.count,
    this.goalLineColor = WiseColors.accentMuted,
    this.labelColor = WiseColors.textMuted,
    this.chartHeight = WiseDimens.chartHeightSmall,
    this.contentDescription,
  });

  final List<double> values;
  final List<String> labels;
  final double goalValue;
  final Color lineColor;
  final Color goalLineColor;
  final Color labelColor;
  final double chartHeight;
  final String? contentDescription;

  @override
  Widget build(BuildContext context) {
    return _ChartColumn(
      labels: labels,
      labelColor: labelColor,
      contentDescription: contentDescription,
      child: RepaintBoundary(
        child: SizedBox(
          height: chartHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(
              values: values,
              goalValue: goalValue,
              lineColor: lineColor,
              goalLineColor: goalLineColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartColumn extends StatelessWidget {
  const _ChartColumn({
    required this.labels,
    required this.labelColor,
    required this.contentDescription,
    required this.child,
  });

  final List<String> labels;
  final Color labelColor;
  final String? contentDescription;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        child,
        if (labels.isNotEmpty) ...<Widget>[
          const SizedBox(height: WiseDimens.spaceSm),
          Row(
            children: labels
                .map(
                  (String label) => Expanded(
                    child: Text(
                      label,
                      style: WiseType.caption.copyWith(color: labelColor),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
    if (contentDescription == null) {
      return content;
    }
    return Semantics(
      container: true,
      label: contentDescription,
      child: ExcludeSemantics(child: content),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.values,
    required this.goalValue,
    required this.highlightIndex,
    required this.barColor,
    required this.dimmedBarColor,
    required this.goalLineColor,
  });

  final List<double> values;
  final double goalValue;
  final int highlightIndex;
  final Color barColor;
  final Color dimmedBarColor;
  final Color goalLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }
    final maxValue = math.max(
      1.0,
      math.max(values.reduce(math.max), goalValue),
    );
    final slot = size.width / values.length;
    final barWidth = (slot * 0.34).clamp(4.0, 16.0).toDouble();
    for (var index = 0; index < values.length; index++) {
      final value = values[index];
      final barHeight = (value / maxValue) * size.height;
      final left = index * slot + (slot - barWidth) / 2;
      final radius = math.min(barWidth / 2, 6.0);
      final color = highlightIndex >= 0 && index != highlightIndex
          ? dimmedBarColor
          : barColor;
      final paint = Paint()..color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - barHeight, barWidth, barHeight),
          Radius.circular(radius),
        ),
        paint,
      );
    }
    if (goalValue > 0) {
      final goalY = size.height - (goalValue / maxValue) * size.height;
      _drawDashedLine(canvas, size, goalY, goalLineColor, 1.5);
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.goalValue != goalValue ||
      oldDelegate.highlightIndex != highlightIndex ||
      oldDelegate.barColor != barColor ||
      oldDelegate.dimmedBarColor != dimmedBarColor ||
      oldDelegate.goalLineColor != goalLineColor;
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.values,
    required this.goalValue,
    required this.lineColor,
    required this.goalLineColor,
  });

  final List<double> values;
  final double goalValue;
  final Color lineColor;
  final Color goalLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }
    final maxValue = math.max(
      1.0,
      math.max(values.reduce(math.max), goalValue),
    );
    final points = <Offset>[];
    final stepX = values.length == 1 ? 0.0 : size.width / (values.length - 1);
    for (var index = 0; index < values.length; index++) {
      final x = values.length == 1 ? size.width / 2 : index * stepX;
      final y = size.height - (values[index] / maxValue) * size.height;
      points.add(Offset(x, y));
    }
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final dotPaint = Paint()..color = lineColor;
    for (final point in points) {
      canvas.drawCircle(point, 3, dotPaint);
    }
    if (goalValue > 0) {
      final goalY = size.height - (goalValue / maxValue) * size.height;
      _drawDashedLine(canvas, size, goalY, goalLineColor, 1.5);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.goalValue != goalValue ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.goalLineColor != goalLineColor;
}

void _drawDashedLine(
  Canvas canvas,
  Size size,
  double y,
  Color color,
  double strokeWidth,
) {
  const dash = 10.0;
  const gap = 8.0;
  final paint = Paint()
    ..color = color
    ..strokeWidth = strokeWidth;
  var x = 0.0;
  while (x < size.width) {
    canvas.drawLine(
      Offset(x, y),
      Offset(math.min(x + dash, size.width), y),
      paint,
    );
    x += dash + gap;
  }
}
