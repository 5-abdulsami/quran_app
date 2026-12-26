import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/ui/widgets/quran_text.dart';

import '../../helpers/test_app.dart';

void main() {
  final tile = find.byKey(AyahTile.keyFor('94:5'));
  final arabic = find.descendant(of: tile, matching: find.byType(QuranText));
  final actions = find.text('Copy Arabic');
  final words = find.byKey(const ValueKey('word-by-word'));

  testWidgets('a tap on a verse opens its actions', (tester) async {
    final app = await TestApp.pump(tester, location: '/surah/94?ayah=5');
    await tester.tap(arabic);
    await app.settle(tester);
    expect(actions, findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a long press beside the text opens word by word; on the text '
      'it selects, and the next tap only clears', (tester) async {
    final app = await TestApp.pump(tester, location: '/surah/94?ayah=5');
    // On the verse's first letters: a gap between lines selects nothing.
    final letters = tester.getRect(arabic).centerRight - const Offset(30, 0);
    await tester.longPressAt(letters);
    await app.settle(tester);
    expect(words, findsNothing);
    await tester.tapAt(letters);
    await app.settle(tester);
    expect(actions, findsNothing);

    // The empty strip under the verse.
    await tester.longPressAt(
      tester.getRect(tile).bottomCenter - const Offset(0, 8),
    );
    await app.settle(tester);
    expect(words, findsOneWidget);
    await app.dispose(tester);
  });
}
