import 'package:flutter/widgets.dart';

/// A pointed mihrab arch filling [box]: straight sides up to the springing
/// line, then two gently curved sides meeting at a point, closed by a sill.
///
/// The one shape behind the app's mark and every [NumberMedallion], so the
/// icon, the loading screen and the surah and juz lists read as one family.
Path mihrabArch(Rect box, {double spring = 0.44}) {
  final s = MihrabArchCurve(box, spring: spring);
  return Path()
    ..moveTo(s.bottomLeft.dx, s.bottomLeft.dy)
    ..lineTo(s.springLeft.dx, s.springLeft.dy)
    ..cubicTo(
      s.leftC1.dx,
      s.leftC1.dy,
      s.leftC2.dx,
      s.leftC2.dy,
      s.apex.dx,
      s.apex.dy,
    )
    ..cubicTo(
      s.rightC1.dx,
      s.rightC1.dy,
      s.rightC2.dx,
      s.rightC2.dy,
      s.springRight.dx,
      s.springRight.dy,
    )
    ..lineTo(s.bottomRight.dx, s.bottomRight.dy)
    ..close();
}

/// The points of [mihrabArch], so other renderers (the Android vector
/// drawables) draw exactly the same curve.
@immutable
class MihrabArchCurve {
  factory MihrabArchCurve(Rect box, {double spring = 0.44}) {
    final Rect(:left, :top, :right, :bottom, :width) = box;
    final cx = box.center.dx;
    final springY = top + box.height * spring;
    final rise = springY - top;
    return MihrabArchCurve._(
      bottomLeft: Offset(left, bottom),
      springLeft: Offset(left, springY),
      leftC1: Offset(left, springY - rise * _wallPull),
      leftC2: Offset(cx - width * _tipPull, top + rise * _tipDrop),
      apex: Offset(cx, top),
      rightC1: Offset(cx + width * _tipPull, top + rise * _tipDrop),
      rightC2: Offset(right, springY - rise * _wallPull),
      springRight: Offset(right, springY),
      bottomRight: Offset(right, bottom),
    );
  }

  // The curve's control points. Chosen so each side bends one way only, from
  // the wall up to the point: no S-bend, so no kink on the shoulders. The
  // point meets at about 100 degrees, a classic pointed mihrab.
  static const double _wallPull = 0.5;
  static const double _tipPull = 0.17;
  static const double _tipDrop = 0.14;

  const MihrabArchCurve._({
    required this.bottomLeft,
    required this.springLeft,
    required this.leftC1,
    required this.leftC2,
    required this.apex,
    required this.rightC1,
    required this.rightC2,
    required this.springRight,
    required this.bottomRight,
  });

  final Offset bottomLeft;
  final Offset springLeft;
  final Offset leftC1;
  final Offset leftC2;
  final Offset apex;
  final Offset rightC1;
  final Offset rightC2;
  final Offset springRight;
  final Offset bottomRight;
}

/// One page of the open mushaf: from the spine out along a gently dipping
/// lower edge, up the outer edge, and back along a rising upper edge.
@immutable
class MushafPage {
  const MushafPage({
    required this.spineBottom,
    required this.lowerControl,
    required this.outerBottom,
    required this.outerTop,
    required this.upperControl,
    required this.spineTop,
  });

  final Offset spineBottom;
  final Offset lowerControl;
  final Offset outerBottom;
  final Offset outerTop;
  final Offset upperControl;
  final Offset spineTop;

  Path toPath() => Path()
    ..moveTo(spineBottom.dx, spineBottom.dy)
    ..quadraticBezierTo(
      lowerControl.dx,
      lowerControl.dy,
      outerBottom.dx,
      outerBottom.dy,
    )
    ..lineTo(outerTop.dx, outerTop.dy)
    ..quadraticBezierTo(
      upperControl.dx,
      upperControl.dy,
      spineTop.dx,
      spineTop.dy,
    )
    ..close();
}

/// The app's mark, in a unit square centred on the origin (so -0.5..0.5 on
/// both axes): a solid mihrab arch with an open mushaf cut out of it.
///
/// One bold silhouette, so it reads at 16 dp as clearly as on the splash.
/// The single source of the mark's geometry: [MihrabMarkPainter] draws it
/// (launcher icon, splash, loading screen) and
/// tool/icon/generate_icon_test.dart writes the same shapes into the Android
/// vector drawables (notification and themed icon), so every copy matches.
abstract final class MihrabMark {
  /// The arch: the whole mark's outline.
  static final Rect archBox = Rect.fromCenter(
    center: Offset.zero,
    width: 0.66,
    height: 0.94,
  );

  static MihrabArchCurve get arch => MihrabArchCurve(archBox);

  /// The open book cut out of the arch, centred in the arch's straight-walled
  /// body (below the point), so it sits optically in the middle.
  static const double bookCenterY = 0.17;
  static const double bookWidth = 0.44;
  static const double pageHeight = 0.26;

  /// Half the gap between the two pages, read as the spine.
  static const double halfGap = 0.02;

  /// The two pages, left then right: straight outer edges, a gentle swell
  /// along the top and a gentle dip along the bottom, lower at the spine.
  static List<MushafPage> get pages {
    const top = bookCenterY - pageHeight / 2;
    const bottom = bookCenterY + pageHeight / 2;
    return [
      for (final side in const [-1.0, 1.0])
        MushafPage(
          spineBottom: Offset(side * halfGap, bottom),
          lowerControl: Offset(side * bookWidth / 4, bottom + 0.01),
          outerBottom: Offset(side * bookWidth / 2, bottom - pageHeight * 0.2),
          outerTop: Offset(side * bookWidth / 2, top),
          upperControl: Offset(side * bookWidth / 4, top - pageHeight * 0.1),
          spineTop: Offset(side * halfGap, top + pageHeight * 0.16),
        ),
    ];
  }

  /// The mark as one filled shape: the arch, less the book.
  static Path shape() {
    final book = Path();
    for (final page in pages) {
      book.addPath(page.toPath(), Offset.zero);
    }
    return Path.combine(PathOperation.difference, mihrabArch(archBox), book);
  }
}

/// Draws [MihrabMark] in [color], [scale] of the canvas's shorter side,
/// centred.
class MihrabMarkPainter extends CustomPainter {
  const MihrabMarkPainter({
    required this.color,
    this.scale = 1,
    this.background,
  });

  /// The mark's colour (the book is cut out, showing what is behind).
  final Color color;

  /// Size of the mark relative to the canvas.
  final double scale;

  /// Fills the whole canvas first when set (the opaque app icon).
  final Color? background;

  static const brandGreen = Color(0xFF1F6650);
  static const brandGold = Color(0xFFD9B76A);

  /// The launch screens' mark: [splashScale] of a [splashExtent] dp square,
  /// centred on the screen. Android 12+ draws its splash icon at 288 dp, and
  /// the older launch screen's image is rendered to the same 288 dp
  /// (tool/icon/generate_icon_test.dart), so the in-app splash, drawn with
  /// these same numbers, takes over without the mark moving.
  static const double splashExtent = 288;
  static const double splashScale = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    if (background case final color?) {
      canvas.drawRect(Offset.zero & size, Paint()..color = color);
    }
    final m = size.shortestSide * scale;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(m)
      ..drawPath(
        MihrabMark.shape(),
        Paint()
          ..color = color
          ..isAntiAlias = true,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(MihrabMarkPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.scale != scale ||
      oldDelegate.background != background;
}
