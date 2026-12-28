// App-wide dependency providers.
//
// The databases and SharedPreferences are opened once during bootstrap (see
// features/bootstrap/app_bootstrap.dart) and injected with
// `overrideWithValue`, so every repository below is synchronous to obtain and
// trivially replaceable in tests.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/db/content_db.dart';
import 'core/db/user_db.dart';
import 'core/quran/references.dart';
import 'core/quran/surah_other_names.dart';
import 'data/bookmark_repository.dart';
import 'data/daily_content_repository.dart';
import 'data/divine_names_repository.dart';
import 'data/duas_repository.dart';
import 'data/hadith/hadith_store.dart';
import 'data/quran_repository.dart';
import 'data/reading_position_repository.dart';
import 'data/recitation_audio_store.dart';
import 'data/settings_repository.dart';
import 'data/translation_download_service.dart';
import 'data/word_meanings_repository.dart';
import 'domain/models/juz.dart';
import 'domain/models/surah.dart';
import 'domain/models/translation_edition.dart';

/// Overridden in `main` once preferences are loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// The Quran content database. Overridden after bootstrap.
final contentDatabaseProvider = Provider<ContentDatabase>(
  (ref) => throw UnimplementedError('contentDatabaseProvider not overridden'),
);

/// The user's bookmarks and reading positions. Overridden after bootstrap.
final userDatabaseProvider = Provider<UserDatabase>(
  (ref) => throw UnimplementedError('userDatabaseProvider not overridden'),
);

/// The current time. Overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Opens a web page or mail link outside the app. Overridden in tests.
final externalLinkLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

// --- Repositories -------------------------------------------------------------

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => QuranRepository(ref.watch(contentDatabaseProvider)),
);

/// The bundled Urdu word-by-word meanings.
final wordMeaningsRepositoryProvider = Provider<WordMeaningsRepository>(
  (ref) => WordMeaningsRepository(rootBundle),
);

/// The bundled 99 Names of Allah.
final divineNamesRepositoryProvider = Provider<DivineNamesRepository>(
  (ref) => DivineNamesRepository(rootBundle),
);

/// The bundled duas.
final duasRepositoryProvider = Provider<DuasRepository>(
  (ref) => DuasRepository(rootBundle),
);

/// The bundled Ayah / Hadith of the Day catalogue.
final dailyContentRepositoryProvider = Provider<DailyContentRepository>(
  (ref) => DailyContentRepository(rootBundle),
);

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(ref.watch(userDatabaseProvider)),
);

final readingPositionRepositoryProvider = Provider<ReadingPositionRepository>(
  (ref) => ReadingPositionRepository(ref.watch(userDatabaseProvider)),
);

// --- Shared read models -------------------------------------------------------

/// All 114 surahs, in mushaf order.
final surahsProvider = FutureProvider<List<Surah>>(
  (ref) => ref.watch(quranRepositoryProvider).surahs(),
);

/// All 30 juz.
final juzsProvider = FutureProvider<List<Juz>>(
  (ref) => ref.watch(quranRepositoryProvider).juzs(),
);

/// Installed translations. Invalidate after a download or deletion.
final editionsProvider = FutureProvider<List<TranslationEdition>>(
  (ref) => ref.watch(quranRepositoryProvider).editions(),
);

/// Loose surah-name matching built from the database's own names.
final surahNameIndexProvider = FutureProvider<SurahNameIndex>((ref) async {
  final surahs = await ref.watch(surahsProvider.future);
  return SurahNameIndex({
    for (final s in surahs)
      s.number: [s.nameSimple, s.nameArabic, ...?otherSurahNames[s.number]],
  });
});

/// Verse keys the reader has bookmarked, kept live.
final bookmarkedKeysProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchKeys(),
);

// --- Translation downloads ----------------------------------------------------

/// Where validated downloaded translations are kept (outside the content
/// database, so they survive content upgrades). Overridden after bootstrap.
final translationStoreDirectoryProvider = Provider<Directory>(
  (ref) => throw UnimplementedError(
    'translationStoreDirectoryProvider not overridden',
  ),
);

final translationDownloadServiceProvider = Provider<TranslationDownloadService>(
  (ref) {
    final service = TranslationDownloadService(
      ref.watch(contentDatabaseProvider),
      storeDirectory: ref.watch(translationStoreDirectoryProvider),
    );
    ref.onDispose(service.close);
    return service;
  },
);

// --- Recitation audio ---------------------------------------------------------

/// Where downloaded recitations are kept. Overridden after bootstrap.
final audioStoreDirectoryProvider = Provider<Directory>(
  (ref) =>
      throw UnimplementedError('audioStoreDirectoryProvider not overridden'),
);

final recitationAudioStoreProvider = Provider<RecitationAudioStore>((ref) {
  final store = RecitationAudioStore(
    directory: ref.watch(audioStoreDirectoryProvider),
  );
  ref.onDispose(store.close);
  return store;
});

// --- Hadith collections -------------------------------------------------------

/// Where downloaded hadith collections are kept. Overridden after bootstrap.
final hadithStoreDirectoryProvider = Provider<Directory>(
  (ref) =>
      throw UnimplementedError('hadithStoreDirectoryProvider not overridden'),
);

/// Where the smart search pack is kept. Overridden after bootstrap.
final semanticStoreDirectoryProvider = Provider<Directory>(
  (ref) =>
      throw UnimplementedError('semanticStoreDirectoryProvider not overridden'),
);

final hadithStoreProvider = Provider<HadithStore>((ref) {
  final store = HadithStore(ref.watch(hadithStoreDirectoryProvider));
  ref.onDispose(store.close);
  return store;
});
