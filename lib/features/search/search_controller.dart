import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/text/spelling.dart';
import '../../data/search_repository.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/hadith.dart';
import '../../providers.dart';
import '../settings/settings_controller.dart';

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(
    ref.watch(contentDatabaseProvider),
    ref.watch(quranRepositoryProvider),
  ),
);

/// Which results the search screen lists.
enum SearchKind { all, quran, hadith }

/// A hadith reference in the query ("bukhari 2559"): the collection it
/// names, whether that is downloaded, and the hadith found (833 finds 833a
/// and 833b).
typedef HadithReferenceMatch = ({
  HadithCollection collection,
  bool installed,
  List<HadithEntry> found,
});

/// The search screen's state: the query, its filters, and loaded results.
class SearchState {
  const SearchState({
    this.query = '',
    this.filters = const SearchFilters(),
    this.results = const AsyncData(SearchResults.empty),
    this.verses = const [],
    this.loadingMore = false,
    this.hadithReference,
    this.hadith = const [],
    this.hadithShown = hadithPage,
    this.correctedQuery,
    this.kind = SearchKind.all,
  });

  /// Hadith listed at first, and added by each "Show more".
  static const hadithPage = 20;

  final String query;
  final SearchFilters filters;
  final AsyncValue<SearchResults> results;

  /// Verse results loaded so far (a page at a time).
  final List<Ayah> verses;
  final bool loadingMore;

  final HadithReferenceMatch? hadithReference;

  /// Hadith whose words match, best first (those the reference found left
  /// out).
  final List<HadithEntry> hadith;

  /// How many of [hadith] are listed.
  final int hadithShown;

  /// When the query as typed found nothing, the corrected query whose
  /// results are shown instead ("pateince" → "patience").
  final String? correctedQuery;

  final SearchKind kind;

  bool get hasMore =>
      verses.length < (results.value?.rankedAyahIds.length ?? 0);

  /// Hadith found, by reference or by words.
  int get hadithCount => (hadithReference?.found.length ?? 0) + hadith.length;

  SearchState copyWith({
    String? query,
    SearchFilters? filters,
    AsyncValue<SearchResults>? results,
    List<Ayah>? verses,
    bool? loadingMore,
    HadithReferenceMatch? Function()? hadithReference,
    List<HadithEntry>? hadith,
    int? hadithShown,
    String? Function()? correctedQuery,
    SearchKind? kind,
  }) => SearchState(
    query: query ?? this.query,
    filters: filters ?? this.filters,
    results: results ?? this.results,
    verses: verses ?? this.verses,
    loadingMore: loadingMore ?? this.loadingMore,
    hadithReference: hadithReference != null
        ? hadithReference()
        : this.hadithReference,
    hadith: hadith ?? this.hadith,
    hadithShown: hadithShown ?? this.hadithShown,
    correctedQuery: correctedQuery != null
        ? correctedQuery()
        : this.correctedQuery,
    kind: kind ?? this.kind,
  );
}

class QuranSearchController extends Notifier<SearchState> {
  /// Bumped per search, so a slow earlier search never overwrites a newer one.
  int _generation = 0;

  @override
  SearchState build() => const SearchState();

  /// Every installed translation is searched, not only the ones shown, so an
  /// English word finds verses while the reader shows Urdu (and vice versa).
  Future<List<String>> _searchedTranslations() async => [
    for (final e in await ref.read(editionsProvider.future)) e.id,
  ];

  List<String> get _shownTranslations =>
      ref.read(settingsControllerProvider).visibleTranslationIds;

  Future<void> search(String query) async {
    final generation = ++_generation;
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        query: '',
        results: const AsyncData(SearchResults.empty),
        verses: const [],
        hadithReference: () => null,
        hadith: const [],
        correctedQuery: () => null,
      );
      return;
    }

    state = state.copyWith(query: trimmed, results: const AsyncLoading());
    try {
      final repo = ref.read(searchRepositoryProvider);
      final translations = await _searchedTranslations();
      final names = await ref.read(surahNameIndexProvider.future);
      Future<SearchResults> quran(String q) => repo.search(
        q,
        filters: state.filters,
        translationIds: translations,
        names: names,
      );

      var results = await quran(trimmed);
      final reference = _hadithReference(trimmed);
      var hadith = reference == null
          ? await _hadithByWords(trimmed)
          : const <HadithEntry>[];
      String? corrected;
      // Nothing at all: perhaps a typo. Search again with it fixed.
      if (results.isEmpty && hadith.isEmpty && reference == null) {
        final fixed = await _correct(trimmed, translations);
        if (fixed != null) {
          final retry = await quran(fixed);
          final retryHadith = await _hadithByWords(fixed);
          if (!retry.isEmpty || retryHadith.isNotEmpty) {
            (results, hadith, corrected) = (retry, retryHadith, fixed);
          }
        }
      }
      final reached = reference?.found ?? const <HadithEntry>[];
      final firstPage = await repo.page(
        results,
        0,
        translationIds: _shownTranslations,
      );
      if (generation != _generation) return;
      state = state.copyWith(
        results: AsyncData(results),
        verses: firstPage,
        hadithReference: () => reference,
        hadith: [
          for (final entry in hadith)
            if (!reached.any(
              (r) =>
                  r.collection == entry.collection && r.number == entry.number,
            ))
              entry,
        ],
        hadithShown: SearchState.hadithPage,
        correctedQuery: () => corrected,
        kind: SearchKind.all,
      );
    } on Object catch (error, stack) {
      if (generation != _generation) return;
      state = state.copyWith(results: AsyncError(error, stack));
    }
  }

  /// "bukhari 2559", "muslim 833": the hadith a query names, if it names a
  /// collection (a bare number stays a Quran search).
  HadithReferenceMatch? _hadithReference(String query) {
    final reference = parseHadithReference(query);
    final collection = reference?.collection;
    if (reference == null || collection == null) return null;
    final store = ref.read(hadithStoreProvider);
    final installed = store.isInstalled(collection);
    return (
      collection: collection,
      installed: installed,
      found: installed ? store.findAll(collection, reference.number) : const [],
    );
  }

  /// Downloaded hadith whose words match [query], best first. Not while the
  /// search is narrowed to a surah or juz, which only verses have.
  Future<List<HadithEntry>> _hadithByWords(String query) async {
    if (state.filters.surah != null || state.filters.juz != null) {
      return const [];
    }
    final store = ref.read(hadithStoreProvider);
    return store.search(query, collections: store.installed);
  }

  /// Corrects typos with the words of the searched texts. Rebuilt when the
  /// translations or the downloaded collections change.
  Future<SpellingCorrector> _corrector(List<String> translations) async {
    final store = ref.read(hadithStoreProvider);
    final installed = store.installed;
    final key =
        '${([...translations]..sort()).join(',')}|'
        '${[for (final c in installed) c.id].join(',')}';
    if (_correctorKey != key) {
      _correctorKey = key;
      _spelling = () async {
        final quran = await ref
            .read(searchRepositoryProvider)
            .vocabulary(translations);
        final hadith = await store.vocabulary(installed);
        return SpellingCorrector({
          ...hadith,
          for (final MapEntry(:key, :value) in quran.entries)
            key: value + (hadith[key] ?? 0),
        });
      }();
    }
    return _spelling!;
  }

  /// [query] with its typos fixed, or null. A failure here never fails
  /// the search: it only goes without a correction.
  Future<String?> _correct(String query, List<String> translations) async {
    try {
      return (await _corrector(translations)).correct(query);
    } on Object catch (error, stack) {
      _correctorKey = null;
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'search'),
      );
      return null;
    }
  }

  String? _correctorKey;
  Future<SpellingCorrector>? _spelling;

  /// Builds the typo corrector's word list in the background (off the main
  /// isolate), so a first misspelled search does not wait for it.
  Future<void> warmUpSpelling() async {
    try {
      await _corrector(await _searchedTranslations());
    } on Object {
      _correctorKey = null; // Built again, and reported, when needed.
    }
  }

  void setKind(SearchKind kind) => state = state.copyWith(kind: kind);

  /// Lists the next page of hadith.
  void showMoreHadith() => state = state.copyWith(
    hadithShown: state.hadithShown + SearchState.hadithPage,
  );

  Future<void> setFilters(SearchFilters filters) {
    state = state.copyWith(filters: filters);
    return search(state.query);
  }

  Future<void> loadMore() async {
    final results = state.results.value;
    if (results == null || !state.hasMore || state.loadingMore) return;
    final generation = _generation;
    state = state.copyWith(loadingMore: true);
    final next = await ref
        .read(searchRepositoryProvider)
        .page(
          results,
          state.verses.length ~/ SearchRepository.pageSize,
          translationIds: _shownTranslations,
        );
    if (generation != _generation) return;
    state = state.copyWith(
      verses: [...state.verses, ...next],
      loadingMore: false,
    );
  }
}

final searchControllerProvider =
    NotifierProvider<QuranSearchController, SearchState>(
      QuranSearchController.new,
    );

/// Recent searches, most recent first; can be cleared.
class RecentSearches extends Notifier<List<String>> {
  @override
  List<String> build() =>
      ref.watch(settingsRepositoryProvider).recentSearches();

  Future<void> add(String query) async {
    state = await ref.read(settingsRepositoryProvider).addRecentSearch(query);
  }

  Future<void> clear() async {
    await ref.read(settingsRepositoryProvider).clearRecentSearches();
    state = const [];
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(
  RecentSearches.new,
);
