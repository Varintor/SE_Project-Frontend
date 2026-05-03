import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/presentation/petto_formatters.dart';
import 'package:se_project_frontend/src/features/petto/presentation/widgets/petto_charts.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

extension PettoResponsiveX on BuildContext {
  double get pettoWidth => MediaQuery.sizeOf(this).width;
  bool get pettoCompact => pettoWidth < 380;
  bool get pettoExpanded => pettoWidth >= 700;

  double pettoSpace(double base) {
    final scale = (pettoWidth / 390).clamp(0.9, 1.18);
    return base * scale;
  }

  double pettoClamp(double value, {double? min, double? max}) {
    final scaled = pettoSpace(value);
    final lower = min ?? scaled;
    final upper = max ?? scaled;
    return scaled.clamp(lower, upper);
  }
}

class PettoViewport extends StatelessWidget {
  const PettoViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: PettoColors.cream0,
      child: SafeArea(child: child),
    );
  }
}

class SoftBlobs extends StatelessWidget {
  const SoftBlobs({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: Stack(children: children));
  }
}

class PettoReveal extends StatefulWidget {
  const PettoReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offset = const Offset(0, 18),
    this.beginScale = .98,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double beginScale;

  @override
  State<PettoReveal> createState() => _PettoRevealState();
}

class _PettoRevealState extends State<PettoReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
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
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final value = _curve.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              widget.offset.dx * (1 - value),
              widget.offset.dy * (1 - value),
            ),
            child: Transform.scale(
              scale: widget.beginScale + ((1 - widget.beginScale) * value),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class PettoBob extends StatefulWidget {
  const PettoBob({
    super.key,
    required this.child,
    this.offset = 7,
    this.duration = const Duration(milliseconds: 2800),
  });

  final Widget child;
  final double offset;
  final Duration duration;

  @override
  State<PettoBob> createState() => _PettoBobState();
}

class _PettoBobState extends State<PettoBob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _translate;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
    _translate = Tween<double>(
      begin: widget.offset,
      end: 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _translate,
      child: widget.child,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _translate.value),
          child: child,
        );
      },
    );
  }
}

class PettoButton extends StatelessWidget {
  const PettoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.fullWidth = false,
    this.outline = false,
    this.color = PettoColors.amber,
    this.foregroundColor,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;
  final bool outline;
  final Color color;
  final Color? foregroundColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fg =
        foregroundColor ??
        (outline
            ? color
            : (onPressed == null ? PettoColors.ink3 : PettoColors.white));
    final style = OutlinedButton.styleFrom(
      backgroundColor: outline
          ? Colors.transparent
          : (onPressed == null ? PettoColors.cream2 : color),
      foregroundColor: fg,
      side: BorderSide(
        color: onPressed == null ? PettoColors.cream3 : color,
        width: 1.6,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 18 : 22,
        vertical: compact ? 12 : 16,
      ),
      textStyle: PettoTextStyles.body(
        fg,
        size: compact ? 13 : 15,
        weight: FontWeight.w700,
      ),
    );

    final button = outline
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon == null
                ? const SizedBox.shrink()
                : Icon(icon, size: compact ? 16 : 18),
            label: Text(label),
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: onPressed == null ? PettoColors.cream2 : color,
              foregroundColor: fg,
              side: BorderSide(
                color: onPressed == null ? PettoColors.cream3 : color,
                width: 1.6,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 18 : 22,
                vertical: compact ? 12 : 16,
              ),
              textStyle: PettoTextStyles.body(
                fg,
                size: compact ? 13 : 15,
                weight: FontWeight.w700,
              ),
            ),
            icon: icon == null
                ? const SizedBox.shrink()
                : Icon(icon, size: compact ? 16 : 18),
            label: Text(label),
          );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: icon == null
          ? (outline
                ? OutlinedButton(
                    onPressed: onPressed,
                    style: style,
                    child: Text(label),
                  )
                : FilledButton(
                    onPressed: onPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: onPressed == null
                          ? PettoColors.cream2
                          : color,
                      foregroundColor: fg,
                      side: BorderSide(
                        color: onPressed == null ? PettoColors.cream3 : color,
                        width: 1.6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 18 : 22,
                        vertical: compact ? 12 : 16,
                      ),
                      textStyle: PettoTextStyles.body(
                        fg,
                        size: compact ? 13 : 15,
                        weight: FontWeight.w700,
                      ),
                    ),
                    child: Text(label),
                  ))
          : button,
    );
  }
}

class EyebrowText extends StatelessWidget {
  const EyebrowText(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: PettoTextStyles.label(PettoColors.ink3, spacing: 2),
    );
  }
}

class PettoPill extends StatelessWidget {
  const PettoPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor ?? foreground.withOpacity(.25),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: PettoTextStyles.body(
              foreground,
              size: 11,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final PetStatus status;

  @override
  Widget build(BuildContext context) {
    final color = petStatusColor(status);
    final background = status == PetStatus.healthy
        ? PettoColors.sagePale
        : PettoColors.terraPale;
    final border = status == PetStatus.healthy
        ? PettoColors.sageBorder
        : PettoColors.roseBorder;
    return PettoPill(
      label: petStatusLabel(status),
      background: background,
      foreground: color,
      borderColor: border,
      icon: Icons.circle,
    );
  }
}

class PetIllustration extends StatelessWidget {
  const PetIllustration({
    super.key,
    required this.type,
    required this.color,
    this.size = 96,
  });

  final PetType type;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: CustomPaint(
        painter: type == PetType.cat
            ? _CatIllustrationPainter(baseColor: color)
            : _DogIllustrationPainter(baseColor: color),
      ),
    );
  }
}

abstract class _PetIllustrationPainter extends CustomPainter {
  const _PetIllustrationPainter({required this.baseColor});

  final Color baseColor;

  Color get shadowColor =>
      Color.lerp(baseColor, PettoColors.ink0, .18) ?? baseColor;
  Color get bodyColor =>
      Color.lerp(baseColor, PettoColors.white, .08) ?? baseColor;
  Color get highlightColor =>
      Color.lerp(baseColor, PettoColors.white, .28) ?? PettoColors.white;
  Color get innerEarColor =>
      Color.lerp(baseColor, PettoColors.rosePale, .7) ?? PettoColors.rosePale;
  Color get muzzleColor =>
      Color.lerp(baseColor, PettoColors.white, .8) ?? PettoColors.white;
  Color get lineColor =>
      Color.lerp(PettoColors.ink0, baseColor, .15) ?? PettoColors.ink0;

  void drawEye(Canvas canvas, Offset center, Size size) {
    final sclera = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: size.width, height: size.height),
      Radius.circular(size.height),
    );
    canvas.drawRRect(
      sclera,
      Paint()..color = PettoColors.white.withValues(alpha: .96),
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy + (size.height * .06)),
      size.height * .22,
      Paint()..color = PettoColors.ink0,
    );
    canvas.drawCircle(
      Offset(center.dx + (size.width * .08), center.dy - (size.height * .16)),
      size.height * .07,
      Paint()..color = PettoColors.white,
    );
  }

  void drawBlush(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = PettoColors.rose.withValues(alpha: .12),
    );
  }

  @override
  bool shouldRepaint(covariant _PetIllustrationPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _DogIllustrationPainter extends _PetIllustrationPainter {
  const _DogIllustrationPainter({required super.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .5, h * .95),
        width: w * .44,
        height: h * .06,
      ),
      Paint()..color = shadowColor.withValues(alpha: .16),
    );

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * .5, h * .68),
        width: w * .38,
        height: h * .34,
      ),
      Radius.circular(w * .18),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()..color = bodyColor.withValues(alpha: .34),
    );

    final tail = Path()
      ..moveTo(w * .67, h * .64)
      ..quadraticBezierTo(w * .85, h * .5, w * .79, h * .78);
    canvas.drawPath(
      tail,
      Paint()
        ..color = bodyColor.withValues(alpha: .7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .055
        ..strokeCap = StrokeCap.round,
    );

    final earLeft = Path()
      ..moveTo(w * .34, h * .23)
      ..lineTo(w * .22, h * .11)
      ..quadraticBezierTo(w * .18, h * .25, w * .26, h * .37)
      ..quadraticBezierTo(w * .31, h * .35, w * .38, h * .30)
      ..close();
    final earRight = Path()
      ..moveTo(w * .66, h * .23)
      ..lineTo(w * .78, h * .11)
      ..quadraticBezierTo(w * .82, h * .25, w * .74, h * .37)
      ..quadraticBezierTo(w * .69, h * .35, w * .62, h * .30)
      ..close();
    canvas.drawPath(earLeft, Paint()..color = baseColor.withValues(alpha: .94));
    canvas.drawPath(
      earRight,
      Paint()..color = baseColor.withValues(alpha: .94),
    );
    final earInsetPaint = Paint()..color = innerEarColor.withValues(alpha: .72);
    canvas.drawPath(
      Path()
        ..moveTo(w * .33, h * .22)
        ..lineTo(w * .255, h * .145)
        ..quadraticBezierTo(w * .245, h * .24, w * .295, h * .31)
        ..close(),
      earInsetPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * .67, h * .22)
        ..lineTo(w * .745, h * .145)
        ..quadraticBezierTo(w * .755, h * .24, w * .705, h * .31)
        ..close(),
      earInsetPaint,
    );

    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * .5, h * .34),
        width: w * .50,
        height: h * .35,
      ),
      Radius.circular(w * .18),
    );
    canvas.drawShadow(
      Path()..addRRect(headRect),
      shadowColor.withValues(alpha: .2),
      14,
      false,
    );
    canvas.drawRRect(headRect, Paint()..color = baseColor);

    final headHighlight = Rect.fromCenter(
      center: Offset(w * .42, h * .28),
      width: w * .14,
      height: h * .075,
    );
    canvas.drawOval(
      headHighlight,
      Paint()..color = highlightColor.withValues(alpha: .35),
    );

    final muzzle = Path()
      ..moveTo(w * .39, h * .44)
      ..quadraticBezierTo(w * .50, h * .40, w * .61, h * .44)
      ..quadraticBezierTo(w * .62, h * .56, w * .50, h * .61)
      ..quadraticBezierTo(w * .38, h * .56, w * .39, h * .44);
    canvas.drawPath(
      muzzle,
      Paint()..color = muzzleColor.withValues(alpha: .97),
    );

    drawEye(canvas, Offset(w * .42, h * .33), Size(w * .07, h * .055));
    drawEye(canvas, Offset(w * .58, h * .33), Size(w * .07, h * .055));
    canvas.drawCircle(
      Offset(w * .37, h * .45),
      w * .032,
      Paint()..color = PettoColors.rose.withValues(alpha: .08),
    );
    canvas.drawCircle(
      Offset(w * .63, h * .45),
      w * .032,
      Paint()..color = PettoColors.rose.withValues(alpha: .08),
    );

    final nose = Path()
      ..moveTo(w * .5, h * .43)
      ..lineTo(w * .46, h * .48)
      ..quadraticBezierTo(w * .5, h * .51, w * .54, h * .48)
      ..close();
    canvas.drawPath(nose, Paint()..color = lineColor.withValues(alpha: .85));
    canvas.drawLine(
      Offset(w * .5, h * .48),
      Offset(w * .5, h * .53),
      Paint()
        ..color = lineColor.withValues(alpha: .72)
        ..strokeWidth = w * .012
        ..strokeCap = StrokeCap.round,
    );

    final mouth = Path()
      ..moveTo(w * .5, h * .53)
      ..quadraticBezierTo(w * .475, h * .57, w * .44, h * .565)
      ..moveTo(w * .5, h * .53)
      ..quadraticBezierTo(w * .525, h * .57, w * .56, h * .565);
    canvas.drawPath(
      mouth,
      Paint()
        ..color = lineColor.withValues(alpha: .72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .014
        ..strokeCap = StrokeCap.round,
    );

    final browPaint = Paint()
      ..color = lineColor.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .012
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * .42, h * .305),
        width: w * .10,
        height: h * .045,
      ),
      math.pi * 1.05,
      math.pi * .7,
      false,
      browPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * .58, h * .305),
        width: w * .10,
        height: h * .045,
      ),
      math.pi * 1.25,
      math.pi * .7,
      false,
      browPaint,
    );

    final chest = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * .5, h * .70),
        width: w * .18,
        height: h * .18,
      ),
      Radius.circular(w * .08),
    );
    canvas.drawRRect(
      chest,
      Paint()..color = muzzleColor.withValues(alpha: .88),
    );

    final pawPaint = Paint()..color = bodyColor.withValues(alpha: .76);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * .41, h * .84),
          width: w * .11,
          height: h * .08,
        ),
        Radius.circular(w * .05),
      ),
      pawPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * .59, h * .84),
          width: w * .11,
          height: h * .08,
        ),
        Radius.circular(w * .05),
      ),
      pawPaint,
    );
  }
}

class _CatIllustrationPainter extends _PetIllustrationPainter {
  const _CatIllustrationPainter({required super.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .5, h * .95),
        width: w * .42,
        height: h * .055,
      ),
      Paint()..color = shadowColor.withValues(alpha: .16),
    );

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * .5, h * .69),
        width: w * .34,
        height: h * .34,
      ),
      Radius.circular(w * .18),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()..color = bodyColor.withValues(alpha: .38),
    );

    final tail = Path()
      ..moveTo(w * .65, h * .67)
      ..quadraticBezierTo(w * .84, h * .56, w * .76, h * .32)
      ..quadraticBezierTo(w * .72, h * .22, w * .66, h * .28);
    canvas.drawPath(
      tail,
      Paint()
        ..color = bodyColor.withValues(alpha: .82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .05
        ..strokeCap = StrokeCap.round,
    );

    final earLeft = Path()
      ..moveTo(w * .34, h * .20)
      ..lineTo(w * .24, h * .05)
      ..lineTo(w * .43, h * .18)
      ..close();
    final earRight = Path()
      ..moveTo(w * .66, h * .20)
      ..lineTo(w * .76, h * .05)
      ..lineTo(w * .57, h * .18)
      ..close();
    canvas.drawPath(earLeft, Paint()..color = baseColor);
    canvas.drawPath(earRight, Paint()..color = baseColor);
    canvas.drawPath(
      Path()
        ..moveTo(w * .35, h * .18)
        ..lineTo(w * .28, h * .08)
        ..lineTo(w * .41, h * .16)
        ..close(),
      Paint()..color = innerEarColor,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * .65, h * .18)
        ..lineTo(w * .72, h * .08)
        ..lineTo(w * .59, h * .16)
        ..close(),
      Paint()..color = innerEarColor,
    );

    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * .5, h * .34),
        width: w * .50,
        height: h * .34,
      ),
      Radius.circular(w * .22),
    );
    canvas.drawShadow(
      Path()..addRRect(headRect),
      shadowColor.withValues(alpha: .18),
      14,
      false,
    );
    canvas.drawRRect(headRect, Paint()..color = baseColor);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * .44, h * .28),
        width: w * .14,
        height: h * .08,
      ),
      Paint()..color = highlightColor.withValues(alpha: .28),
    );

    final muzzle = Path()
      ..moveTo(w * .42, h * .48)
      ..quadraticBezierTo(w * .5, h * .42, w * .58, h * .48)
      ..quadraticBezierTo(w * .54, h * .57, w * .5, h * .58)
      ..quadraticBezierTo(w * .46, h * .57, w * .42, h * .48);
    canvas.drawPath(
      muzzle,
      Paint()..color = muzzleColor.withValues(alpha: .96),
    );

    drawEye(canvas, Offset(w * .41, h * .35), Size(w * .075, h * .082));
    drawEye(canvas, Offset(w * .59, h * .35), Size(w * .075, h * .082));
    drawBlush(canvas, Offset(w * .33, h * .48), w * .038);
    drawBlush(canvas, Offset(w * .67, h * .48), w * .038);

    final nose = Path()
      ..moveTo(w * .5, h * .47)
      ..lineTo(w * .468, h * .50)
      ..lineTo(w * .532, h * .50)
      ..close();
    canvas.drawPath(
      nose,
      Paint()..color = PettoColors.rose.withValues(alpha: .82),
    );

    final mouth = Path()
      ..moveTo(w * .5, h * .50)
      ..quadraticBezierTo(w * .485, h * .54, w * .45, h * .54)
      ..moveTo(w * .5, h * .50)
      ..quadraticBezierTo(w * .515, h * .54, w * .55, h * .54);
    canvas.drawPath(
      mouth,
      Paint()
        ..color = lineColor.withValues(alpha: .68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .014
        ..strokeCap = StrokeCap.round,
    );

    final whiskerPaint = Paint()
      ..color = lineColor.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .01
      ..strokeCap = StrokeCap.round;
    for (final y in [h * .47, h * .51]) {
      canvas.drawLine(
        Offset(w * .23, y),
        Offset(w * .38, y + h * .01),
        whiskerPaint,
      );
      canvas.drawLine(
        Offset(w * .77, y),
        Offset(w * .62, y + h * .01),
        whiskerPaint,
      );
    }

    final chest = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * .5, h * .71),
        width: w * .14,
        height: h * .18,
      ),
      Radius.circular(w * .07),
    );
    canvas.drawRRect(
      chest,
      Paint()..color = muzzleColor.withValues(alpha: .86),
    );

    final pawPaint = Paint()..color = bodyColor.withValues(alpha: .8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * .42, h * .84),
          width: w * .10,
          height: h * .07,
        ),
        Radius.circular(w * .05),
      ),
      pawPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * .58, h * .84),
          width: w * .10,
          height: h * .07,
        ),
        Radius.circular(w * .05),
      ),
      pawPaint,
    );
  }
}

class PetAvatar extends StatelessWidget {
  const PetAvatar({
    super.key,
    required this.pet,
    this.size = 52,
    this.showCameraBadge = false,
  });

  final PetProfile pet;
  final double size;
  final bool showCameraBadge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.06,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.center,
            child: PetIllustration(
              type: pet.type,
              color: pet.accentColor,
              size: size,
            ),
          ),
          if (showCameraBadge)
            Positioned(
              right: -2,
              bottom: 0,
              child: Container(
                width: math.max(24, size * .30),
                height: math.max(24, size * .30),
                decoration: BoxDecoration(
                  color: PettoColors.amber,
                  shape: BoxShape.circle,
                  border: Border.all(color: PettoColors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: PettoColors.amber.withOpacity(.35),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  size: 13,
                  color: PettoColors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PetSelectorChip extends StatelessWidget {
  const PetSelectorChip({
    super.key,
    required this.pet,
    required this.selected,
    required this.onTap,
  });

  final PetProfile pet;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typeLabel = pet.type == PetType.dog ? 'Dog' : 'Cat';
    final statusColor = pet.status == PetStatus.healthy
        ? PettoColors.sage
        : PettoColors.terra;
    final borderColor =
        Color.lerp(PettoColors.cream2, pet.accentColor, selected ? .28 : .12) ??
        PettoColors.cream2;
    final iconSurface =
        Color.lerp(PettoColors.white, pet.accentColor, selected ? .18 : .12) ??
        PettoColors.white;
    final backgroundTop = selected
        ? Color.lerp(PettoColors.white, pet.accentColor, .05) ??
              PettoColors.white
        : PettoColors.white;
    final backgroundBottom = selected
        ? Color.lerp(PettoColors.cream1, pet.accentColor, .07) ??
              PettoColors.cream1
        : PettoColors.cream1;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        scale: selected ? 1.015 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [backgroundTop, backgroundBottom],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: borderColor.withValues(alpha: selected ? .9 : .72),
              width: selected ? 1.4 : 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? pet.accentColor.withValues(alpha: .12)
                    : PettoColors.ink0.withValues(alpha: .045),
                blurRadius: selected ? 16 : 12,
                offset: Offset(0, selected ? 6 : 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: borderColor.withValues(alpha: .34),
                    width: 1.2,
                  ),
                ),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: selected
                        ? PettoBob(
                            offset: 1.6,
                            duration: const Duration(milliseconds: 1800),
                            child: PetIllustration(
                              type: pet.type,
                              color: pet.accentColor,
                              size: 20,
                            ),
                          )
                        : PetIllustration(
                            type: pet.type,
                            color: pet.accentColor,
                            size: 20,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    style: PettoTextStyles.body(
                      selected ? PettoColors.ink1 : PettoColors.ink2,
                      size: 14,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: .8),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        typeLabel,
                        style: PettoTextStyles.body(
                          selected ? PettoColors.ink3 : PettoColors.ink3,
                          size: 10,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (selected) ...[
                const SizedBox(width: 10),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 220),
                  opacity: selected ? 1 : 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: PettoColors.white.withValues(alpha: .82),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: borderColor.withValues(alpha: .35),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: pet.accentColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class PetCard extends StatelessWidget {
  const PetCard({super.key, required this.pet, required this.onTap});

  final PetProfile pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardWidth = context.pettoClamp(208, min: 172, max: 228);
    final avatarSize = context.pettoClamp(84, min: 72, max: 92);
    final cardRadius = BorderRadius.circular(24);
    return PettoReveal(
      delay: const Duration(milliseconds: 120),
      child: InkWell(
        onTap: onTap,
        borderRadius: cardRadius,
        child: Ink(
          width: cardWidth,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PettoColors.white,
                Color.lerp(PettoColors.cream1, pet.accentColor, .06) ??
                    PettoColors.cream1,
              ],
            ),
            borderRadius: cardRadius,
            border: Border.all(
              color:
                  Color.lerp(PettoColors.cream2, pet.accentColor, .18) ??
                  PettoColors.cream2,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: pet.accentColor.withValues(alpha: .09),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              const BoxShadow(
                color: PettoColors.shadow,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: cardRadius,
                    border: Border.all(
                      color: PettoColors.white.withValues(alpha: .92),
                      width: 1,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -18,
                top: 24,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pet.accentColor.withValues(alpha: .07),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: 0,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        pet.accentColor,
                        pet.accentColor.withValues(alpha: .62),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pet.name,
                                style: PettoTextStyles.heading(
                                  PettoColors.ink0,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${pet.breed} · ${pet.age} yrs',
                                style: PettoTextStyles.body(
                                  PettoColors.ink2,
                                  size: 11,
                                  weight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(status: pet.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                    PetAvatar(pet: pet, size: avatarSize),
                    const SizedBox(height: 8),
                    EcgStrip(color: pet.accentColor, height: 30),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          size: 13,
                          color: pet.accentColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${pet.heartRate} bpm',
                          style: PettoTextStyles.body(
                            pet.accentColor,
                            size: 13,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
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
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(.16), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: PettoTextStyles.body(
                    PettoColors.ink0,
                    size: 22,
                    weight: FontWeight.w800,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: PettoTextStyles.body(
                      PettoColors.ink2,
                      size: 11,
                      weight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: PettoTextStyles.label(
              PettoColors.ink2,
              size: 10,
              spacing: .8,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: PettoColors.ink3),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              style: PettoTextStyles.body(
                PettoColors.ink2,
                size: 13,
                weight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: PettoTextStyles.body(
              PettoColors.ink0,
              size: 13,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class EventTile extends StatelessWidget {
  const EventTile({super.key, required this.event, this.trailing, this.onTap});

  final PetEvent event;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = eventTypeColor(event.type);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PettoColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PettoColors.cream2, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: PettoColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: eventTypeSurface(event.type),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(eventTypeIcon(event.type), color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: PettoTextStyles.body(
                      PettoColors.ink0,
                      size: 14,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${event.time} · ${event.petName}',
                    style: PettoTextStyles.body(
                      PettoColors.ink2,
                      size: 12,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: PettoColors.ink3,
                ),
          ],
        ),
      ),
    );
  }
}

class MapCard extends StatelessWidget {
  const MapCard({super.key, required this.pet});

  final PetProfile pet;

  @override
  Widget build(BuildContext context) {
    return PettoReveal(
      delay: const Duration(milliseconds: 320),
      child: Container(
        height: 148,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [PettoColors.sagePale, PettoColors.amberPale],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter())),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PettoBob(
                    offset: 2,
                    duration: const Duration(milliseconds: 2200),
                    child: PetAvatar(pet: pet, size: 44),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: PettoColors.white.withOpacity(.92),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: PettoColors.shadow,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      pet.location,
                      style: PettoTextStyles.body(
                        PettoColors.ink1,
                        size: 12,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const PettoPill(
                    label: 'Safe zone',
                    background: PettoColors.sagePale,
                    foreground: PettoColors.sage,
                    borderColor: PettoColors.sageBorder,
                    icon: Icons.circle,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 14,
              right: 16,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: PettoColors.terra,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: PettoColors.terra.withOpacity(.26),
                      blurRadius: 10,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PettoBottomNav extends StatelessWidget {
  const PettoBottomNav({
    super.key,
    required this.currentTab,
    required this.onSelect,
  });

  final PettoAppTab currentTab;
  final ValueChanged<PettoAppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = <(PettoAppTab, IconData, String)>[
      (PettoAppTab.home, Icons.home_rounded, 'Home'),
      (PettoAppTab.health, Icons.favorite_border_rounded, 'Health'),
      (PettoAppTab.calendar, Icons.event_rounded, 'Calendar'),
      (PettoAppTab.aiCare, Icons.chat_bubble_outline_rounded, 'AI Care'),
      (PettoAppTab.vets, Icons.search_rounded, 'Vets'),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: PettoColors.white.withOpacity(.96),
        border: const Border(
          top: BorderSide(color: PettoColors.cream2, width: 1.4),
        ),
        boxShadow: const [
          BoxShadow(
            color: PettoColors.shadow,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 20),
        child: Row(
          children: items.map((item) {
            final active = currentTab == item.$1;
            return Expanded(
              child: InkWell(
                onTap: () => onSelect(item.$1),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: active ? 18 : 8,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? PettoColors.amber.withValues(alpha: .46)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: active
                              ? PettoColors.amberPale
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: PettoColors.amber.withValues(
                                      alpha: .16,
                                    ),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 180),
                          scale: active ? 1.08 : 1,
                          child: Icon(
                            item.$2,
                            color: active
                                ? PettoColors.amber
                                : PettoColors.ink3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: PettoTextStyles.body(
                          active ? PettoColors.amber : PettoColors.ink3,
                          size: 10,
                          weight: active ? FontWeight.w700 : FontWeight.w500,
                        ),
                        child: Text(item.$3),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class HealthSummaryCard extends StatelessWidget {
  const HealthSummaryCard({super.key, required this.pet});

  final PetProfile pet;

  @override
  Widget build(BuildContext context) {
    final compact = context.pettoCompact;
    return PettoReveal(
      delay: const Duration(milliseconds: 180),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: PettoColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: PettoColors.cream2, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: PettoColors.shadow,
              blurRadius: 18,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                PetAvatar(pet: pet, size: 40),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${pet.name}'s vitals",
                        style: PettoTextStyles.heading(
                          PettoColors.ink0,
                          size: 15,
                        ),
                      ),
                      Text(
                        'Live · synced just now',
                        style: PettoTextStyles.body(
                          PettoColors.ink3,
                          size: 11,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const PettoPill(
                  label: 'Live',
                  background: PettoColors.amberPale,
                  foreground: PettoColors.amber,
                  borderColor: PettoColors.amberLight,
                  icon: Icons.circle,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 10,
                vertical: compact ? 8 : 10,
              ),
              decoration: BoxDecoration(
                color: PettoColors.cream0,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: compact ? 128 : 136,
                      child: VitalGauge(
                        value: pet.heartRate.toDouble(),
                        max: 200,
                        color: PettoColors.terra,
                        label: 'Heart',
                        unit: 'bpm',
                        valueSize: compact ? 15 : 17,
                        unitSize: compact ? 9 : 10,
                        labelSize: compact ? 9 : 10,
                      ),
                    ),
                  ),
                  _VitalsDivider(color: PettoColors.terra),
                  Expanded(
                    child: SizedBox(
                      height: compact ? 128 : 136,
                      child: VitalGauge(
                        value: (pet.steps / 100).roundToDouble(),
                        max: 80,
                        color: PettoColors.amber,
                        label: 'Steps',
                        unit: 'x100',
                        valueSize: compact ? 15 : 17,
                        unitSize: compact ? 9 : 10,
                        labelSize: compact ? 9 : 10,
                      ),
                    ),
                  ),
                  _VitalsDivider(color: PettoColors.amber),
                  Expanded(
                    child: SizedBox(
                      height: compact ? 128 : 136,
                      child: VitalGauge(
                        value: pet.temperature,
                        max: 42,
                        color: PettoColors.sage,
                        label: 'Temp',
                        unit: '°C',
                        valueSize: compact ? 15 : 17,
                        unitSize: compact ? 9 : 10,
                        labelSize: compact ? 9 : 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            EcgStrip(color: pet.accentColor),
          ],
        ),
      ),
    );
  }
}

class _VitalsDivider extends StatelessWidget {
  const _VitalsDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 72,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: color.withValues(alpha: .12),
    );
  }
}

class WeeklyActivityCard extends StatelessWidget {
  const WeeklyActivityCard({super.key, required this.pet});

  final PetProfile pet;

  @override
  Widget build(BuildContext context) {
    return PettoReveal(
      delay: const Duration(milliseconds: 240),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: PettoColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: PettoColors.cream2, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: PettoColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Weekly Activity',
                    style: PettoTextStyles.heading(PettoColors.ink0, size: 15),
                  ),
                ),
                PettoPill(
                  label: pet.name,
                  background: PettoColors.amberPale,
                  foreground: PettoColors.amber,
                  borderColor: PettoColors.amberLight,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ActivityBars(data: pet.history, color: pet.accentColor),
          ],
        ),
      ),
    );
  }
}

class HistoryChartCard extends StatelessWidget {
  const HistoryChartCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.chart,
    this.bottomLabels,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Widget chart;
  final List<String>? bottomLabels;

  @override
  Widget build(BuildContext context) {
    return PettoReveal(
      delay: const Duration(milliseconds: 280),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: PettoColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: PettoColors.cream2, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: PettoColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 7),
                Text(
                  title,
                  style: PettoTextStyles.heading(PettoColors.ink0, size: 15),
                ),
              ],
            ),
            const SizedBox(height: 14),
            chart,
            if (bottomLabels != null) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: bottomLabels!
                    .map(
                      (label) => Text(
                        label,
                        style: PettoTextStyles.body(
                          PettoColors.ink3,
                          size: 10,
                          weight: FontWeight.w600,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = PettoColors.sage.withOpacity(.12);
    for (double x = 12; x < size.width; x += 24) {
      for (double y = 12; y < size.height; y += 24) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }

    final wave = Paint()
      ..color = PettoColors.sage.withOpacity(.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..moveTo(0, size.height * .52)
      ..quadraticBezierTo(
        size.width * .22,
        size.height * .20,
        size.width * .42,
        size.height * .52,
      )
      ..quadraticBezierTo(
        size.width * .68,
        size.height * .84,
        size.width * .92,
        size.height * .50,
      );
    canvas.drawPath(path, wave);

    final circlePaint = Paint()..color = PettoColors.sage.withOpacity(.06);
    canvas.drawCircle(
      Offset(size.width * .74, size.height * .56),
      36,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
