import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../data/hadith/hadith_bookmark_repository.dart';
import '../../data/hadith/hadith_catalog.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../providers.dart';

// --- What is installed ---------------------------------------------------------
//
// No provider here watches another that can change: the Hadith screens sit
// in a tab, and Riverpod (3.3) holds back a change between providers while
// the tab is hidden and delivers it mid-build when the tab shows again,
// which throws "setState() called during build". So the widgets watch
// [installedHadithProvider] / [lastHadithProvider] themselves and ask the
// store (which never changes) directly.

/// The collections on this device. Invalidated after a download or removal.
final installedHadithProvider = Provider<Set<HadithCollection>>(
  (ref) => ref.watch(hadithStoreProvider).installed,
);

/// A collection's books, rebuilt after a download or removal.
List<HadithBook> watchHadithBooks(WidgetRef ref, HadithCollection collection) {
  if (!ref.watch(installedHadithProvider).contains(collection)) return const [];
  return ref.read(hadithStoreProvider).books(collection);
}

/// One book: its chapters and its hadith, in order. Its screen is only
/// reachable while the collection is installed.
final hadithBookProvider = Provider.autoDispose
    .family<
      ({List<HadithChapter> chapters, List<HadithEntry> hadiths}),
      (HadithCollection, int)
    >((ref, key) {
      final store = ref.watch(hadithStoreProvider);
      return (
        chapters: store.chapters(key.$1, key.$2),
        hadiths: store.book(key.$1, key.$2),
      );
    });

// --- Downloads ----------------------------------------------------------------

/// Where a collection's download stands.
@immutable
sealed class HadithDownload {
  const HadithDownload();
}

final class HadithDownloading extends HadithDownload {
  const HadithDownloading(this.progress);

  /// 0..1.
  final double progress;
}

final class HadithInstalling extends HadithDownload {
  const HadithInstalling();
}

/// Why a download failed, so the reader is told what to do.
enum HadithDownloadProblem {
  /// No connection: connect and try again.
  offline,

  /// The server does not have the file (or answered with an error).
  unavailable,

  /// The file arrived damaged or incomplete, or could not be read.
  damaged,
}

final class HadithDownloadFailed extends HadithDownload {
  const HadithDownloadFailed(this.problem);

  final HadithDownloadProblem problem;
}

/// For the downloads. Overridden in tests.
final hadithHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Downloads and removes collections. The state holds the collections
/// being downloaded (or whose last download failed).
class HadithDownloads extends Notifier<Map<HadithCollection, HadithDownload>> {
  @override
  Map<HadithCollection, HadithDownload> build() => const {};

  void _set(HadithCollection collection, HadithDownload? download) {
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (key != collection) key: value,
      collection: ?download,
    };
  }

  /// Fetches [collection]'s pack, checks it, and installs it.
  Future<void> download(HadithCollection collection) async {
    if (state[collection] case HadithDownloading() || HadithInstalling()) {
      return;
    }
    final pack = HadithCatalog.packs[collection]!;
    final store = ref.read(hadithStoreProvider);
    store.directory.createSync(recursive: true);
    final temp = File(
      p.join(store.directory.path, '${collection.id}.download'),
    );
    _set(collection, const HadithDownloading(0));
    try {
      final response = await ref
          .read(hadithHttpClientProvider)
          .send(http.Request('GET', pack.url));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: pack.url);
      }
      final total = response.contentLength ?? pack.bytes;
      final sink = temp.openWrite();
      var received = 0;
      var shown = 0;
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          // A new state every whole percent, not every chunk.
          final percent = total > 0 ? received * 100 ~/ total : 0;
          if (percent != shown) {
            shown = percent;
            _set(collection, HadithDownloading((percent / 100).clamp(0, 1)));
          }
        }
      } finally {
        await sink.close();
      }
      final bytes = await temp.readAsBytes();
      if (sha256.convert(bytes).toString() != pack.sha256) {
        throw const FormatException('The download is damaged');
      }
      _set(collection, const HadithInstalling());
      await store.install(collection, temp);
      _set(collection, null);
      ref.invalidate(installedHadithProvider);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'hadith'),
      );
      _set(
        collection,
        HadithDownloadFailed(switch (error) {
          SocketException() ||
          http.ClientException() => HadithDownloadProblem.offline,
          HttpException() => HadithDownloadProblem.unavailable,
          _ => HadithDownloadProblem.damaged,
        }),
      );
    } finally {
      if (temp.existsSync()) temp.deleteSync();
    }
  }

  /// Deletes [collection] from the device.
  void remove(HadithCollection collection) {
    ref.read(hadithStoreProvider).remove(collection);
    _set(collection, null);
    ref.invalidate(installedHadithProvider);
  }
}

final hadithDownloadsProvider =
    NotifierProvider<HadithDownloads, Map<HadithCollection, HadithDownload>>(
      HadithDownloads.new,
    );

// --- Bookmarks and the place last read -----------------------------------------

final hadithBookmarkRepositoryProvider = Provider<HadithBookmarkRepository>(
  (ref) => HadithBookmarkRepository(ref.watch(userDatabaseProvider)),
);

/// "bukhari:1" for each bookmarked hadith, kept live.
final hadithBookmarkKeysProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(hadithBookmarkRepositoryProvider).watchKeys(),
);

/// Bookmarked hadith, newest first, kept live.
final hadithBookmarksProvider = StreamProvider<List<HadithBookmark>>(
  (ref) => ref.watch(hadithBookmarkRepositoryProvider).watchAll(),
);

/// The hadith last opened, for "Continue reading" in the Hadith tab.
class LastHadithController
    extends Notifier<({HadithCollection collection, String number})?> {
  static const _key = 'hadith.last';

  @override
  ({HadithCollection collection, String number})? build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    final [id, ...rest] = (saved ?? '').split(':');
    final collection = HadithCollection.byId(id);
    if (collection == null || rest.isEmpty) return null;
    return (collection: collection, number: rest.join(':'));
  }

  void save(HadithCollection collection, String number) {
    if (state?.collection == collection && state?.number == number) return;
    state = (collection: collection, number: number);
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, '${collection.id}:$number')
        .ignore();
  }
}

final lastHadithProvider =
    NotifierProvider<
      LastHadithController,
      ({HadithCollection collection, String number})?
    >(LastHadithController.new);

/// The last hadith read, if its collection is still on the device.
HadithEntry? watchLastHadith(WidgetRef ref) {
  final last = ref.watch(lastHadithProvider);
  if (last == null) return null;
  if (!ref.watch(installedHadithProvider).contains(last.collection)) {
    return null;
  }
  return ref.read(hadithStoreProvider).byNumber(last.collection, last.number);
}
