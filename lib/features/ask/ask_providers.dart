import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/download/verified_download.dart';
import '../../data/quran_repository.dart';
import '../../data/semantic/isolate_semantic_search.dart';
import '../../data/semantic/semantic_pack_store.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/hadith.dart';
import '../../domain/semantic/semantic_search.dart';
import '../../providers.dart';
import '../audio/network_status.dart';
import '../hadith/hadith_providers.dart';
import '../settings/settings_controller.dart';

// --- The pack ---------------------------------------------------------------

final semanticPackStoreProvider = Provider<SemanticPackStore>(
  (ref) => SemanticPackStore(ref.watch(semanticStoreDirectoryProvider)),
);

/// Whether the pack is on this device. Invalidated after a download or
/// removal.
final smartSearchInstalledProvider = Provider<bool>(
  (ref) => ref.watch(semanticPackStoreProvider).isInstalled,
);

/// The search itself, in a background isolate. Replaced (and the old model
/// freed) when the pack is installed or removed.
final semanticSearchProvider = Provider<SemanticSearch>((ref) {
  ref.watch(smartSearchInstalledProvider);
  final search = IsolateSemanticSearch(
    ref.watch(semanticPackStoreProvider).file,
  );
  ref.onDispose(search.close);
  return search;
});

// --- Downloading it -----------------------------------------------------------

/// Where the pack's download stands; null when none is under way.
@immutable
sealed class SmartSearchDownload {
  const SmartSearchDownload();
}

final class SmartSearchDownloading extends SmartSearchDownload {
  const SmartSearchDownloading(this.progress);

  /// 0..1.
  final double progress;
}

final class SmartSearchInstalling extends SmartSearchDownload {
  const SmartSearchInstalling();
}

final class SmartSearchDownloadFailed extends SmartSearchDownload {
  const SmartSearchDownloadFailed(this.problem);

  final DownloadProblem problem;
}

/// For the download. Overridden in tests.
final smartSearchHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

class SmartSearchDownloads extends Notifier<SmartSearchDownload?> {
  @override
  SmartSearchDownload? build() => null;

  /// Fetches the pack, checks it, and installs it.
  Future<void> download() async {
    if (state case SmartSearchDownloading() || SmartSearchInstalling()) return;
    final store = ref.read(semanticPackStoreProvider);
    store.directory.createSync(recursive: true);
    final temp = store.downloadFile;
    state = const SmartSearchDownloading(0);
    try {
      await downloadVerified(
        client: ref.read(smartSearchHttpClientProvider),
        url: store.pack.url,
        target: temp,
        sha256Hex: store.pack.sha256,
        expectedBytes: store.pack.bytes,
        onProgress: (progress) => state = SmartSearchDownloading(progress),
      );
      state = const SmartSearchInstalling();
      await store.install(temp);
      state = null;
      ref.invalidate(smartSearchInstalledProvider);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'smart search',
        ),
      );
      state = SmartSearchDownloadFailed(DownloadProblem.of(error));
    } finally {
      if (temp.existsSync()) temp.deleteSync();
    }
  }

  /// Deletes the pack from the device. It is not fetched again by itself:
  /// removing it says the reader does not want it.
  Future<void> remove() async {
    await ref
        .read(settingsControllerProvider.notifier)
        .setAutoDownloadSmartSearch(on: false);
    await ref.read(semanticSearchProvider).close();
    ref.read(semanticPackStoreProvider).remove();
    state = null;
    ref.invalidate(smartSearchInstalledProvider);
  }
}

final smartSearchDownloadsProvider =
    NotifierProvider<SmartSearchDownloads, SmartSearchDownload?>(
      SmartSearchDownloads.new,
    );

/// Fetches the pack in the background, so smart search is simply there
/// when first used: only while the setting allows it, and only on Wi-Fi
/// (never at the reader's mobile-data cost). Waits for Wi-Fi if it is not
/// on now. Listened to a little after launch.
final smartSearchAutoDownloadProvider = Provider<void>((ref) {
  final allowed = ref.watch(
    settingsControllerProvider.select((s) => s.autoDownloadSmartSearch),
  );
  if (!allowed || ref.watch(smartSearchInstalledProvider)) return;
  final network = ref.watch(networkStatusProvider);

  Future<void> tryNow() async {
    if (ref.read(smartSearchInstalledProvider)) return;
    if (ref.read(smartSearchDownloadsProvider)
        case SmartSearchDownloading() || SmartSearchInstalling()) {
      return;
    }
    if (!await network.isUnmetered()) return;
    await ref.read(smartSearchDownloadsProvider.notifier).download();
  }

  tryNow().ignore();
  final changes = network.changes.listen((_) => tryNow().ignore());
  ref.onDispose(changes.cancel);
});

// --- Asking -------------------------------------------------------------------

/// One answer to a question: a verse or a hadith.
@immutable
sealed class AskAnswer {
  const AskAnswer();
}

final class VerseAnswer extends AskAnswer {
  const VerseAnswer(this.ayah);

  final Ayah ayah;
}

final class HadithAnswer extends AskAnswer {
  const HadithAnswer(this.entry);

  final HadithEntry entry;
}

/// The answers to one question, best first, verses and hadith together.
@immutable
class AskResults {
  const AskResults({
    required this.answers,
    required this.missingCollections,
    this.correctedQuery,
  });

  final List<AskAnswer> answers;

  /// Hadith collections not downloaded, so not searched.
  final List<HadithCollection> missingCollections;

  /// The question with its typos fixed, when it had any.
  final String? correctedQuery;
}

/// How many answers to show.
const _limit = 20;

/// The answers to [query], from the Quran and the hadith collections on this
/// device. Only built while the pack is installed.
final askResultsProvider = FutureProvider.autoDispose
    .family<AskResults, String>((ref, query) async {
      final installed = ref.watch(installedHadithProvider);
      final found = await ref
          .watch(semanticSearchProvider)
          .search(
            query,
            sources: {SemanticSources.quran, for (final c in installed) c.id},
            limit: _limit,
          );

      final ayahs = await ref.read(quranRepositoryProvider).ayahsByIds(
        [
          for (final hit in found.hits)
            if (hit.source == SemanticSources.quran)
              ?QuranRepository.ayahIdFor(hit.key),
        ],
        translationIds: ref
            .read(settingsControllerProvider)
            .visibleTranslationIds,
      );
      final ayahByKey = {for (final ayah in ayahs) ayah.verseKey: ayah};
      final store = ref.read(hadithStoreProvider);

      AskAnswer? answerFor(SemanticHit hit) {
        if (HadithCollection.byId(hit.source) case final collection?) {
          final entry = store.byNumber(collection, hit.key);
          return entry == null ? null : HadithAnswer(entry);
        }
        final ayah = ayahByKey[hit.key];
        return ayah == null ? null : VerseAnswer(ayah);
      }

      // "bukhari 5920" names its hadith: that one comes first.
      final named = switch (parseHadithReference(query)) {
        (collection: final collection?, :final number)
            when installed.contains(collection) =>
          store.find(collection, number),
        _ => null,
      };

      return AskResults(
        answers: [
          if (named != null) HadithAnswer(named),
          for (final hit in found.hits)
            if (hit.source != named?.collection.id || hit.key != named?.number)
              ?answerFor(hit),
        ],
        missingCollections: [
          for (final c in HadithCollection.values)
            if (!installed.contains(c)) c,
        ],
        correctedQuery: found.corrected,
      );
    });
