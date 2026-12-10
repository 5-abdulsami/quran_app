import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/models/surah.dart';
import 'package:quran_app/features/audio/recitation_controller.dart';
import 'package:quran_app/features/audio/recitation_player.dart';
import 'package:quran_app/features/settings/settings_controller.dart';
import 'package:quran_app/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what the controller asks of the player, and lets a test play the
/// part of the audio engine (index changes, errors).
class FakePlayer implements RecitationPlayer {
  final _states = StreamController<(bool, RecitationPlayback)>.broadcast();
  final _index = StreamController<int?>.broadcast();
  final _errors = StreamController<Object>.broadcast();

  final loads = <(List<RecitationSource>, int)>[];
  final calls = <String>[];
  double speed = 1;
  bool loop = false;
  bool failNextLoad = false;

  @override
  bool playing = false;

  void emitIndex(int i) => _index.add(i);
  void emitError() => _errors.add(Exception('network'));

  @override
  Stream<(bool, RecitationPlayback)> get states => _states.stream;
  @override
  Stream<int?> get currentIndex => _index.stream;
  @override
  Stream<Object> get errors => _errors.stream;
  @override
  Stream<Duration> get positions => const Stream.empty();
  @override
  Duration get position => Duration.zero;
  @override
  Duration? get duration => null;

  @override
  Future<void> load(
    List<RecitationSource> sources, {
    int initialIndex = 0,
  }) async {
    loads.add((sources, initialIndex));
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('load failed');
    }
  }

  @override
  Future<void> play() async {
    playing = true;
    calls.add('play');
    _states.add((true, RecitationPlayback.ready));
  }

  @override
  Future<void> pause() async {
    playing = false;
    calls.add('pause');
    _states.add((false, RecitationPlayback.ready));
  }

  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> seekToTrack(int index) async => calls.add('seek:$index');
  @override
  Future<void> setSpeed(double speed) async => this.speed = speed;
  @override
  Future<void> setLoop({required bool loop}) async => this.loop = loop;
  @override
  Future<void> dispose() async {}
}

Surah _surah(int number, int ayahs) => Surah(
  number: number,
  nameArabic: '',
  nameSimple: 'S$number',
  nameTranslated: '',
  revelationPlace: RevelationPlace.makkah,
  ayahCount: ayahs,
  bismillahPre: number != 1 && number != 9,
  pageStart: 1,
  pageEnd: 1,
);

void main() {
  late FakePlayer player;
  late ProviderContainer container;

  RecitationController controller() =>
      container.read(recitationControllerProvider.notifier);
  RecitationState state() => container.read(recitationControllerProvider);
  List<String> files(List<RecitationSource> sources) => [
    for (final s in sources) s.uri.pathSegments.last,
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'settings.recitation.speed': 1.25,
      // These tests follow the Arabic recitation alone.
      'settings.recitationMode': 'arabic',
    });
    final prefs = await SharedPreferences.getInstance();
    player = FakePlayer();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        audioStoreDirectoryProvider.overrideWithValue(
          Directory.systemTemp.createTempSync('quran_audio_'),
        ),
        recitationArtworkProvider.overrideWith((ref) async => null),
        recitationPlayerFactoryProvider.overrideWithValue(() => player),
      ],
    );
    // Keep the controller alive for the whole test.
    container.listen(recitationControllerProvider, (_, _) {});
  });
  tearDown(() => container.dispose());

  test('plays a surah from a verse at the saved speed', () async {
    await controller().playSurah(_surah(112, 4), fromAyah: 2);
    final (sources, index) = player.loads.single;
    expect(files(sources), ['112002.mp3', '112003.mp3', '112004.mp3']);
    expect(index, 0);
    expect(player.speed, 1.25);
    expect(player.calls, contains('play'));
    expect(state().current?.verseKey, '112:2');
    expect(state().playing, isTrue);
  });

  test('a range plays only its verses', () async {
    await controller().playSurah(_surah(2, 286), fromAyah: 255, toAyah: 257);
    expect(files(player.loads.single.$1), [
      '002255.mp3',
      '002256.mp3',
      '002257.mp3',
    ]);
  });

  test(
    'changing the repeat rebuilds the queue from the current verse',
    () async {
      await controller().playSurah(_surah(112, 4), fromAyah: 2);
      player.emitIndex(1); // now on 112:3
      await pumpEventQueue();
      await controller().setVerseRepeat(2);
      expect(files(player.loads.last.$1), [
        '112003.mp3',
        '112003.mp3',
        '112004.mp3',
        '112004.mp3',
      ]);
      expect(state().verseRepeat, 2);
      // Next verse skips the repeats.
      await controller().nextVerse();
      expect(player.calls.last, 'seek:2');
    },
  );

  test('loop and speed reach the player', () async {
    await controller().playSurah(_surah(112, 4));
    await controller().setLoop(loop: true);
    expect(player.loop, isTrue);
    await container
        .read(settingsControllerProvider.notifier)
        .setPlaybackSpeed(0.75);
    expect(player.speed, 0.75);
  });

  test('a failed verse is retried once, then playback stalls', () async {
    await controller().playSurah(_surah(112, 4));
    player.emitError();
    await pumpEventQueue();
    expect(state().stalled, isFalse);
    await Future<void>.delayed(
      RecitationController.retryDelay + const Duration(milliseconds: 100),
    );
    expect(player.loads, hasLength(2), reason: 'retried once');

    player.emitError();
    await pumpEventQueue();
    expect(state().stalled, isTrue);
    expect(state().failures, 1);
    expect(state().active, isTrue, reason: 'the queue is kept');
    expect(player.calls.last, 'pause');

    await controller().retry();
    expect(state().stalled, isFalse);
    expect(player.loads, hasLength(3));
    expect(player.loads.last.$2, 0, reason: 'resumes at the failed verse');
  });

  test('a load that fails is retried the same way', () async {
    player.failNextLoad = true;
    await controller().playSurah(_surah(112, 4));
    await Future<void>.delayed(
      RecitationController.retryDelay + const Duration(milliseconds: 100),
    );
    expect(player.loads, hasLength(2));
    expect(state().stalled, isFalse);
  });

  test('the sleep timer pauses and turns itself off', () async {
    await controller().playSurah(_surah(112, 4));
    controller().setSleepTimer(const Duration(milliseconds: 50));
    expect(state().sleepTimerOn, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(player.calls.last, 'pause');
    expect(state().sleepTimerOn, isFalse);
  });

  test('"end of surah" pauses where the next surah begins', () async {
    await controller().playVerses([(_surah(113, 5), 5), (_surah(114, 6), 1)]);
    controller().sleepAtEndOfSurah();
    // Queue: 113:5, basmalah (114), 114:1.
    player.emitIndex(1);
    await pumpEventQueue();
    expect(player.calls.last, 'pause');
    expect(state().sleepTimerOn, isFalse);
  });

  test('stop clears the queue but keeps the repeat choice', () async {
    await controller().playSurah(_surah(112, 4));
    await controller().setVerseRepeat(3);
    await controller().stop();
    expect(state().active, isFalse);
    expect(state().verseRepeat, 3);
  });
}
