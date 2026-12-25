import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/bookmark_repository.dart';
import 'package:quran_app/domain/models/bookmark.dart';
import 'package:quran_app/features/audio/recitation_player.dart';
import 'package:quran_app/features/bootstrap/loading_splash.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/l10n/generated/app_localizations.dart';
import 'package:quran_app/ui/theme/translation_typography.dart';
import 'package:quran_app/ui/widgets/expandable_section.dart';
import 'package:quran_app/ui/widgets/mihrab_mark.dart';
import 'package:quran_app/ui/widgets/splash_logo.dart';
import 'package:quran_app/ui/widgets/translation_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';
import 'audio/recitation_controller_test.dart' show FakePlayer;

void main() {
  group('reader', () {
    testWidgets('the title opens the jump sheet; a verse number jumps to it', (
      tester,
    ) async {
      final app = await TestApp.pump(tester, location: '/surah/2');
      await tester.tap(find.byKey(const ValueKey('reader-title')));
      await app.settle(tester);
      expect(find.byKey(const ValueKey('jump-2:1')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('jump-2:40')),
        300,
        scrollable: find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.byKey(const ValueKey('jump-2:40')));
      await app.settle(tester);
      expect(find.byType(BottomSheet), findsNothing);
      final tile = tester.widget<AyahTile>(find.byKey(AyahTile.keyFor('2:40')));
      expect(tile.highlighted, isTrue);
      await app.dispose(tester);
    });

    testWidgets('a reference typed in the jump sheet opens its reader', (
      tester,
    ) async {
      final app = await TestApp.pump(tester, location: '/surah/1');
      await tester.tap(find.byKey(const ValueKey('reader-title')));
      await app.settle(tester);
      await tester.enterText(find.byKey(const ValueKey('jump-field')), '36:12');
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await app.settle(tester);
      expect(find.byKey(AyahTile.keyFor('36:12')), findsOneWidget);
      await app.dispose(tester);
    });

    testWidgets('the top bar slides away reading forward and returns', (
      tester,
    ) async {
      final app = await TestApp.pump(tester, location: '/surah/2');
      double barFactor() => tester
          .widget<AnimatedAlign>(
            find.ancestor(
              of: find.byKey(const ValueKey('reader-title')),
              matching: find.byType(AnimatedAlign),
            ),
          )
          .heightFactor!;
      expect(barFactor(), 1);
      await tester.drag(find.byType(AyahTile).first, const Offset(0, -400));
      await app.settle(tester);
      expect(barFactor(), 0);
      await tester.drag(find.byType(AyahTile).first, const Offset(0, 200));
      await app.settle(tester);
      expect(barFactor(), 1);
      await app.dispose(tester);
    });

    testWidgets('text sizes reset to their defaults', (tester) async {
      final app = await TestApp.pump(
        tester,
        location: '/surah/1',
        prefs: {
          'settings.arabicFontSize': 40.0,
          'settings.translationFontSize': 24.0,
        },
      );
      await tester.tap(find.byTooltip('Display'));
      await app.settle(tester);
      final reset = find.text('Reset to default');
      // Open the sheet fully, then scroll its list to the size controls.
      final list = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(ListView),
      );
      for (var i = 0; i < 6 && reset.hitTestable().evaluate().isEmpty; i++) {
        await tester.drag(list, const Offset(0, -250));
        await app.settle(tester);
      }
      await tester.tap(reset);
      await app.settle(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble('settings.arabicFontSize'), 30);
      expect(prefs.getDouble('settings.translationFontSize'), 18);
      await app.dispose(tester);
    });
  });

  group('Urdu font', () {
    String? urduFamily(WidgetTester tester) {
      final text = tester.widget<TranslationText>(
        find.byType(TranslationText).first,
      );
      expect(text.language, 'ur');
      final rendered = tester.widget<Text>(
        find
            .descendant(
              of: find.byType(TranslationText).first,
              matching: find.byType(Text),
            )
            .last,
      );
      return rendered.style?.fontFamily;
    }

    testWidgets('Urdu reads in Naskh by default, Nastaliq on request', (
      tester,
    ) async {
      var app = await TestApp.pump(tester, location: '/surah/1');
      expect(urduFamily(tester), isNot(TranslationTypography.nastaliqFamily));
      await app.dispose(tester);

      app = await TestApp.pump(
        tester,
        location: '/surah/1',
        prefs: {'settings.urduFont': 'nastaliq'},
      );
      expect(urduFamily(tester), TranslationTypography.nastaliqFamily);
      await app.dispose(tester);
    });
  });

  group('bookmarks', () {
    testWidgets('collections filter the list', (tester) async {
      final app = await TestApp.pump(tester, location: '/bookmarks');
      final repo = BookmarkRepository(app.user);
      await tester.runAsync(() => repo.toggle('2:255'));
      await tester.runAsync(
        () => repo.add(
          Bookmark(
            verseKey: '36:1',
            createdAt: DateTime(2026),
            collection: 'Memorise',
          ),
        ),
      );
      await app.settle(tester);

      expect(find.text('Al-Baqara · 2:255'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Memorise'));
      await app.settle(tester);
      expect(find.text('Al-Baqara · 2:255'), findsNothing);
      expect(find.text('Yaseen · 36:1'), findsOneWidget);
      await app.dispose(tester);
    });

    testWidgets('an empty list points to the surahs', (tester) async {
      final app = await TestApp.pump(tester, location: '/bookmarks');
      await tester.tap(find.text('Browse surahs'));
      await app.settle(tester);
      expect(find.text('Filter by number or name'), findsOneWidget);
      await app.dispose(tester);
    });
  });

  group('recitation', () {
    testWidgets('a verse that cannot play offers Try again and Download', (
      tester,
    ) async {
      final player = FakePlayer();
      final app = await TestApp.pump(
        tester,
        location: '/surah/112',
        overrides: [
          recitationPlayerFactoryProvider.overrideWithValue(() => player),
          recitationArtworkProvider.overrideWith((ref) async => null),
        ],
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(AyahTile.keyFor('112:1')),
          matching: find.byTooltip('Play from this verse'),
        ),
      );
      await app.settle(tester);
      expect(find.byTooltip('Stop'), findsOneWidget);

      player.emitError();
      await tester.pump(const Duration(seconds: 2)); // the retry
      player.emitError();
      await app.settle(tester);
      expect(
        find.text("Couldn't play this verse. Check your connection."),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);

      // The full player opens from the bar.
      await tester.tap(find.byKey(const ValueKey('player-bar-open')));
      await app.settle(tester);
      expect(find.text('Repeat each verse'), findsOneWidget);
      expect(find.byKey(const ValueKey('repeat-choices')), findsOneWidget);
      expect(find.text('Loop'), findsOneWidget);
      await app.dispose(tester);
    });
  });

  group('splash', () {
    Future<void> pumpSplash(WidgetTester tester, {required bool installing}) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: LoadingSplash(installing: installing),
          ),
        );

    testWidgets('the mark matches the native launch screen', (tester) async {
      await pumpSplash(tester, installing: false);
      final mark = find.byKey(const ValueKey('splash-mark'));
      expect(tester.getSize(mark), const Size.square(SplashLogoPainter.extent));
      expect(tester.getCenter(mark), tester.getCenter(find.byType(Scaffold)));
      // The launch images are rendered from this same painter.
      expect(
        tester.widget<CustomPaint>(mark).painter,
        isA<SplashLogoPainter>(),
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        MihrabMarkPainter.brandGreen,
      );
    });

    testWidgets('progress shows only while the Quran is installed', (
      tester,
    ) async {
      double progressOpacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byKey(const ValueKey('splash-progress')),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      await pumpSplash(tester, installing: false);
      expect(progressOpacity(), 0);
      await pumpSplash(tester, installing: true);
      expect(progressOpacity(), 1);
    });
  });

  testWidgets('a long section opens and closes; a short one has no toggle', (
    tester,
  ) async {
    Future<void> pump(double height) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ExpandableSection(
              collapsedHeight: 100,
              child: SizedBox(height: height, width: 200),
            ),
          ),
        ),
      ),
    );
    await pump(60);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('expandable-toggle')), findsNothing);

    await pump(400);
    await tester.pumpAndSettle();
    final section = find.byType(ExpandableSection);
    expect(tester.getSize(section).height, lessThan(200));
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(tester.getSize(section).height, greaterThan(400));
    expect(find.text('Show less'), findsOneWidget);
  });
}
