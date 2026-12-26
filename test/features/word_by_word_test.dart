import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/quran/references.dart';
import 'package:quran_app/data/word_meanings_repository.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/ui/theme/translation_typography.dart';

import '../helpers/font_cmap.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the bundled meanings', () {
    final files = [
      for (var s = 1; s <= 114; s++)
        File('assets/wbw/ur/${s.toString().padLeft(3, '0')}.json'),
    ];
    Map<String, dynamic> read(File f) =>
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;

    test('every verse of every surah, every word of the Quran', () {
      var words = 0;
      for (var s = 1; s <= 114; s++) {
        final surah = read(files[s - 1]);
        expect(surah.keys.map(int.parse).toSet(), {
          for (var a = 1; a <= ayahCount(s)!; a++) a,
        }, reason: 'surah $s');
        for (final verse in surah.values.cast<List<dynamic>>()) {
          expect(verse, isNotEmpty);
          words += verse.length;
        }
      }
      expect(words, 77429);
    });

    test('Scheherazade New draws every Arabic word; the Urdu font every '
        'meaning', () {
      final arabicFont = fontCodePoints(
        'assets/fonts/ScheherazadeNew-Regular.ttf',
      );
      final urduFont = fontCodePoints(
        'assets/fonts/NotoNastaliqUrdu-Regular.ttf',
      );
      final missingArabic = <int>{};
      final missingUrdu = <int>{};
      for (final file in files) {
        for (final verse in read(file).values.cast<List<dynamic>>()) {
          for (final word in verse.cast<List<dynamic>>()) {
            for (final rune in (word[0] as String).runes) {
              if (rune != 0x20 && !arabicFont.contains(rune)) {
                missingArabic.add(rune);
              }
            }
            final meaning = TranslationTypography.displayText(
              word[1] as String,
              TranslationTypography.nastaliq,
            );
            for (final rune in meaning.runes) {
              if (rune != 0x20 && !urduFont.contains(rune)) {
                missingUrdu.add(rune);
              }
            }
          }
        }
      }
      String hex(Set<int> s) => s.map((r) => r.toRadixString(16)).join(' ');
      expect(missingArabic, isEmpty, reason: hex(missingArabic));
      expect(missingUrdu, isEmpty, reason: hex(missingUrdu));
    });

    test('read through the repository', () async {
      final repo = WordMeaningsRepository(rootBundle);
      final words = await repo.verse(112, 1);
      expect(words.map((w) => w.meaning), [
        'کہہ دیجئے',
        'وہ',
        'اللہ',
        'ایک ہے',
      ]);
      expect(await repo.verse(112, 9), isEmpty);
    });
  });

  testWidgets('from a verse\'s actions: each word with its meaning', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surah/1');
    await tester.tap(
      find.descendant(
        of: find.byKey(AyahTile.keyFor('1:2')),
        matching: find.byTooltip('Verse actions'),
      ),
    );
    await app.settle(tester);
    await tester.tap(find.text('Word by word'));
    await app.settle(tester);

    final sheet = find.byKey(const ValueKey('word-by-word'));
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('Word by word · Al-Faatiha 1:2'),
      ),
      findsOneWidget,
    );
    final first = find.byKey(const ValueKey('word-1'));
    expect(
      find.descendant(of: first, matching: find.text('ٱلْحَمْدُ')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('سب تعریف')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('word-4')), findsOneWidget);
    // Read right to left: the first word on the right.
    expect(
      tester.getCenter(first).dx,
      greaterThan(tester.getCenter(find.byKey(const ValueKey('word-2'))).dx),
    );
    // Its source is on About & Sources only.
    expect(find.textContaining('Quran.com'), findsNothing);
    await app.dispose(tester);
  });
}
