import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/db/user_db.dart';
import 'package:quran_app/features/audio/recitation_controller.dart';
import 'package:quran_app/features/audio/recitation_player.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';

import '../helpers/test_app.dart';
import 'audio/recitation_controller_test.dart' show FakePlayer;

void main() {
  // 9 January 2026 is a Friday; the test app's usual day, the 5th, a Monday.
  final friday = DateTime(2026, 1, 9, 9);
  final card = find.byKey(const ValueKey('friday-kahf'));

  testWidgets('not on other days', (tester) async {
    final app = await TestApp.pump(tester);
    expect(card, findsNothing);
    await app.dispose(tester);
  });

  testWidgets('on Friday: a reminder to read Al-Kahf, which Read opens', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, now: friday);
    expect(
      find.descendant(of: card, matching: find.text('Jumu‘ah Mubarak')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text('Reading Surah Al-Kahf on Friday is a Sunnah.'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('friday-kahf-read')));
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('18:1')), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('begun today, it continues where the reader is; Listen '
      'recites from there', (tester) async {
    final player = FakePlayer();
    final app = await TestApp.pump(
      tester,
      now: friday,
      overrides: [
        recitationPlayerFactoryProvider.overrideWithValue(() => player),
        recitationArtworkProvider.overrideWith((ref) async => null),
      ],
    );
    await tester.runAsync(
      () => app.user
          .into(app.user.readingPositionTable)
          .insertOnConflictUpdate(
            ReadingPositionTableCompanion.insert(
              mode: 'surah',
              ref: '18',
              verseKey: '18:45',
              updatedAt: friday.millisecondsSinceEpoch,
            ),
          ),
    );
    await app.settle(tester);
    expect(
      find.descendant(
        of: card,
        matching: find.text('Al-Kahf · 18:45 · continue'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('friday-kahf-listen')));
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('18:45')), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AyahTile).first),
    );
    final current = container.read(recitationControllerProvider).current;
    expect(current?.verseKey, '18:45');
    await app.dispose(tester);
  });
}
