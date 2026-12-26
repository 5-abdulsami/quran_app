import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/models/app_settings.dart';
import 'package:quran_app/features/mushaf/mushaf_screen.dart';
import 'package:quran_app/features/reader/reader_items.dart';
import 'package:quran_app/features/reader/reader_view.dart';
import 'package:quran_app/features/settings/settings_controller.dart';

import '../../helpers/test_app.dart';

void main() {
  AppSettings settings(WidgetTester tester, Finder at) =>
      ProviderScope.containerOf(
        tester.element(at),
      ).read(settingsControllerProvider);

  Future<void> spread(WidgetTester tester, Finder on) async {
    final centre = tester.getCenter(on);
    final a = await tester.startGesture(centre - const Offset(40, 0));
    final b = await tester.startGesture(
      centre + const Offset(40, 0),
      pointer: 77,
    );
    for (var i = 0; i < 4; i++) {
      await a.moveBy(const Offset(-4, 0));
      await b.moveBy(const Offset(4, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await a.up();
    await b.up();
  }

  testWidgets('a pinch resizes the Arabic and the translation', (tester) async {
    final app = await TestApp.pump(tester, location: '/surah/18');
    final reader = find.byType(ReaderView);
    final before = settings(tester, reader);
    await spread(tester, reader);
    await app.settle(tester);
    final after = settings(tester, reader);
    expect(after.arabicFontSize, greaterThan(before.arabicFontSize));
    expect(after.translationFontSize, greaterThan(before.translationFontSize));
    expect(after.mushafFontSize, before.mushafFontSize);
    // Not taken for a swipe or a tap.
    expect(find.text('18. Al-Kahf'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a pinch in the mushaf resizes its own text', (tester) async {
    final app = await TestApp.pump(tester, location: '/mushaf?page=3');
    final mushaf = find.byType(MushafScreen);
    final before = settings(tester, mushaf);
    await spread(tester, mushaf);
    await app.settle(tester);
    final after = settings(tester, mushaf);
    expect(after.mushafFontSize, greaterThan(before.mushafFontSize));
    expect(after.arabicFontSize, before.arabicFontSize);
    await app.dispose(tester);
  });

  testWidgets('swiping opens the next and the previous surah', (tester) async {
    final app = await TestApp.pump(tester, location: '/surah/94');
    Future<void> swipe(double dx) async {
      await tester.timedDrag(
        find.byType(ReaderView),
        Offset(dx, 0),
        const Duration(milliseconds: 400),
      );
      await app.settle(tester);
    }

    int shown() => tester
        .widget<ReaderView>(find.byType(ReaderView))
        .content
        .items
        .whereType<AyahItem>()
        .first
        .surah
        .number;
    await swipe(-200);
    expect(shown(), 95);
    await swipe(200);
    expect(shown(), 94);
    // Too short to mean it.
    await swipe(-50);
    expect(shown(), 94);
    await app.dispose(tester);
  });
}
