import 'package:flutter/widgets.dart';

import 'mihrab_mark.dart';

/// The launch screens' logo: the gold mark with the app's name under it.
///
/// Always drawn on a square of [extent] dp, centred on the screen. Android
/// 12+ shows its splash icon at 288 dp, cropped to a circle of 192 dp, so
/// everything stays inside that circle; the older launch screen's image is
/// the same 288 dp. The system's images are rendered from this painter
/// (tool/icon/generate_icon_test.dart), so the in-app splash takes over
/// without the logo moving.
class SplashLogoPainter extends CustomPainter {
  const SplashLogoPainter();

  static const double extent = 288;

  /// The name as the launch image shows it, in every language.
  static const name = 'Dar ul Haq';
  static const nameColor = Color(0xFFF6EFDD);

  /// El Messiri SemiBold (OFL), cut down to the letters of [name].
  static const nameFont = 'ElMessiriName';

  // In dp, from the centre of the square.
  static const double _markSize = 108;
  static const double _markCenterY = -25;
  static const double _nameBaselineY = 66;
  static const double _nameSize = 23;
  static const double _nameSpacing = 0.8;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.shortestSide / extent)
      ..save()
      ..translate(-_markSize / 2, _markCenterY - _markSize / 2);
    const MihrabMarkPainter(
      color: MihrabMarkPainter.brandGold,
    ).paint(canvas, const Size.square(_markSize));
    canvas.restore();

    final text = TextPainter(
      text: const TextSpan(
        text: name,
        style: TextStyle(
          fontFamily: nameFont,
          fontSize: _nameSize,
          letterSpacing: _nameSpacing,
          color: nameColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = text.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    // The spacing after the last letter does not count for centring.
    final left = -(text.width - _nameSpacing) / 2;
    text
      ..paint(canvas, Offset(left, _nameBaselineY - baseline))
      ..dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(SplashLogoPainter oldDelegate) => false;
}
