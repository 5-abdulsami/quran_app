import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/data/bookmark_repository.dart';
import 'package:quran_app/features/bookmarks/bookmark_tile.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/ui/app_shell.dart';

import '../helpers/test_app.dart';

void main() {
  continueReadingAndKeyboardTests();

  testWidgets('reading 18:50 then Continue reading resumes at 18:50', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surah/18?ayah=50');
    // The position is saved after a short debounce.
    await tester.pump(const Duration(seconds: 1));
    await app.settle(tester);

    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);
    expect(find.textContaining('Al-Kahf · 18:50'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('continue-reading')));
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('18:50')), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('opening the surah any other way starts at its beginning', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surah/18?ayah=50');
    await tester.pump(const Duration(seconds: 1));
    await app.settle(tester);

    // As from the surah list, search or a shortcut: no verse in the link.
    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('continue-reading'))),
    ).push<void>('/surah/18').ignore();
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('18:1')), findsOneWidget);
    expect(find.byKey(AyahTile.keyFor('18:50')), findsNothing);

    // The saved place is untouched: Continue reading still resumes at 18:50.
    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);
    expect(find.textContaining('Al-Kahf · 18:50'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('scrolling a surah opened at the top does save the place', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surah/18');
    // From mid-screen: the first verse sits below the surah's tall header.
    await tester.dragFrom(const Offset(200, 450), const Offset(0, -2500));
    await tester.pump(const Duration(seconds: 1));
    await app.settle(tester);

    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);
    expect(find.textContaining('Al-Kahf · 18:'), findsOneWidget);
    expect(find.textContaining('Al-Kahf · 18:1'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('Back to start scrolls a reader to its first verse', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surah/18?ayah=50');
    expect(find.byKey(AyahTile.keyFor('18:1')), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await app.settle(tester);
    await tester.tap(find.text('Back to start'));
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('18:1')), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Go to verse accepts names and rejects impossible verses', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    final field = find.byKey(const ValueKey('go-to-verse'));
    // Below the daily card on a phone-sized screen.
    await tester.scrollUntilVisible(
      field,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.enterText(field, '2:300');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await app.settle(tester);
    expect(
      find.text('That reference does not exist in the Quran.'),
      findsOneWidget,
    );

    await tester.enterText(field, 'yaseen');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await app.settle(tester);
    expect(find.text('36. Yaseen'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('bookmarks list, swipe to delete, undo', (tester) async {
    final app = await TestApp.pump(tester, location: '/bookmarks');
    expect(find.textContaining('No bookmarks yet'), findsOneWidget);

    await tester.runAsync(() => BookmarkRepository(app.user).toggle('2:255'));
    await app.settle(tester);
    expect(find.byType(BookmarkTile), findsOneWidget);
    expect(find.textContaining('Al-Baqara · 2:255'), findsOneWidget);

    await tester.drag(find.byType(BookmarkTile), const Offset(-600, 0));
    await app.settle(tester);
    expect(find.byType(BookmarkTile), findsNothing);

    await tester.tap(find.text('Undo'));
    await app.settle(tester);
    expect(find.byType(BookmarkTile), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('bookmarking from the verse actions marks the tile', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surah/1');
    await tester.tap(
      find.descendant(
        of: find.byKey(AyahTile.keyFor('1:1')),
        matching: find.byTooltip('Verse actions'),
      ),
    );
    await app.settle(tester);
    await tester.tap(find.text('Bookmark this verse'));
    await app.settle(tester);
    expect(
      tester.widget<AyahTile>(find.byKey(AyahTile.keyFor('1:1'))).bookmarked,
      isTrue,
    );
    await app.dispose(tester);
  });
}

void continueReadingAndKeyboardTests() {
  testWidgets('with nothing read yet, Continue reading opens Al-Fatihah', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    await tester.tap(find.byKey(const ValueKey('continue-reading')));
    await app.settle(tester);
    expect(find.text('1. Al-Faatiha'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('quick access: a row of shortcuts that scrolls sideways, '
      'then the tools', (tester) async {
    final app = await TestApp.pump(tester);
    final row = find.byType(ReorderableListView);
    expect(
      tester.widget<ReorderableListView>(row).scrollDirection,
      Axis.horizontal,
    );
    // The tools scroll sideways too: Qibla, the last, starts partly off
    // screen.
    final tools = find.byKey(const ValueKey('tools'));
    double left(String tool) =>
        tester.getTopLeft(find.byKey(ValueKey('tool-$tool'))).dx;
    expect(left('alarm'), lessThan(left('duas')));
    expect(left('duas'), lessThan(left('calendar')));
    expect(left('calendar'), lessThan(left('qibla')));
    final before = left('qibla');
    await tester.drag(tools, const Offset(-300, 0));
    await app.settle(tester);
    expect(left('qibla'), lessThan(before));

    // The last shortcut, off screen at first, is reached by scrolling.
    final last = find.text('2:285–286');
    await tester.dragUntilVisible(last, row, const Offset(-200, 0));
    await app.settle(tester);
    await tester.tap(last);
    await app.settle(tester);
    expect(find.byKey(AyahTile.keyFor('2:285')), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('quick access: a long press picks up a shortcut to move it', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    final kahf = find.byKey(const ValueKey('quick-surah:18'));
    final yaseen = find.byKey(const ValueKey('quick-surah:36'));
    await tester.ensureVisible(kahf);
    expect(tester.getCenter(kahf).dx, lessThan(tester.getCenter(yaseen).dx));

    final drag = await tester.startGesture(tester.getCenter(kahf));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 11; i++) {
      await drag.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await app.settle(tester);
    expect(tester.getCenter(kahf).dx, greaterThan(tester.getCenter(yaseen).dx));
    await app.dispose(tester);
  });

  testWidgets('quick access: a surah is added from the surah list', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/surahs');
    await tester.longPress(find.text('Al-Faatiha'));
    await app.settle(tester);
    await tester.tap(find.text('Add to Quick access'));
    await app.settle(tester);
    expect(find.text('Added to Quick access'), findsOneWidget);

    // The same place now offers to remove it.
    await tester.longPress(find.text('Al-Faatiha'));
    await app.settle(tester);
    expect(find.text('Remove from Quick access'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('on Home, back must be pressed twice to leave the app', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    var exits = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    // The first press only warns.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(exits, 0);

    // Too late: the window has passed, so this press warns again.
    await tester.pump(AppShell.exitWindow + const Duration(milliseconds: 100));
    await app.settle(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 0);

    // A second press in time leaves.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(exits, 1);
    await app.settle(tester);
    await app.dispose(tester);
  });

  testWidgets('back on another tab returns to Home without leaving', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/bookmarks');
    await tester.binding.handlePopRoute();
    await app.settle(tester);
    expect(find.byKey(const ValueKey('continue-reading')), findsOneWidget);
    expect(find.text('Press back again to exit'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('leaving a reader at once still saves the place', (tester) async {
    final app = await TestApp.pump(tester, location: '/surah/36?ayah=12');
    // Back to Home before the position-save delay has passed.
    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);
    expect(find.textContaining('Yaseen · 36:12'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('tapping outside a text field closes the keyboard', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('go-to-verse')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('go-to-verse')));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Dar ul Haq')); // the app bar title
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    await app.dispose(tester);
  });

  test('every text field closes the keyboard on a tap outside it', () {
    final field = RegExp(r'\bText(Form)?Field\(');
    final closes = RegExp(r'onTapOutside: dismissKeyboard\b');
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      expect(
        closes.allMatches(source).length,
        field.allMatches(source).length,
        reason: file.path,
      );
    }
  });
}
