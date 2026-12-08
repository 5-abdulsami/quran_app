import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/theme/app_theme.dart';

/// The compass rose, turned so north points north, with the Kaaba marked at
/// the Qibla bearing and a fixed pointer for where the phone faces.
class QiblaDial extends StatelessWidget {
  const QiblaDial({
    required this.size,
    required this.heading,
    required this.bearing,
    required this.aligned,
    super.key,
  });

  final double size;
  final double heading;
  final double bearing;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.quranColors;
    final accent = aligned ? scheme.primary : colors.ornament;
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size + 18,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 18,
              child: AnimatedRotation(
                turns: -heading / 360,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                child: CustomPaint(
                  size: Size.square(size),
                  painter: _DialPainter(
                    bearing: bearing,
                    face: scheme.surface,
                    ring: accent,
                    ticks: scheme.onSurfaceVariant,
                    north: scheme.error,
                    label: scheme.onSurface,
                    needle: scheme.primary,
                    gold: colors.ornament,
                  ),
                ),
              ),
            ),
            // The Kaaba, in the middle and always upright.
            Positioned(
              top: 18 + size / 2 - size * 0.18,
              child: CustomPaint(
                size: Size.square(size * 0.36),
                painter: _KaabaPainter(
                  backdrop: scheme.surfaceContainerHigh,
                  gold: colors.ornament,
                ),
              ),
            ),
            // Where the phone points.
            CustomPaint(
              size: const Size(22, 20),
              painter: _PointerPainter(accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.bearing,
    required this.face,
    required this.ring,
    required this.ticks,
    required this.north,
    required this.label,
    required this.needle,
    required this.gold,
  });

  final double bearing;
  final Color face;
  final Color ring;
  final Color ticks;
  final Color north;
  final Color label;
  final Color needle;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    // Face and ring.
    canvas.drawCircle(c, r - 2, Paint()..color = face);
    canvas.drawCircle(
      c,
      r - 3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = ring,
    );

    // Ticks: every 5°, longer every 30°.
    final tick = Paint()
      ..color = ticks
      ..strokeCap = StrokeCap.round;
    for (var d = 0; d < 360; d += 5) {
      final major = d % 30 == 0;
      final a = (d - 90) * math.pi / 180;
      final outer = r - 12;
      final inner = outer - (major ? 12 : 6);
      tick.strokeWidth = major ? 2 : 1;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * inner,
        c + Offset(math.cos(a), math.sin(a)) * outer,
        tick,
      );
    }

    // N E S W.
    for (final (d, text) in [(0, 'N'), (90, 'E'), (180, 'S'), (270, 'W')]) {
      final a = (d - 90) * math.pi / 180;
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: d == 0 ? north : label,
            fontSize: r * 0.11,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at = c + Offset(math.cos(a), math.sin(a)) * (r - 42);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(d * math.pi / 180);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }

    // The needle: from the Kaaba in the middle out to the Qibla.
    final q = (bearing - 90) * math.pi / 180;
    final dir = Offset(math.cos(q), math.sin(q));
    final normal = Offset(-dir.dy, dir.dx);
    final start = c + dir * (r * 0.40);
    final tip = c + dir * (r - 48);
    final head = r * 0.06;
    canvas.drawLine(
      start,
      tip - dir * head,
      Paint()
        ..color = needle
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(
          (tip - dir * head * 1.6 + normal * head).dx,
          (tip - dir * head * 1.6 + normal * head).dy,
        )
        ..lineTo(
          (tip - dir * head * 1.6 - normal * head).dx,
          (tip - dir * head * 1.6 - normal * head).dy,
        )
        ..close(),
      Paint()..color = gold,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.bearing != bearing ||
      old.face != face ||
      old.ring != ring ||
      old.ticks != ticks ||
      old.label != label;
}

/// The Kaaba, seen from slightly above and to one side: the black kiswa,
/// its gold band of calligraphy, the golden door and the marble base, on a
/// soft round backdrop.
class _KaabaPainter extends CustomPainter {
  const _KaabaPainter({required this.backdrop, required this.gold});

  final Color backdrop;
  final Color gold;

  static const _front = Color(0xFF1C1C1E);
  static const _side = Color(0xFF0E0E10);
  static const _top = Color(0xFF2A2A2D);
  static const _marble = Color(0xFFE9E4DA);
  static const _marbleShade = Color(0xFFC9C2B4);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = size.center(Offset.zero);

    // Backdrop: a soft disc with a thin gold ring.
    canvas.drawCircle(c, w / 2, Paint()..color = backdrop);
    canvas.drawCircle(
      c,
      w / 2 - 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = gold.withValues(alpha: 0.6),
    );

    // The cube's corners: a front face, a right face receding, and the
    // roof between them.
    final s = w * 0.40; // front width
    final h = w * 0.40; // height
    final dx = w * 0.17; // depth, across
    final dy = w * 0.09; // depth, up
    final left = c.dx - (s + dx) / 2;
    final bottom = c.dy + h / 2 + dy / 2;
    final fl = Offset(left, bottom); // front, bottom-left
    final fr = Offset(left + s, bottom); // front, bottom-right
    final tl = Offset(left, bottom - h);
    final tr = Offset(left + s, bottom - h);
    final br = fr + Offset(dx, -dy); // back, bottom-right
    final bt = tr + Offset(dx, -dy); // back, top-right
    final bl = tl + Offset(dx, -dy); // back, top-left

    Path poly(List<Offset> points) => Path()..addPolygon(points, true);

    // Shadow and the marble base (the shadharwan).
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx + dx / 2, bottom + w * 0.035),
        width: s + dx + w * 0.16,
        height: w * 0.07,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );
    final lip = w * 0.025;
    canvas.drawPath(
      poly([
        fl + Offset(-lip, 0),
        fr + Offset(lip * 0.4, 0),
        br + Offset(lip, 0),
        br + Offset(lip, lip),
        fr + Offset(lip * 0.4, lip * 1.6),
        fl + Offset(-lip, lip * 1.6),
      ]),
      Paint()..color = _marble,
    );
    canvas.drawPath(
      poly([
        fr + Offset(lip * 0.4, 0),
        br + Offset(lip, 0),
        br + Offset(lip, lip),
        fr + Offset(lip * 0.4, lip * 1.6),
      ]),
      Paint()..color = _marbleShade,
    );

    // The walls and roof.
    canvas.drawPath(poly([tl, tr, fr, fl]), Paint()..color = _front);
    canvas.drawPath(poly([tr, bt, br, fr]), Paint()..color = _side);
    canvas.drawPath(poly([tl, bl, bt, tr]), Paint()..color = _top);

    // The kiswa's faint woven pattern: a few darker vertical seams.
    final seam = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final x = left + s * i / 4;
      canvas.drawLine(Offset(x, bottom - h), Offset(x, bottom), seam);
    }

    // The gold band (hizam) a quarter of the way down, on both faces, with
    // a suggestion of its calligraphy.
    final bandTop = h * 0.20;
    final band = h * 0.085;
    Offset down(Offset p, double by) => p + Offset(0, by);
    canvas.drawPath(
      poly([
        down(tl, bandTop),
        down(tr, bandTop),
        down(tr, bandTop + band),
        down(tl, bandTop + band),
      ]),
      Paint()..color = gold,
    );
    canvas.drawPath(
      poly([
        down(tr, bandTop),
        down(bt, bandTop),
        down(bt, bandTop + band),
        down(tr, bandTop + band),
      ]),
      Paint()..color = Color.lerp(gold, Colors.black, 0.35)!,
    );
    final script = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 9; i++) {
      final x = left + s * (0.07 + i * 0.1);
      final y = tl.dy + bandTop + band / 2;
      canvas.drawLine(
        Offset(x, y - band * 0.22),
        Offset(x + s * 0.05, y + band * (i.isEven ? 0.2 : -0.05)),
        script,
      );
    }

    // The door: gold, raised above the ground, on the front face's right.
    final doorW = s * 0.2;
    final doorH = h * 0.34;
    final doorRect = Rect.fromLTWH(
      left + s * 0.66,
      bottom - h * 0.12 - doorH,
      doorW,
      doorH,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        doorRect,
        topLeft: Radius.circular(doorW * 0.25),
        topRight: Radius.circular(doorW * 0.25),
      ),
      Paint()..color = gold,
    );
    canvas.drawRect(
      doorRect.deflate(doorW * 0.18).translate(0, doorW * 0.06),
      Paint()..color = Color.lerp(gold, Colors.black, 0.25)!,
    );
    canvas.drawLine(
      Offset(doorRect.center.dx, doorRect.top + doorW * 0.25),
      Offset(doorRect.center.dx, doorRect.bottom - doorW * 0.15),
      Paint()
        ..color = gold
        ..strokeWidth = 1,
    );

    // A soft light along the front's top edge.
    canvas.drawLine(
      tl,
      tr,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_KaabaPainter old) =>
      old.backdrop != backdrop || old.gold != gold;
}
