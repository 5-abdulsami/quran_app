import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/features/share_image/verse_image.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a verse shared as a 1080 x 1350 picture, in a chosen look', (
    tester,
  ) async {
    final shared = <(Uint8List, String, String)>[];
    final app = await TestApp.pump(
      tester,
      location: '/surah/94?ayah=5',
      overrides: [
        verseImageSharerProvider.overrideWithValue(
          (png, {required name, required text}) async =>
              shared.add((png, name, text)),
        ),
      ],
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(AyahTile.keyFor('94:5')),
        matching: find.byTooltip('Verse actions'),
      ),
    );
    await app.settle(tester);
    await tester.scrollUntilVisible(
      find.text('Share as image'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Share as image'));
    await app.settle(tester);

    VerseImage image() => tester.widget<VerseImage>(find.byType(VerseImage));
    expect(image().style, VerseImageStyle.green);
    // The Urdu translation, under the Arabic.
    expect(image().translation?.language, 'ur');
    // The reference is in Arabic, whatever the app's language.
    expect(find.textContaining('· 5'), findsOneWidget);
    await tester.tap(find.text('Night'));
    await app.settle(tester);
    expect(image().style, VerseImageStyle.night);
    await tester.tap(find.text('Show translation'));
    await app.settle(tester);
    expect(image().translation, isNull);

    await tester.tap(find.byKey(const ValueKey('share-image')));
    for (var i = 0; i < 5 && shared.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    expect(shared, hasLength(1));
    final (png, name, text) = shared.single;
    // A PNG, 1080 wide and 1350 high (its IHDR chunk).
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
    final header = ByteData.sublistView(png, 16, 24);
    expect((header.getUint32(0), header.getUint32(4)), (1080, 1350));
    expect(name, 'quran-94-5.png');
    expect(text, contains('94:5'));
    await app.settle(tester);
    // The sheet closes once shared.
    expect(find.byKey(const ValueKey('verse-image')), findsNothing);
    await app.dispose(tester);
  });
}
