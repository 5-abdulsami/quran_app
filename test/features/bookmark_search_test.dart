import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/bookmark_repository.dart';
import 'package:quran_app/data/hadith/hadith_bookmark_repository.dart';
import 'package:quran_app/domain/models/hadith.dart';
import 'package:quran_app/features/bookmarks/bookmark_tile.dart';
import 'package:quran_app/features/hadith/hadith_bookmark_tile.dart';

import '../helpers/test_app.dart';

void main() {
  final bukhari = HadithCollection.byId('bukhari')!;

  testWidgets('a hadith bookmark gets a note and a collection from its menu', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/bookmarks');
    await tester.runAsync(
      () => HadithBookmarkRepository(app.user).toggle(bukhari, '1'),
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('saved-kind')),
        matching: find.text('Hadith'),
      ),
    );
    await app.settle(tester);
    expect(find.byType(HadithBookmarkTile), findsOneWidget);

    await tester.tap(find.byTooltip('More options'));
    await app.settle(tester);
    await tester.tap(find.text('Add note'));
    await app.settle(tester);
    await tester.enterText(find.byType(TextField).last, 'On intentions');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await app.settle(tester);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await app.settle(tester);
    expect(find.text('On intentions'), findsOneWidget);

    await tester.tap(find.byTooltip('More options'));
    await app.settle(tester);
    await tester.tap(find.text('Add to collection'));
    await app.settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('new-collection')),
      'Daily',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await app.settle(tester);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await app.settle(tester);
    // The pill on the tile and the filter chip above the list.
    expect(find.byType(CollectionPill), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Daily'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('one search finds verses and hadith by note and by text', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/bookmarks');
    final verses = BookmarkRepository(app.user);
    final hadith = HadithBookmarkRepository(app.user);
    await tester.runAsync(() => verses.toggle('2:255'));
    await tester.runAsync(() => verses.toggle('18:10'));
    await tester.runAsync(() => verses.setNote('18:10', 'Read on Friday'));
    await tester.runAsync(() => hadith.toggle(bukhari, '1'));
    await tester.runAsync(() => hadith.setNote(bukhari, '1', 'Friday sermon'));
    await app.settle(tester);

    final search = find.byKey(const ValueKey('bookmark-search'));
    // A focused field's blinking cursor never lets the frame settle.
    Future<void> type(String text) async {
      await tester.enterText(search, text);
      FocusManager.instance.primaryFocus?.unfocus();
      await app.settle(tester);
    }

    await type('friday');
    expect(find.byKey(const ValueKey('saved-kind')), findsNothing);
    expect(find.byType(BookmarkTile), findsOneWidget);
    expect(find.textContaining('18:10'), findsOneWidget);
    expect(find.byType(HadithBookmarkTile), findsOneWidget);

    // By the verse's own text (Ayat al-Kursi), without harakat.
    await type('الحي القيوم');
    expect(find.textContaining('2:255'), findsOneWidget);
    expect(find.byType(HadithBookmarkTile), findsNothing);

    await type('nothing like this');
    expect(find.textContaining('No bookmarks or notes match'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await app.settle(tester);
    expect(find.byKey(const ValueKey('saved-kind')), findsOneWidget);
    expect(find.byType(BookmarkTile), findsNWidgets(2));
    await app.dispose(tester);
  });
}
