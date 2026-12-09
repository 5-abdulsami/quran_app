import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/reading_position_repository.dart';
import 'package:quran_app/domain/models/bookmark.dart';
import 'package:quran_app/features/home_widget/home_widget_sync.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';

import '../helpers/test_app.dart';

void main() {
  group('links', () {
    test('a link opens its place; anything else just opens the app', () {
      expect(
        homeWidgetTarget(homeWidgetLink('/surah/18?ayah=10')),
        '/surah/18?ayah=10',
      );
      expect(homeWidgetTarget(Uri.parse('quranurdu://home')), isNull);
      expect(homeWidgetTarget(Uri.parse('https://open?to=/surah/1')), isNull);
      expect(homeWidgetTarget(Uri.parse('quranurdu://open?to=surah')), isNull);
      expect(homeWidgetTarget(null), isNull);
    });
  });

  testWidgets('the widget gets two weeks of the daily card, in Urdu, and '
      'the place last read', (tester) async {
    final app = await TestApp.pump(tester);
    // The widget is kept in step from a few seconds after launch.
    await tester.pump(const Duration(seconds: 5));
    await app.settle(tester);
    final data = app.homeWidget.data;

    final entries = (jsonDecode(data['daily.entries']!) as List)
        .cast<Map<String, dynamic>>();
    expect(entries, hasLength(homeWidgetDays));
    // From the test clock's day, 5 January 2026, one a day.
    expect(entries.first['date'], '2026-01-05');
    expect(entries[1]['date'], '2026-01-06');
    for (final e in entries) {
      expect(e['label'], anyOf('Ayah of the Day', 'Hadith of the Day'));
      expect(e['ref'], isNotEmpty);
      expect(e['text'], matches(RegExp('[؀-ۿ]')));
    }
    // Redrawn just after each coming midnight.
    expect(app.homeWidget.refreshAt.first, DateTime(2026, 1, 6, 0, 1));
    expect(app.homeWidget.refreshAt, hasLength(homeWidgetDays));

    // Nothing read yet: the button starts at Al-Fatihah.
    expect(data['continue.title'], 'Continue reading');
    expect(data['continue.place'], 'Al-Faatiha');
    expect(homeWidgetTarget(Uri.parse(data['continue.link']!)), '/surah/1');

    // Reading moves the button on.
    await tester.runAsync(
      () => ReadingPositionRepository(
        app.user,
      ).save(ReadingMode.page, 300, '18:10'),
    );
    await app.settle(tester);
    expect(app.homeWidget.data['continue.place'], 'Al-Kahf · 18:10');
    expect(
      homeWidgetTarget(Uri.parse(app.homeWidget.data['continue.link']!)),
      '/mushaf?page=300&verse=18%3A10',
    );
    await app.dispose(tester);
  });

  testWidgets("tapping the widget's button opens the place last read", (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    app.homeWidget.tap(homeWidgetLink('/surah/36?ayah=12'));
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('36:12')), findsOneWidget);
    await app.dispose(tester);
  });
}
