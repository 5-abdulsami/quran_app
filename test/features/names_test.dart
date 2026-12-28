import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/divine_names_repository.dart';
import 'package:quran_app/features/names/names_screen.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('99 names, each complete and different', () async {
    final names = await DivineNamesRepository(PlatformAssetBundle()).all();
    expect(names, hasLength(99));
    expect(names.map((n) => n.arabic).toSet(), hasLength(99));
    for (final n in names) {
      expect(n.latin, isNotEmpty);
      expect(n.english, isNotEmpty);
      expect(n.urdu, matches(RegExp('[\u0600-\u06FF]')));
    }
  });

  for (final language in ['en', 'ur']) {
    testWidgets('opens from Home and fits a small phone: $language', (
      tester,
    ) async {
      final app = await TestApp.pump(
        tester,
        size: const Size(320, 640),
        prefs: {'settings.language': language},
      );
      final row = find
          .descendant(
            of: find.byKey(const ValueKey('quick-access')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.ensureVisible(find.byKey(const ValueKey('quick-access')));
      await tester.scrollUntilVisible(
        find.text('أسماء الله'),
        100,
        scrollable: row,
      );
      await app.settle(tester);
      await tester.tap(find.text('أسماء الله'));
      await app.settle(tester);
      expect(find.byType(NamesScreen), findsOneWidget);
      expect(find.text('Ar-Rahman'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('name-85')),
        600,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await app.dispose(tester);
    });
  }
}
