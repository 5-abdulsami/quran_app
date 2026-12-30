import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/duas_repository.dart';
import 'package:quran_app/domain/models/dua.dart';

import '../helpers/font_cmap.dart';
import '../helpers/test_app.dart';
import '../helpers/test_databases.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every dua is complete and says where it comes from', () async {
    final categories = await DuasRepository(PlatformAssetBundle()).categories();
    expect(categories, hasLength(11));
    final duas = [for (final c in categories) ...c.duas];
    expect(duas.map((d) => d.id).toSet(), hasLength(duas.length));

    final arabicScript = RegExp('[\u0600-\u06FF]');
    for (final d in duas) {
      expect(d.arabic, matches(arabicScript), reason: d.id);
      expect(d.urdu, matches(arabicScript), reason: d.id);
      expect(d.english, isNot(matches(arabicScript)), reason: d.id);
      expect(d.references, isNotEmpty, reason: d.id);
      for (final text in [d.title, ?d.note]) {
        expect(text.en, isNotEmpty, reason: d.id);
        expect(text.ur, matches(arabicScript), reason: d.id);
        expect(text.ar, matches(arabicScript), reason: d.id);
      }
      expect(
        d.isQuran,
        d.references.any((r) => r.source == DuaSource.quran),
        reason: d.id,
      );
    }
  });

  test("verses are exactly the app's own Quran text", () async {
    final content = await openBundledContentDb();
    addTearDown(content.close);
    final verses = (await content.select(content.ayahTable).get())
        .map((row) => '${row.textUthmani}\n${row.textIndopak}')
        .join('\n');
    final categories = await DuasRepository(PlatformAssetBundle()).categories();
    final parts = [
      for (final c in categories)
        for (final d in c.duas)
          if (d.isQuran) ...[
            ...d.arabic.split(RegExp('\u06dd[\u0660-\u0669]+|\n')),
            // After each verse-end circle, which the text has itself.
            ...d.indopak!.split(RegExp('(?<=[\ue000-\uf8ff]) |\n')),
          ],
    ].map((part) => part.trim()).where((part) => part.isNotEmpty);
    expect(parts, isNotEmpty);
    for (final part in parts) {
      // A dua starting inside a verse drops the shadda that joined its first
      // word to the one before it.
      final rest = part.substring(part.indexOf(' ') + 1);
      expect(
        verses.contains(part) || verses.contains(rest),
        isTrue,
        reason: part,
      );
    }
  });

  test('the Indo-Pak font draws every character of the duas', () async {
    final glyphs = fontCodePoints('assets/fonts/IndoPakNastaleeq-Regular.ttf');
    final categories = await DuasRepository(PlatformAssetBundle()).categories();
    for (final c in categories) {
      for (final d in c.duas) {
        final needed = (d.indopak ?? d.arabic).runes.toSet()..remove(0x0a);
        expect(needed.difference(glyphs), isEmpty, reason: d.id);
      }
    }
  });

  test('references open the right page', () {
    String link(String ref) => DuaReference.parse(ref).link.toString();
    expect(link('quran:2:255'), 'https://quran.com/2/255');
    expect(link('quran:112'), 'https://quran.com/112');
    expect(link('muslim:2723 b'), 'https://sunnah.com/muslim:2723b');
    expect(DuaReference.parse('quran:2:285-286').verse, (surah: 2, ayah: 285));
  });

  for (final language in ['en', 'ur', 'ar']) {
    testWidgets('from Home to a dua, counted and copied: $language', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final app = await TestApp.pump(
        tester,
        size: const Size(360, 740),
        prefs: {'settings.language': language},
      );
      final tile = find.byKey(const ValueKey('tool-duas'));
      await tester.ensureVisible(tile);
      await app.settle(tester);
      await tester.tap(tile);
      await app.settle(tester);
      await tester.tap(find.byKey(const ValueKey('dua-category-morning')));
      await app.settle(tester);

      final card = find.byKey(const ValueKey('dua-bismillah-protection'));
      await tester.scrollUntilVisible(
        card,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      Finder inCard(Finder what) => find.descendant(of: card, matching: what);
      final counter = inCard(find.byKey(const ValueKey('dua-counter')));
      await tester.ensureVisible(counter);
      await app.settle(tester);
      await tester.tap(counter);
      await tester.pump();
      expect(inCard(find.text('1 / 3')), findsOneWidget);
      await tester.tap(counter);
      await tester.tap(counter);
      await tester.pump();
      expect(inCard(find.byIcon(Icons.check)), findsOneWidget);

      final copy = inCard(find.byIcon(Icons.content_copy));
      await tester.ensureVisible(copy);
      await app.settle(tester);
      await tester.tap(copy);
      await app.settle(tester);
      expect(copied, contains('nothing on earth or in heaven'));
      expect(copied, endsWith('https://sunnah.com/abudawud:5088'));
      expect(tester.takeException(), isNull);
      await app.dispose(tester);
    });
  }
}
