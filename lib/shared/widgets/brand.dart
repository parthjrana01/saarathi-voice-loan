import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// The chariot-wheel logo from the role screen.
class SaarathiLogo extends StatelessWidget {
  const SaarathiLogo({super.key, this.size = 40, this.color = AppColors.saffron});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _WheelPainter(color),
  );
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 40;
    final c = Offset(20 * s, 20 * s);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * s;
    canvas.drawCircle(c, 18 * s, paint);
    paint.strokeWidth = 2 * s;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a)) * 16 * s;
      canvas.drawLine(c - d, c + d, paint);
    }
    canvas.drawCircle(c, 4 * s, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) => oldDelegate.color != color;
}

/// Static "Saarathi" guide face, drawn from the Question screen's SVG.
class GuideAvatar extends StatelessWidget {
  const GuideAvatar({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Saarathi',
    image: true,
    child: CustomPaint(size: Size.square(size), painter: _GuidePainter()),
  );
}

class _GuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;
    canvas.scale(s);
    canvas.drawCircle(const Offset(32, 32), 31, Paint()..color = AppColors.saffronTint);
    final turban = Path()
      ..moveTo(14, 30)
      ..cubicTo(14, 18, 22, 11, 32, 11)
      ..cubicTo(42, 11, 50, 18, 50, 30)
      ..cubicTo(46, 26, 40, 24, 32, 24)
      ..cubicTo(24, 24, 18, 26, 14, 30)
      ..close();
    canvas.drawPath(turban, Paint()..color = AppColors.saffron);
    canvas.drawCircle(const Offset(44, 17), 4, Paint()..color = AppColors.primary);
    canvas.drawCircle(const Offset(32, 36), 13, Paint()..color = const Color(0xFFC98E62));
    final ink = Paint()..color = AppColors.ink;
    canvas.drawCircle(const Offset(27, 34), 1.8, ink);
    canvas.drawCircle(const Offset(37, 34), 1.8, ink);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(32, 42), width: 7, height: 5),
      ink,
    );
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) => false;
}
