import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A lattice of eight-pointed stars, each tied to its neighbours as the
/// tiles of a real one are, fading out towards [fade] of the height. The
/// brand's quiet background pattern (shared verse images, store art).
class StarLatticePainter extends CustomPainter {
  const StarLatticePainter(this.color, {this.cell = 64, this.fade = 0.62});

  final Color color;

  /// The distance between star centres.
  final double cell;

  /// Where (as a fraction of the height) the pattern has faded away; above 1
  /// it never quite does.
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, color.withValues(alpha: 0)],
        stops: [0, fade],
      ).createShader(Offset.zero & size);
    final r = cell * 0.30;
    Path square(Offset c, double angle) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = angle + i * math.pi / 2 + math.pi / 4;
        final p = c + Offset(math.cos(a), math.sin(a)) * r * math.sqrt2;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    for (var y = cell / 2; y < size.height + cell; y += cell) {
      for (var x = cell / 2; x < size.width + cell; x += cell) {
        final c = Offset(x, y);
        canvas
          ..drawPath(square(c, 0), paint)
          ..drawPath(square(c, math.pi / 4), paint)
          ..drawLine(
            c + Offset(r * 1.42, 0),
            c + Offset(cell - r * 1.42, 0),
            paint,
          )
          ..drawLine(
            c + Offset(0, r * 1.42),
            c + Offset(0, cell - r * 1.42),
            paint,
          );
      }
    }
  }

  @override
  bool shouldRepaint(StarLatticePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.cell != cell ||
      oldDelegate.fade != fade;
}
