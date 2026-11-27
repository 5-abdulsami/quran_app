// Renders the app icon and splash artwork to assets/icon/.
//
// Usage (from quran_app/):
//   flutter test tool/icon/generate_icon_test.dart --update-goldens
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
//
// The mark itself is MihrabMarkPainter (lib/ui/widgets/mihrab_mark.dart), the
// same drawing the loading screen animates.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/ui/widgets/mihrab_mark.dart';

const _green = MihrabMarkPainter.brandGreen;
const _gold = MihrabMarkPainter.brandGold;

Future<void> _render(
  WidgetTester tester,
  String file,
  MihrabMarkPainter painter, {
  double size = 1024,
}) async {
  tester.view
    ..physicalSize = Size(size, size)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Center(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: painter),
        ),
      ),
    ),
  );
  await expectLater(
    find.byType(RepaintBoundary).first,
    matchesGoldenFile('../../assets/icon/$file'),
  );
}

void main() {
  testWidgets(
    'app icon',
    (tester) => _render(
      tester,
      'icon.png',
      const MihrabMarkPainter(color: _gold, scale: 0.7, background: _green),
    ),
  );

  // Adaptive-icon foreground: the mark inside Android's safe zone.
  testWidgets(
    'adaptive foreground',
    (tester) => _render(
      tester,
      'icon_foreground.png',
      const MihrabMarkPainter(color: _gold, scale: 0.5),
    ),
  );

  // Android 12+'s splash icon (and iOS's launch image): the system draws it
  // at 288 dp whatever its pixel size.
  testWidgets(
    'splash logo',
    (tester) => _render(
      tester,
      'splash.png',
      const MihrabMarkPainter(
        color: _gold,
        scale: MihrabMarkPainter.splashScale,
      ),
    ),
  );

  // The launch screen before Android 12 shows its image at its own size, as
  // xxxhdpi (4 px per dp): 1152 px is the same 288 dp as Android 12's icon.
  testWidgets(
    'splash logo, Android 11 and older',
    (tester) => _render(
      tester,
      'splash_legacy.png',
      const MihrabMarkPainter(
        color: _gold,
        scale: MihrabMarkPainter.splashScale,
      ),
      size: MihrabMarkPainter.splashExtent * 4,
    ),
  );
}
