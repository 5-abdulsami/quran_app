import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran_app/data/recitation_audio_store.dart';
import 'package:quran_app/domain/audio_download_target.dart';
import 'package:quran_app/domain/models/reciter.dart';
import 'package:quran_app/features/audio/audio_downloads.dart';
import 'package:quran_app/features/audio/network_status.dart';
import 'package:quran_app/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_databases.dart';

/// A network the test switches between Wi-Fi and mobile data.
class FakeNetwork implements NetworkStatus {
  FakeNetwork({this.unmetered = true});

  bool unmetered;
  final _changes = StreamController<void>.broadcast();

  void switchTo({required bool wifi}) {
    unmetered = wifi;
    _changes.add(null);
  }

  @override
  Future<bool> isUnmetered() async => unmetered;

  @override
  Stream<void> get changes => _changes.stream;
}

final _mp3 = Uint8List.fromList([0x49, 0x44, 0x33, ...List.filled(200, 0)]);

void main() {
  late ProviderContainer container;
  late Directory audioDir;
  late FakeNetwork network;
  late SharedPreferences prefs;
  var online = true;
  final requested = <String>[];

  Future<void> setUpContainer({
    Map<String, Object> preferences = const {},
  }) async {
    // These tests follow the Arabic recitation alone.
    SharedPreferences.setMockInitialValues({
      'settings.recitationMode': 'arabic',
      ...preferences,
    });
    prefs = await SharedPreferences.getInstance();
    audioDir = Directory.systemTemp.createTempSync('quran_audio_');
    network = FakeNetwork();
    online = true;
    requested.clear();
    final content = await openBundledContentDb();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentDatabaseProvider.overrideWithValue(content),
        networkStatusProvider.overrideWithValue(network),
        recitationAudioStoreProvider.overrideWithValue(
          RecitationAudioStore(
            directory: audioDir,
            client: MockClient((request) async {
              requested.add(request.url.pathSegments.last);
              if (!online) throw http.ClientException('offline');
              return http.Response.bytes(_mp3, 200);
            }),
          ),
        ),
      ],
    );
    container.listen(audioDownloadsProvider, (_, _) {});
    addTearDown(container.dispose);
  }

  AudioDownloadsController downloads() =>
      container.read(audioDownloadsProvider.notifier);
  AudioDownloadsState state() => container.read(audioDownloadsProvider);

  /// Waits until the queue has nothing running.
  Future<void> drain() async {
    for (var i = 0; i < 3000; i++) {
      final s = state();
      if (s.active == null &&
          (s.queued.isEmpty || s.failed || s.waitingForWifi)) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('downloads never settled');
  }

  /// The synchronous "downloaded" sets read async data: load it first, as
  /// the screens' rebuilds do.
  Future<void> loaded() async {
    await container.read(surahsProvider.future);
    await container.read(juzsProvider.future);
    await container.read(
      downloadedAudioProvider(Reciters.arabic.first.id).future,
    );
  }

  bool saved(String name) =>
      File('${audioDir.path}/${Reciters.arabic.first.id}/$name').existsSync();

  test('targets download one at a time and nothing stays pending', () async {
    await setUpContainer();
    await downloads().enqueue(const [SurahDownload(112), SurahDownload(114)]);
    await drain();
    expect(saved('112004.mp3'), isTrue);
    expect(saved('114006.mp3'), isTrue);
    expect(saved('001001.mp3'), isTrue, reason: 'the basmalah');
    expect(state().isIdle, isTrue);
    expect(prefs.getStringList('audio.downloads.pending'), isNull);
    await loaded();
    expect(container.read(downloadedSurahsProvider), containsAll([112, 114]));
  });

  test('a juz downloads every verse it holds', () async {
    await setUpContainer();
    await downloads().download(const JuzDownload(30));
    await drain();
    expect(saved('078001.mp3'), isTrue);
    expect(saved('114006.mp3'), isTrue);
    await loaded();
    expect(container.read(downloadedJuzProvider), contains(30));
  });

  test('a failure pauses the queue, keeps it, and retry finishes it', () async {
    await setUpContainer();
    online = false;
    await downloads().enqueue(const [SurahDownload(112), SurahDownload(114)]);
    await drain();
    expect(state().failed, isTrue);
    expect(state().queued, [
      const SurahDownload(112),
      const SurahDownload(114),
    ]);
    expect(prefs.getStringList('audio.downloads.pending'), ['s:112', 's:114']);

    online = true;
    await downloads().retry();
    await drain();
    expect(state().isIdle, isTrue);
    expect(saved('114006.mp3'), isTrue);
  });

  test('"Wi-Fi only" waits for Wi-Fi, then carries on', () async {
    await setUpContainer(preferences: {'settings.recitation.wifiOnly': true});
    network.unmetered = false;
    await downloads().download(const SurahDownload(112));
    await drain();
    expect(state().waitingForWifi, isTrue);
    expect(requested, isEmpty);

    network.switchTo(wifi: true);
    await drain();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await drain();
    expect(state().isIdle, isTrue);
    expect(saved('112004.mp3'), isTrue);
  });

  test('downloads left unfinished resume on the next launch', () async {
    await setUpContainer(
      preferences: {
        'audio.downloads.pending': ['s:112', 'nonsense'],
      },
    );
    await downloads().resumePending();
    await drain();
    expect(saved('112004.mp3'), isTrue);
    expect(state().isIdle, isTrue);
  });

  test('a queued target can be cancelled', () async {
    await setUpContainer(preferences: {'settings.recitation.wifiOnly': true});
    network.unmetered = false;
    await downloads().enqueue(const [SurahDownload(112), SurahDownload(114)]);
    await drain();
    expect(state().waitingForWifi, isTrue);
    await downloads().cancel(const SurahDownload(114));
    expect(state().pending, isNot(contains(const SurahDownload(114))));
    await downloads().cancelAll();
    expect(state().isIdle, isTrue);
  });

  test('the size estimate counts only what is missing', () async {
    await setUpContainer();
    final before = await container.read(
      downloadEstimateProvider(const SurahDownload(112)).future,
    );
    expect(before, greaterThan(10000));
    await downloads().download(const SurahDownload(112));
    await drain();
    container.invalidate(downloadEstimateProvider(const SurahDownload(112)));
    final after = await container.read(
      downloadEstimateProvider(const SurahDownload(112)).future,
    );
    expect(after, 0);
  });
}
