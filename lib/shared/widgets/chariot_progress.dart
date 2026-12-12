import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// The journey as a road: one checkpoint per step, the chariot at the
/// borrower's step, the college at the end.
class ChariotProgress extends StatelessWidget {
  const ChariotProgress({
    super.key,
    required this.steps,
    required this.completed,
    required this.current,
    required this.semanticLabel,
    this.compact = false,
  });

  final int steps;
  final Set<int> completed;
  final int current;
  final String semanticLabel;

  /// Shorter variant for the question screen header.
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: true,
    child: SizedBox(
      height: compact ? 50 : 70,
      width: double.infinity,
      // The chariot rolls whenever [current] changes.
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: current.toDouble()),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
        builder: (_, position, _) => CustomPaint(
          painter: _RoadPainter(steps, completed, current, position, compact ? 0.8 : 1),
        ),
      ),
    ),
  );
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.steps, this.completed, this.current, this.position, this.scale);

  final int steps;
  final Set<int> completed;
  final int current;

  /// Chariot position in steps, fractional while it rolls.
  final double position;
  final double scale;

  static const _start = 14.0;
  static const _endGap = 36.0;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 22 * scale;
    final end = size.width - _endGap;
    double x(int i) => _start + (end - _start) / (steps - 1) * i;
    final at = current.clamp(0, steps - 1);
    final pos = position.clamp(0, steps - 1).toDouble();
    final px = _start + (end - _start) / (steps - 1) * pos;

    final road = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(_start, y), Offset(end, y), road..color = AppColors.border);
    if (pos > 0) canvas.drawLine(Offset(_start, y), Offset(px, y), road..color = AppColors.saffron);

    for (var i = 0; i < steps; i++) {
      _checkpoint(canvas, Offset(x(i), y), done: completed.contains(i), current: i == at);
    }
    _college(canvas, Offset(size.width - 26, y - 18));
    _chariot(canvas, Offset(px - 15 * scale, y - 36 * scale));
  }

  void _checkpoint(Canvas canvas, Offset c, {required bool done, required bool current}) {
    if (done && !current) {
      canvas.drawCircle(c, 8, Paint()..color = AppColors.saffron);
      final tick = Path()
        ..moveTo(c.dx - 4, c.dy)
        ..lineTo(c.dx - 1, c.dy + 3)
        ..lineTo(c.dx + 4, c.dy - 3);
      canvas.drawPath(tick, _stroke(Colors.white, 2));
    } else if (current) {
      canvas.drawCircle(c, 8, Paint()..color = Colors.white);
      canvas.drawCircle(c, 6.5, _stroke(AppColors.saffron, 3));
    } else {
      canvas.drawCircle(c, 6, Paint()..color = AppColors.border);
    }
  }

  /// Saffron cart, blue flag, two wheels (from the design's SVG).
  void _chariot(Canvas canvas, Offset origin) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    final body = Path()
      ..moveTo(4, 18)
      ..lineTo(26, 18)
      ..lineTo(22, 8)
      ..lineTo(10, 8)
      ..close();
    canvas.drawPath(body, Paint()..color = AppColors.saffron);
    final flag = Path()
      ..moveTo(14, 8)
      ..lineTo(14, 0)
      ..lineTo(22, 3)
      ..lineTo(14, 6);
    canvas.drawPath(flag, Paint()..color = AppColors.primary);
    for (final cx in [9.0, 23.0]) {
      canvas.drawCircle(Offset(cx, 22), 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(cx, 22), 4.5, _stroke(AppColors.ink, 2));
    }
    canvas.restore();
  }

  /// A small building with a pitched roof.
  void _college(Canvas canvas, Offset origin) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    final roof = Path()
      ..moveTo(0, 8)
      ..lineTo(10, 2)
      ..lineTo(20, 8);
    canvas.drawPath(roof, _stroke(AppColors.ink, 2));
    canvas.drawRect(const Rect.fromLTWH(3, 9, 14, 10), _stroke(AppColors.ink, 2));
    canvas.restore();
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.position != position ||
      old.current != current ||
      old.steps != steps ||
      !setEquals(old.completed, completed);
}
