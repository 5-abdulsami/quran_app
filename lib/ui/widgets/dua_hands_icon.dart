import 'package:flutter/material.dart';

/// Two hands raised in dua, which Material has no icon for. Sized and coloured
/// by the surrounding [IconTheme], like an [Icon].
class DuaHandsIcon extends StatelessWidget {
  const DuaHandsIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _HandsPainter(theme.color ?? Theme.of(context).primaryColor),
    );
  }
}

class _HandsPainter extends CustomPainter {
  _HandsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // The left hand seen from the palm: wrist, outer edge, fingertips, then
    // the thumb's side down to the wrist.
    final hand = Path()
      ..moveTo(6.6, 21)
      ..lineTo(6.6, 18.6)
      ..cubicTo(4.2, 16.8, 2.6, 14.6, 2.6, 11.6)
      ..lineTo(2.6, 5.4)
      ..arcToPoint(const Offset(5.8, 5.4), radius: const Radius.circular(1.6))
      ..lineTo(5.8, 10.4)
      ..moveTo(5.8, 10.6)
      ..arcToPoint(const Offset(8.4, 9.6), radius: const Radius.circular(1.5))
      ..lineTo(10.2, 12)
      ..cubicTo(10.8, 12.9, 11, 13.8, 11, 14.8)
      ..lineTo(11, 21);
    canvas
      ..drawPath(hand, line)
      ..translate(24, 0)
      ..scale(-1, 1)
      ..drawPath(hand, line);
  }

  @override
  bool shouldRepaint(_HandsPainter old) => old.color != color;
}
