import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/reading_position_repository.dart';
import 'package:quran_app/domain/models/bookmark.dart';
import 'package:quran_app/features/audio/recitation_controller.dart';
import 'package:quran_app/features/audio/recitation_follow.dart';
import 'package:quran_app/features/audio/recitation_player.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/providers.dart';

import '../helpers/test_app.dart';
import 'audio/recitation_controller_test.dart' show FakePlayer;

void main() {
  test('a hand scroll pauses following for a few seconds', () {
    final now = DateTime(2026, 1, 5, 9);
    expect(recitationFollowPaused(null, now: now), isFalse);
    expect(
      recitationFollowPaused(
        now.subtract(const Duration(seconds: 1)),
        now: now,
      ),
      isTrue,
    );
    expect(
      recitationFollowPaused(now.subtract(recitationFollowPause), now: now),
      isFalse,
    );
  });

  Future<(TestApp, FakePlayer, ProviderContainer)> open(
    WidgetTester tester,
    String location, {
    Size size = const Size(420, 900),
  }) async {
    final player = FakePlayer();
    final app = await TestApp.pump(
      tester,
      location: location,
      size: size,
      overrides: [
        recitationPlayerFactoryProvider.overrideWithValue(() => player),
        recitationArtworkProvider.overrideWith((ref) async => null),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    return (app, player, container);
  }

  /// Plays [verseKey]'s surah from its first verse, then moves the player
  /// to [verseKey].
  Future<void> reciteTo(
    WidgetTester tester,
    TestApp app,
    FakePlayer player,
    ProviderContainer container,
    String verseKey,
  ) async {
    final controller = container.read(recitationControllerProvider.notifier);
    if (container.read(recitationControllerProvider).queue.isEmpty) {
      final number = int.parse(verseKey.split(':').first);
      final surah = (await container.read(surahsProvider.future))[number - 1];
      await tester.runAsync(() => controller.playSurah(surah, fromAyah: 1));
      await app.settle(tester);
    }
    final queue = container.read(recitationControllerProvider).queue;
    player.emitIndex(
      queue.indexWhere((t) => !t.isBasmalah && t.verseKey == verseKey),
    );
    await app.settle(tester);
  }

  double screenShare(WidgetTester tester, Finder tile) =>
      tester.getTopLeft(tile).dy /
      tester.view.physicalSize.height *
      tester.view.devicePixelRatio;

  testWidgets('the reader brings the recited verse near the top, then '
      'leaves a verse already in view where it is', (tester) async {
    // Tall enough for a few verses at once in the test font.
    final (app, player, container) = await open(
      tester,
      '/surah/55',
      size: const Size(420, 2400),
    );
    await reciteTo(tester, app, player, container, '55:30');
    final tile = find.byKey(AyahTile.keyFor('55:30'));
    expect(tile, findsOneWidget);
    expect(screenShare(tester, tile), lessThan(0.3));

    // The next verse is already in view: nothing moves.
    final before = tester.getTopLeft(tile).dy;
    await reciteTo(tester, app, player, container, '55:31');
    expect(tester.getTopLeft(tile).dy, before);
    await app.dispose(tester);
  });

  testWidgets('after a hand scroll, recitation does not pull the reader '
      'back', (tester) async {
    final (app, player, container) = await open(tester, '/surah/2');
    await reciteTo(tester, app, player, container, '2:5');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await app.settle(tester);
    await reciteTo(tester, app, player, container, '2:100');
    expect(find.byKey(AyahTile.keyFor('2:100')), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('the mushaf follows verse by verse within a page', (
    tester,
  ) async {
    final (app, player, container) = await open(tester, '/mushaf?page=2');
    // 2:20 is on page 4; pages run several screens long.
    await reciteTo(tester, app, player, container, '2:20');
    // The place is saved shortly after the screen settles.
    await tester.pump(const Duration(seconds: 1));
    await app.settle(tester);
    final saved = await tester.runAsync(
      () => ReadingPositionRepository(app.user).position(ReadingMode.page, 4),
    );
    // The verse at the top of the screen is the one recited (or the end of
    // the one before it, sharing its first line).
    expect(saved?.verseKey, anyOf('2:19', '2:20'));
    await app.dispose(tester);
  });
}
