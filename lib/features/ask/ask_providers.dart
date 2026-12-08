import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/semantic/query_expansion.dart';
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
import '../search/search_controller.dart';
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

/// The answers to one question: verses and hadith, closest first.
@immutable
class AskResults {
  const AskResults({
    required this.verses,
    required this.hadith,
    required this.missingCollections,
  });

  final List<Ayah> verses;
  final List<HadithEntry> hadith;

  /// Hadith collections not downloaded, so not searched.
  final List<HadithCollection> missingCollections;

  bool get isEmpty => verses.isEmpty && hadith.isEmpty;
}

/// How many of each kind to show.
const _limit = 10;

/// Meaning matches considered per source before fusion.
const _semanticDepth = 20;

/// Matches this far below the best are left out: past it, results drift
/// from the question. (Cosine; the model's scores sit close together.)
const _relevanceWindow = 0.05;

/// Word matches considered per kind before fusion.
const _lexicalDepth = 20;

/// Reciprocal rank fusion's damping: the usual 60.
const _fusionK = 60;

/// The answers to [query]: verses and hadith found by meaning (the smart
/// search model) and by words (the app's search, and the names the question
/// mentions), merged by reciprocal rank fusion, so a passage both find comes
/// first. Only built while the pack is installed.
final askResultsProvider = FutureProvider.autoDispose
    .family<AskResults, String>((ref, query) async {
      final installed = ref.watch(installedHadithProvider);
      final missing = [
        for (final c in HadithCollection.values)
          if (!installed.contains(c)) c,
      ];
      final hits = await ref
          .watch(semanticSearchProvider)
          .search(
            query,
            sources: {SemanticSources.quran, for (final c in installed) c.id},
            limit: _semanticDepth,
          );
      final best = hits.isEmpty
          ? 0.0
          : hits.map((h) => h.score).reduce((a, b) => a > b ? a : b);
      final byMeaning = [
        for (final hit in hits)
          if (hit.score >= best - _relevanceWindow) hit,
      ]..sort((a, b) => b.score.compareTo(a.score));

      // The same question as words: itself, its content words, then the
      // names it mentions (all together, then each), as the reader's own
      // search finds them.
      final names = namesIn(query);
      final content = contentWords(query);
      final wordQueries = {
        query,
        if (content.isNotEmpty) content,
        if (names.length > 1) names.join(' '),
        ...names,
      }.toList();

      // A question that names someone is best answered where they are
      // named: then word matches win ties.
      List<List<T>> ordered<T>(List<T> meaning, List<T> words) =>
          names.isEmpty ? [meaning, words] : [words, meaning];

      final verseIds = _fuse(
        ordered([
          for (final hit in byMeaning)
            if (hit.source == SemanticSources.quran)
              ?QuranRepository.ayahIdFor(hit.key),
        ], await _verseMatches(ref, wordQueries)),
      ).take(_limit).toList();

      final store = ref.read(hadithStoreProvider);
      String hadithKey(HadithEntry e) => '${e.collection.id}:${e.number}';
      final hadithById = <String, HadithEntry>{};
      final hadithByMeaning = <String>[];
      for (final hit in byMeaning) {
        final collection = HadithCollection.byId(hit.source);
        if (collection == null) continue;
        if (store.byNumber(collection, hit.key) case final entry?) {
          hadithById[hadithKey(entry)] = entry;
          hadithByMeaning.add(hadithKey(entry));
        }
      }
      final hadithByWords = <String>[];
      for (final q in wordQueries) {
        for (final entry in await store.search(
          q,
          collections: installed,
          limit: _lexicalDepth,
        )) {
          hadithById[hadithKey(entry)] = entry;
          hadithByWords.add(hadithKey(entry));
        }
        if (hadithByWords.length >= _lexicalDepth) break;
      }

      return AskResults(
        verses: await ref
            .read(quranRepositoryProvider)
            .ayahsByIds(
              verseIds,
              translationIds: ref
                  .read(settingsControllerProvider)
                  .visibleTranslationIds,
            ),
        hadith: [
          for (final key in _fuse(
            ordered(
              hadithByMeaning,
              hadithByWords.take(_lexicalDepth).toList(),
            ),
          ).take(_limit))
            hadithById[key]!,
        ],
        missingCollections: missing,
      );
    });

/// Verses the app's word search finds for [queries], in order, at most
/// [_lexicalDepth].
Future<List<int>> _verseMatches(Ref ref, List<String> queries) async {
  final repository = ref.read(searchRepositoryProvider);
  final translations = [
    for (final e in await ref.read(editionsProvider.future)) e.id,
  ];
  final found = <int>{};
  for (final q in queries) {
    final results = await repository.search(q, translationIds: translations);
    found.addAll(results.rankedAyahIds.take(_lexicalDepth));
    if (found.length >= _lexicalDepth) break;
  }
  return found.take(_lexicalDepth).toList();
}

/// Reciprocal rank fusion: each list adds 1 / (k + rank) to an item's
/// score. Best first; ties keep the first list's order.
List<T> _fuse<T>(List<List<T>> rankings) {
  final scores = <T, double>{};
  for (final ranking in rankings) {
    for (var rank = 0; rank < ranking.length; rank++) {
      scores.update(
        ranking[rank],
        (s) => s + 1 / (_fusionK + rank),
        ifAbsent: () => 1 / (_fusionK + rank),
      );
    }
  }
  // Map keys keep insertion order: the index breaks ties.
  final order = [for (final (i, item) in scores.keys.indexed) (i, item)]
    ..sort((a, b) {
      final byScore = scores[b.$2]!.compareTo(scores[a.$2]!);
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
  return [for (final (_, item) in order) item];
}
