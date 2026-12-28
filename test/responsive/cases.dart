import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/bookmark_repository.dart';
import 'package:quran_app/data/hadith/hadith_bookmark_repository.dart';
import 'package:quran_app/domain/models/bookmark.dart';
import 'package:quran_app/domain/models/hadith.dart';
import 'package:quran_app/features/audio/recitation_controller.dart';
import 'package:quran_app/features/audio/recitation_player.dart';
import 'package:quran_app/features/hadith/hadith_providers.dart';
import 'package:quran_app/providers.dart';

import '../features/audio/recitation_controller_test.dart' show FakePlayer;
import '../helpers/layout_sweep.dart';
import '../helpers/test_app.dart';

Finder key(String value) => find.byKey(ValueKey(value));

Future<void> Function(WidgetTester, TestApp) _tap(Finder finder) =>
    (tester, app) async {
      await tester.ensureVisible(finder.first);
      await app.settle(tester);
      await tester.tap(finder.first);
      await app.settle(tester);
    };

Future<void> Function(WidgetTester, TestApp) _tapDown(Finder finder) =>
    (tester, app) async {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _tap(finder)(tester, app);
    };

const _typing = {
  '/',
  '/surahs',
  '/search',
  '/search?q=patience',
  '/hadith/search',
  '/bookmarks',
};

/// Every page.
final pages = [
  for (final location in [
    '/',
    '/surahs',
    '/juz',
    '/hadith',
    '/hadith/search',
    '/search',
    '/search?q=patience',
    '/search?q=2:255',
    '/search?q=zzzz',
    '/bookmarks',
    '/surah/2?ayah=255',
    '/surah/1',
    '/juz/30',
    '/mushaf?page=1',
    '/mushaf?page=604',
    '/ayah/2/255',
    '/settings',
    '/settings/translations',
    '/settings/recitation',
    '/about',
    '/khatam',
    '/stats',
    '/names',
    '/duas',
    '/duas/sleep',
    '/duas/daily',
    '/alarm',
    '/qibla',
    '/calendar',
    '/ask?q=patience',
    '/nowhere',
  ])
    at(location, keyboard: _typing.contains(location)),
];

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

/// Installs a two-hadith collection with long texts and names.
Future<void> _installHadith(WidgetTester tester, TestApp app) async {
  final container = _container(tester);
  final store = container.read(hadithStoreProvider);
  await tester.runAsync(() async {
    store.directory.createSync(recursive: true);
    final pack = File('${store.directory.path}/pack.gz')
      ..writeAsBytesSync(
        gzip.encode(
          utf8.encode(
            jsonEncode({
              'format': 1,
              'collection': 'bukhari',
              'books': [
                {
                  'id': 1,
                  'name': 'Virtues and Merits of the Prophet and Companions',
                  'count': 2,
                },
              ],
              'chapters': [
                {
                  'id': 1,
                  'book': 1,
                  'number': '1',
                  'ar': 'باب كيف كان بدء الوحي ' * 4,
                  'en': 'How the revelation started ' * 4,
                },
              ],
              'hadiths': [
                for (final n in ['1', '5641,5642'])
                  {
                    'urn': 1,
                    'n': n,
                    'book': 1,
                    'ch': 1,
                    'ar': 'إنما الأعمال بالنيات ' * 20,
                    'en': 'Actions are judged by intentions. ' * 20,
                    'ur': 'اعمال کا دارومدار نیتوں پر ہے۔ ' * 20,
                    'grade': 'Sahih',
                    'gradeAr': 'صحيح',
                  },
              ],
            }),
          ),
        ),
      );
    await store.install(HadithCollection.bukhari, pack);
  });
  container
    ..invalidate(installedHadithProvider)
    ..invalidate(hadithBookProvider);
  await app.settle(tester);
}

/// Saves verses and hadith with long notes and collection names.
Future<void> _saveBookmarks(WidgetTester tester, TestApp app) async {
  final long = 'A long collection name ' * 5;
  final name = long.substring(0, Bookmark.maxCollectionLength).trim();
  final verses = BookmarkRepository(app.user);
  final hadith = HadithBookmarkRepository(app.user);
  const bukhari = HadithCollection.bukhari;
  // One at a time: the app reads the database between two writes.
  for (final write in <Future<Object?> Function()>[
    for (final key in ['2:255', '18:10']) ...[
      () => verses.toggle(key),
      () => verses.setNote(key, 'A note to remember this verse by. ' * 6),
      () => verses.setCollection(key, name),
    ],
    () => hadith.toggle(bukhari, '1'),
    () => hadith.setNote(bukhari, '1', 'A long note. ' * 9),
    () => hadith.setCollection(bukhari, '1', name),
  ]) {
    await tester.runAsync(write);
    await app.settle(tester);
  }
}

/// Starts a recitation, so the player bar shows.
Future<void> _recite(WidgetTester tester, TestApp app) async {
  final container = _container(tester);
  final surahs = await container.read(surahsProvider.future);
  await tester.runAsync(
    () => container
        .read(recitationControllerProvider.notifier)
        .playSurah(surahs[2], fromAyah: 1),
  );
  await app.settle(tester);
  expect(key('player-bar-open'), findsOneWidget);
}

List<Override> _player() => [
  recitationPlayerFactoryProvider.overrideWithValue(FakePlayer.new),
  recitationArtworkProvider.overrideWith((ref) async => null),
];

typedef _Open = Future<void> Function(WidgetTester, TestApp);

_Open _then(List<_Open> steps) => (tester, app) async {
  for (final step in steps) {
    await step(tester, app);
  }
};

/// Screens with something in them, and what opens from those.
final filled = [
  for (final location in [
    '/hadith',
    '/hadith/bukhari',
    '/hadith/bukhari/book/1',
    '/hadith/bukhari/1',
  ])
    at(location, name: '$location, downloaded', open: _installHadith),
  at(
    '/hadith/bukhari',
    name: 'go to hadith',
    keyboard: true,
    open: _then([_installHadith, _tap(key('go-to-hadith'))]),
  ),
  at(
    '/hadith/bukhari/book/1',
    name: 'hadith actions',
    open: _then([
      _installHadith,
      (tester, app) async {
        await tester.longPress(key('hadith-1'));
        await app.settle(tester);
        expect(key('hadith-copy-both'), findsOneWidget);
      },
    ]),
  ),
  at('/bookmarks', name: 'saved verses', keyboard: true, open: _saveBookmarks),
  at(
    '/bookmarks',
    name: 'saved hadith',
    open: _then([
      _saveBookmarks,
      _tap(
        find
            .descendant(of: key('saved-kind'), matching: find.byType(Text))
            .last,
      ),
    ]),
  ),
  for (final (name, icon) in [
    ('bookmark note', Icons.edit_note),
    ('bookmark collection', Icons.folder_outlined),
  ])
    at(
      '/bookmarks',
      name: name,
      keyboard: true,
      open: _then([
        _saveBookmarks,
        (tester, app) async {
          await _tap(find.byIcon(Icons.more_vert))(tester, app);
          await tester.tap(find.widgetWithIcon(ListTile, icon).last);
          await app.settle(tester);
          expect(find.byType(AlertDialog), findsOneWidget);
        },
      ]),
    ),
  for (final location in ['/', '/surah/3', '/mushaf?page=50'])
    at(
      location,
      name: '$location, reciting',
      overrides: _player,
      open: _recite,
    ),
  at(
    '/surah/3',
    name: 'player',
    overrides: _player,
    open: _then([_recite, _tap(key('player-bar-open'))]),
  ),
  at(
    '/surah/3',
    name: 'play a range',
    keyboard: true,
    overrides: _player,
    open: _then([
      _recite,
      _tap(key('player-bar-open')),
      _tap(key('play-range')),
      (tester, app) async => expect(find.byType(AlertDialog), findsOneWidget),
    ]),
  ),
  at('/alarm', name: 'alarm sound', open: _tapDown(key('alarm-sound'))),
  at('/khatam', name: 'khatam started', open: _tapDown(key('khatam-start'))),
];

/// Sheets, dialogs and the alarm's screens.
final sheets = [
  at(
    '/surah/2?ayah=255',
    name: 'verse actions',
    open: _tap(find.byIcon(Icons.more_horiz)),
  ),
  at(
    '/surah/2?ayah=255',
    name: 'share as image',
    open: (tester, app) async {
      await _tap(find.byIcon(Icons.more_horiz))(tester, app);
      await _tap(find.byIcon(Icons.image_outlined))(tester, app);
      expect(key('share-image'), findsOneWidget);
    },
  ),
  at(
    '/surah/2?ayah=255',
    name: 'word by word',
    open: (tester, app) async {
      await _tap(find.byIcon(Icons.more_horiz))(tester, app);
      await _tap(find.byIcon(Icons.view_module_outlined))(tester, app);
      expect(key('word-by-word'), findsOneWidget);
    },
  ),
  at(
    '/surah/2?ayah=255',
    name: 'jump to a verse',
    keyboard: true,
    open: _tap(key('reader-title')),
  ),
  at(
    '/surah/2?ayah=255',
    name: 'reading display',
    open: _tap(find.byIcon(Icons.text_fields)),
  ),
  at(
    '/mushaf?page=3',
    name: 'mushaf text size',
    open: _tap(find.byIcon(Icons.text_fields)),
  ),
  at(
    '/mushaf?page=3',
    name: 'go to page',
    keyboard: true,
    open: _tap(key('mushaf-title')),
  ),
  at('/search', name: 'search filters', open: _tap(find.byIcon(Icons.tune))),
  at('/search', name: 'voice language', open: _tap(key('voice-search'))),
  at(
    '/settings',
    name: 'app language',
    open: _tap(find.byIcon(Icons.language)),
  ),
  at(
    '/settings',
    name: 'reset progress',
    open: _tapDown(find.byIcon(Icons.restart_alt)),
  ),
  at(
    '/surahs',
    name: 'surah actions',
    open: (tester, app) async {
      await tester.longPress(find.byType(ListTile).first);
      await app.settle(tester);
      expect(key('toggle-quick-access'), findsOneWidget);
    },
  ),
  at(
    '/',
    name: 'the alarm ringing',
    open: (tester, app) async {
      app.alarms.ring(1);
      await app.settle(tester);
      expect(key('ring-snooze'), findsOneWidget);
    },
  ),
  for (final task in ['phrase', 'shake', 'ayah'])
    at(
      '/',
      name: 'alarm task: $task',
      prefs: {
        'alarm.fajr':
            '{"enabled":true,"minutes":300,"task":"$task","snooze":true}',
      },
      open: (tester, app) async {
        app.alarms.ring(1);
        await app.settle(tester);
        await _tap(key('ring-turn-off'))(tester, app);
        expect(key('ring-snooze'), findsNothing);
      },
    ),
];
