import 'dart:math' as math;
import 'package:flutter/material.dart';

class GymChartPoint {
  const GymChartPoint({
    required this.label,
    required this.value,
    required this.valueLabel,
  });
  final String label, valueLabel;
  final double? value;
}

class GymProgressChart extends StatelessWidget {
  const GymProgressChart({
    super.key,
    required this.points,
    required this.title,
    required this.emptyLabel,
  });
  final List<GymChartPoint> points;
  final String title, emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = points.map((p) => p.value).toList(growable: false);
    final maximum = values.whereType<double>().fold<double>(0, math.max);
    final hasValues = values.any((v) => v != null);
    return Semantics(
      label:
          '$title. ${points.map((p) => '${p.label}: ${p.valueLabel}').join('. ')}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!hasValues)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(emptyLabel, textAlign: TextAlign.center),
            )
          else ...[
            Text(
              maximum.toStringAsFixed(
                maximum == maximum.roundToDouble() ? 0 : 1,
              ),
              style: theme.textTheme.labelSmall,
            ),
            SizedBox(
              height: 190,
              child: TweenAnimationBuilder<double>(
                key: ValueKey(Object.hashAll(values)),
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                builder: (context, factor, _) => CustomPaint(
                  painter: _ProgressPainter(
                    values,
                    maximum,
                    factor,
                    theme.colorScheme.primary,
                    theme.colorScheme.outlineVariant,
                  ),
                ),
              ),
            ),
            const Text('0'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    points.first.label,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
                if (points.length > 1) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      points.last.label,
                      style: theme.textTheme.labelSmall,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(
    this.values,
    this.maximum,
    this.factor,
    this.color,
    this.gridColor,
  );
  final List<double?> values;
  final double maximum, factor;
  final Color color, gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 6.0;
    final height = size.height - inset * 2;
    final width = size.width - inset * 2;
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = inset + height * i / 3;
      canvas.drawLine(Offset(inset, y), Offset(size.width - inset, y), grid);
    }
    final slot = width / values.length;
    final barWidth = math.min(32.0, slot * .72);
    final paint = Paint();
    final latest = values.lastIndexWhere((v) => v != null);
    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value == null || value <= 0 || maximum <= 0) continue;
      final x = inset + slot * (i + .5);
      final baseline = inset + height;
      final rect = Rect.fromLTRB(
        x - barWidth / 2,
        baseline - height * value / maximum * factor,
        x + barWidth / 2,
        baseline,
      );
      paint.color = i == latest ? color : Color.lerp(color, gridColor, .48)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.min(4.0, barWidth / 2)),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.values != values ||
      old.factor != factor ||
      old.color != color ||
      old.gridColor != gridColor;
}
