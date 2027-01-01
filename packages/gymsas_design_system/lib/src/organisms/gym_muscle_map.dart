import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

enum GymMuscle {
  back,
  quads,
  shoulders,
  chest,
  hamstrings,
  glutes,
  calves,
  triceps,
  biceps,
  abs,
  traps,
  forearms,
  adductors,
  abductors,
  neck,
}

/// Front and back body figures shaded by weekly sets. Names and values are
/// repeated by the caller as text, so the drawing never carries meaning alone.
class GymMuscleMap extends StatelessWidget {
  const GymMuscleMap({
    super.key,
    required this.sets,
    required this.frontLabel,
    required this.backLabel,
    required this.legendLabels,
    this.selected,
    this.onSelected,
  }) : assert(legendLabels.length == 3);

  /// First number of weekly sets of the middle and strongest shades.
  static const int mediumFrom = 6;
  static const int highFrom = 12;

  final Map<GymMuscle, int> sets;
  final String frontLabel;
  final String backLabel;

  /// Labels of the three shades, from fewer to more sets.
  final List<String> legendLabels;
  final GymMuscle? selected;
  final ValueChanged<GymMuscle>? onSelected;

  static List<Color> shades(ColorScheme colors) => [
    for (final t in const [.25, .6, 1.0])
      Color.lerp(colors.primaryContainer, colors.primary, t)!,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = shades(theme.colorScheme);
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Row(
            children: [
              for (final back in const [false, true]) ...[
                if (back) const SizedBox(width: AppSpacing.large),
                Expanded(
                  child: Semantics(
                    image: true,
                    label: back ? backLabel : frontLabel,
                    child: AspectRatio(
                      aspectRatio: _BodyShapes.size.aspectRatio,
                      child: LayoutBuilder(
                        builder: (context, constraints) => GestureDetector(
                          excludeFromSemantics: true,
                          onTapUp: onSelected == null
                              ? null
                              : (details) => _select(
                                  details.localPosition,
                                  constraints.maxWidth / _BodyShapes.size.width,
                                  back,
                                ),
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _BodyPainter(
                              back: back,
                              sets: sets,
                              selected: selected,
                              shades: palette,
                              silhouette: theme.colorScheme.outlineVariant,
                              outline: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.medium,
          runSpacing: AppSpacing.xSmall,
          children: [
            for (final (index, label) in legendLabels.indexed)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: palette[index],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(label, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  void _select(Offset position, double scale, bool back) {
    if (scale <= 0) return;
    final point = position / scale;
    GymMuscle? nearest;
    // Small muscles are thinner than a fingertip.
    var distance = 14.0;
    for (final MapEntry(key: muscle, value: shapes) in _BodyShapes.of(
      back,
    ).entries) {
      if ((sets[muscle] ?? 0) <= 0) continue;
      for (final shape in shapes) {
        if (shape.contains(point)) return onSelected!(muscle);
        final bounds = shape.getBounds();
        final gap = Offset(
          (point.dx - point.dx.clamp(bounds.left, bounds.right)).toDouble(),
          (point.dy - point.dy.clamp(bounds.top, bounds.bottom)).toDouble(),
        ).distance;
        if (gap < distance) {
          distance = gap;
          nearest = muscle;
        }
      }
    }
    if (nearest != null) onSelected!(nearest);
  }
}

class _BodyPainter extends CustomPainter {
  const _BodyPainter({
    required this.back,
    required this.sets,
    required this.selected,
    required this.shades,
    required this.silhouette,
    required this.outline,
  });

  final bool back;
  final Map<GymMuscle, int> sets;
  final GymMuscle? selected;
  final List<Color> shades;
  final Color silhouette;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _BodyShapes.size.width);
    _BodyShapes.paintSilhouette(canvas, silhouette);
    for (final MapEntry(key: muscle, value: shapes) in _BodyShapes.of(
      back,
    ).entries) {
      final value = sets[muscle] ?? 0;
      if (value <= 0) continue;
      final fill = Paint()
        ..color =
            shades[value >= GymMuscleMap.highFrom
                ? 2
                : value >= GymMuscleMap.mediumFrom
                ? 1
                : 0];
      final border = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = muscle == selected ? outline : silhouette;
      for (final shape in shapes) {
        canvas
          ..drawPath(shape, fill)
          ..drawPath(shape, border);
      }
    }
  }

  @override
  bool shouldRepaint(_BodyPainter old) => true;
}

abstract final class _BodyShapes {
  static const size = Size(150, 306);

  static Map<GymMuscle, List<Path>> of(bool back) => back ? _back : _front;

  static final _shoulders = _both(_oval(41, 61, 11, 11));
  static final _upperArm = _both(_oval(33, 93, 7, 17, .24));
  static final _forearms = _both(_oval(25, 132, 6, 15, .24));

  static final Map<GymMuscle, List<Path>> _front = {
    GymMuscle.neck: [_rect(69, 33, 12, 11, 4)],
    GymMuscle.shoulders: _shoulders,
    GymMuscle.chest: _both(
      Path()
        ..moveTo(73, 57)
        ..quadraticBezierTo(60, 52, 53, 60)
        ..quadraticBezierTo(50, 80, 62, 84)
        ..quadraticBezierTo(73, 84, 73, 76)
        ..close(),
    ),
    GymMuscle.biceps: _upperArm,
    GymMuscle.forearms: _forearms,
    GymMuscle.abs: [_rect(62, 91, 26, 54, 9)],
    GymMuscle.quads: _both(_oval(58, 195, 10, 32)),
    GymMuscle.adductors: _both(_oval(70, 183, 4, 18)),
  };

  static final Map<GymMuscle, List<Path>> _back = {
    GymMuscle.shoulders: _shoulders,
    GymMuscle.back: _both(
      Path()
        ..moveTo(73, 62)
        ..lineTo(55, 60)
        ..quadraticBezierTo(50, 84, 60, 112)
        ..lineTo(73, 140)
        ..close(),
    ),
    GymMuscle.traps: [
      Path()
        ..moveTo(75, 38)
        ..lineTo(96, 54)
        ..lineTo(75, 70)
        ..lineTo(54, 54)
        ..close(),
    ],
    GymMuscle.triceps: _upperArm,
    GymMuscle.forearms: _forearms,
    GymMuscle.abductors: _both(_oval(50, 143, 5, 11)),
    GymMuscle.glutes: _both(_oval(61, 157, 12, 12)),
    GymMuscle.hamstrings: _both(_oval(60, 204, 11, 27)),
    GymMuscle.calves: _both(_oval(58, 260, 9, 21)),
  };

  static void paintSilhouette(Canvas canvas, Color color) {
    final fill = Paint()..color = color;
    Paint limb(double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final arm = Path()
      ..moveTo(40, 62)
      ..lineTo(29, 108)
      ..lineTo(21, 150);
    final leg = Path()
      ..moveTo(61, 166)
      ..lineTo(60, 225)
      ..lineTo(58, 288);
    final torso = Path()
      ..moveTo(48, 50)
      ..quadraticBezierTo(75, 40, 102, 50)
      ..lineTo(110, 72)
      ..lineTo(99, 122)
      ..lineTo(103, 162)
      ..lineTo(47, 162)
      ..lineTo(51, 122)
      ..lineTo(40, 72)
      ..close();
    canvas
      ..drawCircle(const Offset(75, 20), 14, fill)
      ..drawRect(const Rect.fromLTWH(68, 30, 14, 16), fill)
      ..drawPath(torso, fill)
      ..drawPath(torso, limb(4));
    for (final path in _both(arm)) {
      canvas.drawPath(path, limb(17));
    }
    for (final path in _both(leg)) {
      canvas.drawPath(path, limb(25));
    }
  }

  static Path _oval(
    double x,
    double y,
    double radiusX,
    double radiusY, [
    double angle = 0,
  ]) => (Path()..addOval(Rect.fromLTRB(-radiusX, -radiusY, radiusX, radiusY)))
      .transform((Matrix4.translationValues(x, y, 0)..rotateZ(angle)).storage);

  static Path _rect(double x, double y, double w, double h, double radius) =>
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
      );

  /// The figure is symmetric around its vertical axis.
  static List<Path> _both(Path left) => [
    left,
    left.transform(
      (Matrix4.translationValues(
        size.width,
        0,
        0,
      )..multiply(Matrix4.diagonal3Values(-1, 1, 1))).storage,
    ),
  ];
}
