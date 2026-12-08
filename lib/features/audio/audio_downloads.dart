import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/download_queue_store.dart';
import '../../domain/audio_download_target.dart';
import '../../domain/audio_size_estimate.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/reciter.dart';
import '../../domain/models/surah.dart';
import '../../domain/recitation_queue.dart';
import '../../providers.dart';
import '../settings/settings_controller.dart';
import 'network_status.dart';

/// Names of the files downloaded for a reciter (by id). Invalidated by
/// [AudioDownloadsController] after every change.
final downloadedAudioProvider = FutureProvider.family<Set<String>, String>((
  ref,
  reciterId,
) {
  final reciter = [
    ...Reciters.arabic,
    ...Reciters.urdu,
  ].firstWhere((r) => r.id == reciterId);
  return ref.watch(recitationAudioStoreProvider).downloadedFiles(reciter);
});

/// Space used by all downloaded recitations, in bytes.
final audioBytesUsedProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(recitationAudioStoreProvider).bytesUsed(),
);

/// Every verse's text length, for download size estimates.
final verseLengthsProvider = FutureProvider<VerseLengths>(
  (ref) async =>
      VerseLengths(await ref.watch(quranRepositoryProvider).verseTextLengths()),
);

/// The files [target] needs (with any reciter).
final downloadFilesProvider =
    FutureProvider.family<List<String>, DownloadTarget>((ref, target) async {
      final surahs = await ref.watch(surahsProvider.future);
      return switch (target) {
        SurahDownload(:final surah) => surahFileNames(surahs[surah - 1]),
        JuzDownload(:final juz) => juzFileNames(
          (await ref.watch(juzsProvider.future))[juz - 1],
          surahs,
        ),
      };
    });

/// The recordings the current mode plays. Compared by value (the reciters
/// are constants), so other settings changing does not recompute downloads.
final _activeRecitersSelector = settingsControllerProvider.select(
  (s) => (
    arabic: s.recitationMode.includesArabic ? s.reciter : null,
    urdu: s.recitationMode.includesUrdu ? s.urduReciter : null,
  ),
);

/// The downloaded files of every recording the current mode plays, or null
/// while any is still loading.
final _activeDownloadedProvider = Provider<Map<String, Set<String>>?>((ref) {
  final (:arabic, :urdu) = ref.watch(_activeRecitersSelector);
  final reciters = [?arabic, ?urdu];
  final files = {
    for (final r in reciters)
      r.id: ref.watch(downloadedAudioProvider(r.id)).value,
  };
  if (files.values.any((f) => f == null)) return null;
  return files.map((id, f) => MapEntry(id, f!));
});

bool _complete(Map<String, Set<String>> have, List<String> names) =>
    have.values.every((files) => names.every(files.contains));

/// Surah numbers whose audio is fully downloaded for every recording the
/// current recitation mode plays.
final downloadedSurahsProvider = Provider<Set<int>>((ref) {
  final have = ref.watch(_activeDownloadedProvider);
  final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
  if (have == null) return const {};
  return {
    for (final surah in surahs)
      if (_complete(have, surahFileNames(surah))) surah.number,
  };
});

/// Juz numbers whose audio is fully downloaded, as for surahs.
final downloadedJuzProvider = Provider<Set<int>>((ref) {
  final have = ref.watch(_activeDownloadedProvider);
  final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
  final juzs = ref.watch(juzsProvider).value ?? const <Juz>[];
  if (have == null || surahs.isEmpty) return const {};
  return {
    for (final juz in juzs)
      if (_complete(have, juzFileNames(juz, surahs))) juz.number,
  };
});

/// About how many bytes downloading [target] would add, for the recordings
/// the current mode plays (files already saved are not counted).
final downloadEstimateProvider = FutureProvider.family<int, DownloadTarget>((
  ref,
  target,
) async {
  final (:arabic, :urdu) = ref.watch(_activeRecitersSelector);
  final reciters = [?arabic, ?urdu];
  final lengths = await ref.watch(verseLengthsProvider.future);
  final names = await ref.watch(downloadFilesProvider(target).future);
  final have = {
    for (final r in reciters)
      r.id: await ref.watch(downloadedAudioProvider(r.id).future),
  };
  return estimateDownloadBytes(
    fileNames: names,
    reciters: reciters,
    lengths: lengths,
    have: have,
  );
});

/// About how many bytes the whole Quran would add.
final downloadAllEstimateProvider = FutureProvider<int>((ref) async {
  var total = 0;
  for (var surah = 1; surah <= 114; surah++) {
    total += await ref.watch(
      downloadEstimateProvider(SurahDownload(surah)).future,
    );
  }
  return total;
});

/// The download queue: one target at a time, in order.
@immutable
class AudioDownloadsState {
  const AudioDownloadsState({
    this.active,
    this.progress = 0,
    this.queued = const [],
    this.waitingForWifi = false,
    this.failed = false,
  });

  /// Downloading now.
  final DownloadTarget? active;

  /// [active]'s progress, 0..1.
  final double progress;

  /// Waiting their turn, in order.
  final List<DownloadTarget> queued;

  /// Paused until the device is on Wi-Fi ("Wi-Fi only" is on).
  final bool waitingForWifi;

  /// Paused after a failed download (usually no connection); the target
  /// stays first in the queue for a retry.
  final bool failed;

  /// Everything not yet finished, the active one first.
  List<DownloadTarget> get pending => [?active, ...queued];

  bool get isIdle => pending.isEmpty;

  /// Progress of [target] (0 while queued), or null when not pending.
  double? progressOf(DownloadTarget target) => target == active
      ? progress
      : queued.contains(target)
      ? 0
      : null;

  AudioDownloadsState copyWith({
    DownloadTarget? Function()? active,
    double? progress,
    List<DownloadTarget>? queued,
    bool? waitingForWifi,
    bool? failed,
  }) => AudioDownloadsState(
    active: active != null ? active() : this.active,
    progress: progress ?? this.progress,
    queued: queued ?? this.queued,
    waitingForWifi: waitingForWifi ?? this.waitingForWifi,
    failed: failed ?? this.failed,
  );
}

/// Downloads surahs and juz for offline listening, one at a time.
///
/// The queue is persisted, so downloads interrupted by closing the app resume
/// on the next launch ([resumePending]); files already saved are skipped, so
/// a resumed download continues where it stopped. With "Wi-Fi only" on, the
/// queue waits for Wi-Fi. A failed download pauses the queue until [retry].
class AudioDownloadsController extends Notifier<AudioDownloadsState> {
  bool _running = false;
  bool _cancelActive = false;
  StreamSubscription<void>? _networkChanges;

  @override
  AudioDownloadsState build() {
    ref
      ..onDispose(() => _networkChanges?.cancel())
      // "Wi-Fi only" turned off: a waiting queue can go on.
      ..listen(settingsControllerProvider.select((s) => s.downloadOnWifiOnly), (
        _,
        _,
      ) {
        if (state.waitingForWifi) unawaited(_pump());
      });
    return const AudioDownloadsState();
  }

  DownloadQueueStore get _store =>
      DownloadQueueStore(ref.read(sharedPreferencesProvider));

  Future<void> _persist() async {
    if (ref.mounted) await _store.save(state.pending);
  }

  /// Re-queues downloads an earlier session left unfinished.
  Future<void> resumePending() async {
    final pending = _store.load();
    if (pending.isNotEmpty) await enqueue(pending);
  }

  /// Adds [targets] to the end of the queue (skipping any already pending)
  /// and starts downloading.
  Future<void> enqueue(Iterable<DownloadTarget> targets) async {
    final pending = state.pending.toSet();
    final added = [
      for (final t in targets)
        if (pending.add(t)) t,
    ];
    if (added.isEmpty && !state.failed) return;
    state = state.copyWith(queued: [...state.queued, ...added], failed: false);
    await _persist();
    unawaited(_pump());
  }

  /// Shorthand for one surah.
  Future<void> download(DownloadTarget target) => enqueue([target]);

  /// Tries again after a failure.
  Future<void> retry() async {
    state = state.copyWith(failed: false);
    unawaited(_pump());
  }

  /// Stops [target]: the active download stops after the files in flight;
  /// a queued one is removed.
  Future<void> cancel(DownloadTarget target) async {
    if (target == state.active) {
      _cancelActive = true;
    } else {
      state = state.copyWith(
        queued: state.queued.where((t) => t != target).toList(),
      );
    }
    await _persist();
  }

  /// Stops everything pending.
  Future<void> cancelAll() async {
    if (state.active != null) _cancelActive = true;
    state = state.copyWith(queued: const [], failed: false);
    await _persist();
  }

  Future<void> _pump() async {
    if (_running) return;
    _running = true;
    try {
      while (ref.mounted && state.queued.isNotEmpty && !state.failed) {
        if (!await _networkAllowed()) return;
        if (!ref.mounted) return;
        final target = state.queued.first;
        _cancelActive = false;
        state = state.copyWith(
          active: () => target,
          progress: 0,
          queued: state.queued.skip(1).toList(),
        );
        final ok = await _run(target);
        // Disposed mid-download (the app is closing): the queue is already
        // persisted and resumes next launch.
        if (!ref.mounted) return;
        if (!ok && !_cancelActive) {
          // Keep it first in line for a retry.
          state = state.copyWith(
            active: () => null,
            queued: [target, ...state.queued],
            failed: true,
          );
        } else {
          state = state.copyWith(active: () => null, progress: 0);
        }
        await _persist();
      }
    } finally {
      _running = false;
    }
  }

  /// With "Wi-Fi only" on and no Wi-Fi, waits for a connection change.
  Future<bool> _networkAllowed() async {
    final wifiOnly = ref.read(settingsControllerProvider).downloadOnWifiOnly;
    final network = ref.read(networkStatusProvider);
    if (!wifiOnly || await network.isUnmetered()) {
      if (state.waitingForWifi) state = state.copyWith(waitingForWifi: false);
      return true;
    }
    state = state.copyWith(waitingForWifi: true);
    _networkChanges ??= network.changes.listen((_) {
      if (state.waitingForWifi) unawaited(_pump());
    });
    return false;
  }

  /// Downloads [target] for every recording the current mode plays.
  Future<bool> _run(DownloadTarget target) async {
    final reciters = ref.read(settingsControllerProvider).activeReciters;
    final store = ref.read(recitationAudioStoreProvider);
    try {
      final names = await ref.read(downloadFilesProvider(target).future);
      for (final (i, reciter) in reciters.indexed) {
        await store.downloadFiles(
          reciter,
          names,
          isCancelled: () => _cancelActive || !ref.mounted,
          onProgress: (done, total) {
            if (!ref.mounted) return;
            state = state.copyWith(
              progress: (i + done / total) / reciters.length,
            );
          },
        );
        if (_cancelActive || !ref.mounted) break;
      }
      return true;
    } on Object {
      return false;
    } finally {
      if (ref.mounted) _refresh(reciters);
    }
  }

  /// Removes [target]'s audio for the recordings the current mode plays.
  Future<void> delete(DownloadTarget target) async {
    final reciters = ref.read(settingsControllerProvider).activeReciters;
    final store = ref.read(recitationAudioStoreProvider);
    final names = await ref.read(downloadFilesProvider(target).future);
    for (final reciter in reciters) {
      await store.deleteFiles(reciter, names);
    }
    _refresh(reciters);
  }

  Future<void> deleteAll() async {
    await cancelAll();
    await ref.read(recitationAudioStoreProvider).deleteAll();
    _refresh([...Reciters.arabic, ...Reciters.urdu]);
  }

  void _refresh(List<Reciter> reciters) {
    for (final r in reciters) {
      ref.invalidate(downloadedAudioProvider(r.id));
    }
    ref.invalidate(audioBytesUsedProvider);
  }
}

final audioDownloadsProvider =
    NotifierProvider<AudioDownloadsController, AudioDownloadsState>(
      AudioDownloadsController.new,
    );
