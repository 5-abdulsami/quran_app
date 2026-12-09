import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/surah.dart';
import '../../domain/recitation_queue.dart';
import '../../providers.dart';
import '../settings/settings_controller.dart';
import 'recitation_player.dart';

/// What the recitation player is doing.
@immutable
class RecitationState {
  const RecitationState({
    this.queue = const [],
    this.index,
    this.playing = false,
    this.buffering = false,
    this.stalled = false,
    this.failures = 0,
    this.verseRepeat = 1,
    this.loop = false,
    this.sleepAt,
    this.sleepAtSurahEnd = false,
  });

  /// How many times each verse can be set to repeat.
  static const List<int> repeatChoices = [1, 2, 3, 5, 10];

  final List<RecitationTrack> queue;
  final int? index;
  final bool playing;
  final bool buffering;

  /// Playback stopped on a track that failed even after a retry (usually no
  /// connection). The queue is kept, so [RecitationController.retry]
  /// resumes where it stopped.
  final bool stalled;

  /// Counts playback failures, so listeners can react to each new one.
  final int failures;

  /// Each verse is recited this many times in a row (for memorisation).
  final int verseRepeat;

  /// The whole selection starts again when it ends.
  final bool loop;

  /// When the sleep timer pauses playback, if set.
  final DateTime? sleepAt;

  /// The sleep timer pauses at the end of the current surah.
  final bool sleepAtSurahEnd;

  RecitationTrack? get current => switch (index) {
    final i? when i < queue.length => queue[i],
    _ => null,
  };

  /// Whether anything is loaded (playing, paused or stalled).
  bool get active => current != null;

  bool get sleepTimerOn => sleepAt != null || sleepAtSurahEnd;

  RecitationState copyWith({
    List<RecitationTrack>? queue,
    int? index,
    bool? playing,
    bool? buffering,
    bool? stalled,
    int? failures,
    int? verseRepeat,
    bool? loop,
    DateTime? Function()? sleepAt,
    bool? sleepAtSurahEnd,
  }) => RecitationState(
    queue: queue ?? this.queue,
    index: index ?? this.index,
    playing: playing ?? this.playing,
    buffering: buffering ?? this.buffering,
    stalled: stalled ?? this.stalled,
    failures: failures ?? this.failures,
    verseRepeat: verseRepeat ?? this.verseRepeat,
    loop: loop ?? this.loop,
    sleepAt: sleepAt != null ? sleepAt() : this.sleepAt,
    sleepAtSurahEnd: sleepAtSurahEnd ?? this.sleepAtSurahEnd,
  );

  /// Nothing loaded, keeping the listener's choices (repeat, loop) and the
  /// failure count.
  RecitationState cleared() =>
      RecitationState(failures: failures, verseRepeat: verseRepeat, loop: loop);
}

/// Plays verses: streamed, or from downloads when present, with lock-screen
/// and notification controls, repeat, loop, speed and a sleep timer.
///
/// A track that fails is retried once; if it fails again, playback stalls
/// (keeping the queue) so the listener can retry or download the surah.
///
/// The player is created on first use, so screens (and tests) that never
/// play anything never touch the audio plugins.
class RecitationController extends Notifier<RecitationState> {
  RecitationPlayer? _player;
  final _subscriptions = <StreamSubscription<Object?>>[];

  /// The verses last asked for, so a change of repeat can rebuild the queue.
  List<(Surah, int)> _verses = const [];

  /// The sources of the queue last loaded, for retries.
  List<RecitationSource> _lastSources = const [];

  /// The queue index already retried once after a failure.
  int? _retriedIndex;
  Timer? _retryTimer;
  Timer? _sleepTimer;

  /// The surah being recited when "end of surah" was chosen.
  int? _sleepSurah;

  static const retryDelay = Duration(milliseconds: 1500);

  @override
  RecitationState build() {
    ref.onDispose(() {
      _retryTimer?.cancel();
      _sleepTimer?.cancel();
      for (final s in _subscriptions) {
        s.cancel();
      }
      _player?.dispose();
    });
    ref.listen(settingsControllerProvider.select((s) => s.playbackSpeed), (
      _,
      speed,
    ) {
      _player?.setSpeed(speed);
    });
    return const RecitationState();
  }

  RecitationPlayer _ensurePlayer() {
    if (_player case final player?) return player;
    final player = _player = ref.read(recitationPlayerFactoryProvider)();
    _subscriptions
      ..add(
        player.states.listen((s) {
          final (playing, playback) = s;
          if (playback == RecitationPlayback.completed) {
            // The end of the queue: clear the player away.
            unawaited(stop());
            return;
          }
          if (!state.active) return;
          state = state.copyWith(
            playing: playing,
            buffering: playback == RecitationPlayback.loading,
          );
        }),
      )
      ..add(player.currentIndex.listen(_onIndex))
      ..add(player.errors.listen((_) => _onFailure()));
    return player;
  }

  void _onIndex(int? i) {
    if (i == null || !state.active || i == state.index) return;
    final previous = state.current;
    state = state.copyWith(index: i);
    final current = state.current;
    if (current == null) return;
    // "End of surah": pause where the next surah begins.
    if (state.sleepAtSurahEnd &&
        previous != null &&
        current.surah.number != _sleepSurah) {
      _sleepNow();
    }
  }

  /// Progress through the current track, 0..1.
  Stream<double> get trackProgress {
    final player = _player;
    if (player == null) return Stream.value(0);
    return player.positions.map((position) {
      final total = player.duration?.inMilliseconds ?? 0;
      return total <= 0
          ? 0
          : (position.inMilliseconds / total).clamp(0, 1).toDouble();
    });
  }

  /// Recites [verses] in order, per the user's recitation settings.
  Future<void> playVerses(List<(Surah, int)> verses) async {
    if (verses.isEmpty) return;
    _verses = List.unmodifiable(verses);
    await _load(_verses);
  }

  /// Recites [surah] from [fromAyah] to [toAyah] (its end by default).
  Future<void> playSurah(Surah surah, {int fromAyah = 1, int? toAyah}) =>
      playVerses([
        for (var a = fromAyah; a <= (toAyah ?? surah.ayahCount); a++)
          (surah, a),
      ]);

  /// Builds the queue for [verses] and starts it at its first track.
  Future<void> _load(List<(Surah, int)> verses, {int startIndex = 0}) async {
    final settings = ref.read(settingsControllerProvider);
    final store = ref.read(recitationAudioStoreProvider);
    final queue = buildRecitationQueue(
      verses,
      mode: settings.recitationMode,
      arabic: settings.reciter,
      urdu: settings.urduReciter,
      verseRepeat: state.verseRepeat,
    );
    _retryTimer?.cancel();
    _retriedIndex = null;
    state = state.copyWith(
      queue: queue,
      index: startIndex,
      buffering: true,
      playing: false,
      stalled: false,
    );
    final artwork = await ref
        .read(recitationArtworkProvider.future)
        .catchError((Object _) => null);
    if (!ref.mounted) return;
    final sources = [
      for (final (i, track) in queue.indexed)
        RecitationSource(
          uri: store.sourceFor(track),
          // Unique per position: the same file can recur (the basmalah).
          id: '$i:${track.reciter.id}/${track.fileName}',
          title: '${track.surah.nameSimple} ${track.verseKey}',
          artist: track.reciter.name,
          album: track.surah.nameSimple,
          artUri: artwork,
        ),
    ];
    await _start(sources, startIndex, settings.playbackSpeed);
  }

  Future<void> _start(
    List<RecitationSource> sources,
    int index,
    double speed,
  ) async {
    // Kept first, so a retry after a failed load reloads these sources.
    _lastSources = sources;
    try {
      // Set up at launch, in parallel; done long before a first Play.
      await ref.read(backgroundAudioReadyProvider);
      if (!ref.mounted) return;
      final player = _ensurePlayer();
      await player.load(sources, initialIndex: index);
      await player.setSpeed(speed);
      await player.setLoop(loop: state.loop);
      if (!ref.mounted) return;
      await player.play();
    } on RecitationLoadInterrupted {
      // A newer request replaced this one.
    } on Object {
      if (ref.mounted) _onFailure();
    }
  }

  /// A track failed: retry it once, then stall.
  void _onFailure() {
    final index = state.index;
    if (!state.active || index == null || state.stalled) return;
    if (_retriedIndex != index) {
      _retriedIndex = index;
      state = state.copyWith(buffering: true);
      _retryTimer?.cancel();
      _retryTimer = Timer(retryDelay, () {
        if (!state.active || state.index != index) return;
        unawaited(
          _start(
            _lastSources,
            index,
            ref.read(settingsControllerProvider).playbackSpeed,
          ),
        );
      });
      return;
    }
    state = state.copyWith(
      stalled: true,
      playing: false,
      buffering: false,
      failures: state.failures + 1,
    );
    unawaited(_player?.pause());
  }

  /// Tries the stalled track again.
  Future<void> retry() async {
    final index = state.index;
    if (!state.active || index == null) return;
    _retriedIndex = null;
    state = state.copyWith(stalled: false, buffering: true);
    await _start(
      _lastSources,
      index,
      ref.read(settingsControllerProvider).playbackSpeed,
    );
  }

  Future<void> togglePlay() async {
    final player = _player;
    if (player == null || !state.active) return;
    if (state.stalled) return retry();
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  /// Jumps to the next verse (past its repeats, basmalah and Urdu tracks).
  Future<void> nextVerse() async {
    final i = state.index;
    if (i == null) return;
    final key = state.queue[i].verseKey;
    final next = state.queue.indexWhere((t) => t.verseKey != key, i);
    if (next != -1) await _player?.seekToTrack(next);
  }

  /// Restarts the current verse, or goes to the previous one when already at
  /// the start of it.
  Future<void> previousVerse() async {
    final player = _player;
    final i = state.index;
    if (player == null || i == null) return;
    final queue = state.queue;
    var start = i;
    while (start > 0 && queue[start - 1].verseKey == queue[i].verseKey) {
      start--;
    }
    final atStart = i == start && player.position < const Duration(seconds: 2);
    if (atStart && start > 0) {
      var previous = start - 1;
      while (previous > 0 &&
          queue[previous - 1].verseKey == queue[start - 1].verseKey) {
        previous--;
      }
      start = previous;
    }
    await player.seekToTrack(start);
  }

  /// Recites each verse [times] in a row. While playing, the queue is rebuilt
  /// from the current verse.
  Future<void> setVerseRepeat(int times) async {
    if (times < 1 || times == state.verseRepeat) return;
    state = state.copyWith(verseRepeat: times);
    final current = state.current;
    if (current == null) return;
    final from = _verses.indexWhere(
      (v) => v.$1.number == current.surah.number && v.$2 == current.ayah,
    );
    if (from == -1) return;
    await _load(_verses.sublist(from));
  }

  /// Starts the whole selection again when it ends.
  Future<void> setLoop({required bool loop}) async {
    state = state.copyWith(loop: loop);
    await _player?.setLoop(loop: loop);
  }

  /// Pauses after [duration]; null turns the sleep timer off.
  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    _sleepSurah = null;
    if (duration == null) {
      state = state.copyWith(sleepAt: () => null, sleepAtSurahEnd: false);
      return;
    }
    state = state.copyWith(
      sleepAt: () => DateTime.now().add(duration),
      sleepAtSurahEnd: false,
    );
    _sleepTimer = Timer(duration, _sleepNow);
  }

  /// Pauses when the surah being recited ends.
  void sleepAtEndOfSurah() {
    _sleepTimer?.cancel();
    _sleepSurah = state.current?.surah.number;
    state = state.copyWith(sleepAt: () => null, sleepAtSurahEnd: true);
  }

  void _sleepNow() {
    _sleepTimer?.cancel();
    _sleepSurah = null;
    state = state.copyWith(sleepAt: () => null, sleepAtSurahEnd: false);
    unawaited(_player?.pause());
  }

  Future<void> stop() async {
    _retryTimer?.cancel();
    _sleepTimer?.cancel();
    _sleepSurah = null;
    state = state.cleared();
    await _player?.stop();
  }
}

final recitationControllerProvider =
    NotifierProvider<RecitationController, RecitationState>(
      RecitationController.new,
    );
