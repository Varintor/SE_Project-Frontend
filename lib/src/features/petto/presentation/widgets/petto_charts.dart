import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

class VitalGauge extends StatelessWidget {
  const VitalGauge({
    super.key,
    required this.value,
    required this.max,
    required this.color,
    required this.label,
    required this.unit,
    this.valueSize = 17,
    this.unitSize = 10,
    this.labelSize = 10,
  });

  final double value;
  final double max;
  final Color color;
  final String label;
  final String unit;
  final double valueSize;
  final double unitSize;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(color: color, value: value, max: max),
      child: Align(
        alignment: const Alignment(0, .36),
        child: SizedBox(
          width: 76,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value % 1 == 0
                    ? value.toStringAsFixed(0)
                    : value.toStringAsFixed(1),
                textAlign: TextAlign.center,
                style: PettoTextStyles.body(
                  PettoColors.ink0,
                  size: valueSize,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                unit,
                textAlign: TextAlign.center,
                style: PettoTextStyles.body(
                  PettoColors.ink2,
                  size: unitSize,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: PettoTextStyles.body(
                  PettoColors.ink3,
                  size: labelSize,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EcgStrip extends StatelessWidget {
  const EcgStrip({super.key, required this.color, this.height = 36});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _EcgPainter(color: color)),
    );
  }
}

class ActivityBars extends StatelessWidget {
  const ActivityBars({super.key, required this.data, required this.color});

  final List<PetHistoryPoint> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxValue = data.fold<int>(
      1,
      (previous, item) => math.max(previous, item.steps),
    );
    return SizedBox(
      height: 92,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((point) {
          final heightFactor = point.steps / maxValue;
          final isLast = point == data.last;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isLast)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '${(point.steps / 1000).toStringAsFixed(1)}k',
                        style: PettoTextStyles.body(
                          color,
                          size: 9,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    height: 18 + (heightFactor * 46),
                    decoration: BoxDecoration(
                      color: isLast ? color : PettoColors.cream2,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    point.day,
                    style: PettoTextStyles.body(
                      PettoColors.ink3,
                      size: 10,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class SparkLine extends StatelessWidget {
  const SparkLine({
    super.key,
    required this.values,
    required this.color,
    this.height = 72,
  });

  final List<int> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparkLinePainter(values: values, color: color),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.color, required this.value, required this.max});

  final Color color;
  final double value;
  final double max;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .34);
    final radius = math.min(size.width, size.height) * 0.26;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const start = math.pi * 1.1;
    const sweep = math.pi * 1.22;

    final track = Paint()
      ..color = color.withValues(alpha: .14)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 9;

    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 9;

    canvas.drawArc(rect, start, sweep, false, track);
    canvas.drawArc(
      rect,
      start,
      sweep * (value / max).clamp(0.0, 1.0),
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.max != max;
  }
}

class _EcgPainter extends CustomPainter {
  _EcgPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final points = <Offset>[
      Offset(0, mid),
      Offset(size.width * .10, mid),
      Offset(size.width * .16, size.height * .15),
      Offset(size.width * .22, size.height * .86),
      Offset(size.width * .28, mid),
      Offset(size.width * .40, mid),
      Offset(size.width * .45, size.height * .25),
      Offset(size.width * .50, size.height * .75),
      Offset(size.width * .55, mid),
      Offset(size.width * .68, mid),
      Offset(size.width * .73, size.height * .10),
      Offset(size.width * .79, size.height * .90),
      Offset(size.width * .85, mid),
      Offset(size.width, mid),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EcgPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _SparkLinePainter extends CustomPainter {
  _SparkLinePainter({required this.values, required this.color});

  final List<int> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }

    final maxValue = values.reduce(math.max).toDouble();
    final minValue = values.reduce(math.min).toDouble();
    final range = math.max(1, maxValue - minValue);

    Offset pointFor(int index) {
      final x = (index / (values.length - 1)) * size.width;
      final y =
          size.height -
          (((values[index] - minValue) / range) * (size.height - 18)) -
          9;
      return Offset(x, y);
    }

    final fillPath = Path()..moveTo(0, size.height);
    final linePath = Path();

    for (var i = 0; i < values.length; i++) {
      final point = pointFor(i);
      if (i == 0) {
        linePath.moveTo(point.dx, point.dy);
        fillPath.lineTo(point.dx, point.dy);
      } else {
        linePath.lineTo(point.dx, point.dy);
        fillPath.lineTo(point.dx, point.dy);
      }
    }

    fillPath
      ..lineTo(size.width, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(.22), color.withOpacity(0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);

    final last = pointFor(values.length - 1);
    canvas.drawCircle(last, 5, Paint()..color = PettoColors.white);
    canvas.drawCircle(last, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparkLinePainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.color != color;
  }
}
