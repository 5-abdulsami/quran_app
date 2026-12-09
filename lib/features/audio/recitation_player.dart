import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// One file to play, with what the notification and lock screen show.
@immutable
class RecitationSource {
  const RecitationSource({
    required this.uri,
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.artUri,
  });

  final Uri uri;

  /// Unique within a queue (the same file can recur, e.g. the basmalah).
  final String id;
  final String title;
  final String artist;
  final String album;
  final Uri? artUri;
}

/// Thrown by [RecitationPlayer.load] when a newer load replaced it.
class RecitationLoadInterrupted implements Exception {
  const RecitationLoadInterrupted();
}

/// Where the player is in loading and playing its queue.
enum RecitationPlayback { idle, loading, ready, completed }

/// The audio engine the recitation controller drives.
///
/// An interface, so the controller's rules (repeat, sleep timer, retry,
/// verse navigation) are tested with a fake and never touch platform audio.
abstract interface class RecitationPlayer {
  Stream<(bool playing, RecitationPlayback playback)> get states;
  Stream<int?> get currentIndex;

  /// Errors while loading or playing a track.
  Stream<Object> get errors;
  Stream<Duration> get positions;

  bool get playing;
  Duration get position;
  Duration? get duration;

  /// Replaces the queue and loads it at [initialIndex]. Throws
  /// [RecitationLoadInterrupted] when a newer call replaced this one.
  Future<void> load(List<RecitationSource> sources, {int initialIndex = 0});
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seekToTrack(int index);
  Future<void> setSpeed(double speed);

  /// Plays the whole queue again from the start when it ends.
  Future<void> setLoop({required bool loop});
  Future<void> dispose();
}

/// [RecitationPlayer] on just_audio, with background playback and media
/// controls from just_audio_background.
class JustAudioRecitationPlayer implements RecitationPlayer {
  final _player = AudioPlayer();

  @override
  Stream<(bool, RecitationPlayback)> get states =>
      _player.playerStateStream.map(
        (s) => (
          s.playing,
          switch (s.processingState) {
            ProcessingState.idle => RecitationPlayback.idle,
            ProcessingState.loading ||
            ProcessingState.buffering => RecitationPlayback.loading,
            ProcessingState.ready => RecitationPlayback.ready,
            ProcessingState.completed => RecitationPlayback.completed,
          },
        ),
      );

  @override
  Stream<int?> get currentIndex => _player.currentIndexStream;

  @override
  Stream<Object> get errors => _player.errorStream;

  @override
  Stream<Duration> get positions => _player.positionStream;

  @override
  bool get playing => _player.playing;

  @override
  Duration get position => _player.position;

  @override
  Duration? get duration => _player.duration;

  @override
  Future<void> load(
    List<RecitationSource> sources, {
    int initialIndex = 0,
  }) async {
    try {
      await _setSources(sources, initialIndex);
    } on PlayerInterruptedException {
      throw const RecitationLoadInterrupted();
    }
  }

  Future<void> _setSources(List<RecitationSource> sources, int initialIndex) {
    return _player.setAudioSources([
      for (final source in sources)
        AudioSource.uri(
          source.uri,
          tag: MediaItem(
            id: source.id,
            title: source.title,
            artist: source.artist,
            album: source.album,
            artUri: source.artUri,
          ),
        ),
    ], initialIndex: initialIndex);
  }

  // just_audio's play() completes only when playback ends or pauses, so it
  // is never awaited.
  @override
  Future<void> play() async => unawaited(_player.play());

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seekToTrack(int index) =>
      _player.seek(Duration.zero, index: index);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setLoop({required bool loop}) =>
      _player.setLoopMode(loop ? LoopMode.all : LoopMode.off);

  @override
  Future<void> dispose() => _player.dispose();
}

/// The app icon as a file, for the notification and lock-screen artwork
/// (media sessions take a URI, not an asset). Null when it cannot be written.
final recitationArtworkProvider = FutureProvider<Uri?>((ref) async {
  try {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'recitation_artwork.png'));
    if (!await file.exists()) {
      final bytes = await rootBundle.load(artworkAsset);
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
    }
    return file.uri;
  } on Object {
    return null;
  }
});

/// The bundled artwork (pubspec.yaml).
const artworkAsset = 'assets/icon/icon.png';

/// Background playback's setup (notification and lock-screen controls).
/// [main] starts it without holding up the first frame; the player is only
/// created once it is done. Overridden after bootstrap; already done in
/// tests.
final backgroundAudioReadyProvider = Provider<Future<void>>(
  (ref) => Future.value(),
);

/// Creates the player on first use. Overridden in tests with a fake.
final recitationPlayerFactoryProvider = Provider<RecitationPlayer Function()>(
  (ref) => JustAudioRecitationPlayer.new,
);
