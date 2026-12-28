import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/quran/references.dart';
import 'domain/models/hadith.dart';
import 'features/about/about_screen.dart';
import 'features/alarm/alarm_screen.dart';
import 'features/alarm/ring_screen.dart';
import 'features/ask/ask_screen.dart';
import 'features/audio/recitation_settings_screen.dart';
import 'features/ayah_detail/ayah_detail_screen.dart';
import 'features/bookmarks/bookmarks_screen.dart';
import 'features/calendar/hijri_calendar_screen.dart';
import 'features/duas/dua_category_screen.dart';
import 'features/duas/duas_screen.dart';
import 'features/hadith/hadith_book_screen.dart';
import 'features/hadith/hadith_books_screen.dart';
import 'features/hadith/hadith_detail_screen.dart';
import 'features/hadith/hadith_screen.dart';
import 'features/hadith/hadith_search_screen.dart';
import 'features/home/home_screen.dart';
import 'features/juz/juz_reader_screen.dart';
import 'features/khatam/khatam_screen.dart';
import 'features/mushaf/mushaf_screen.dart';
import 'features/names/names_screen.dart';
import 'features/qibla/qibla_screen.dart';
import 'features/quran/quran_index_screen.dart';
import 'features/search/search_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/settings/translations_screen.dart';
import 'features/stats/stats_screen.dart';
import 'features/surahs/surah_reader_screen.dart';
import 'ui/app_shell.dart';
import 'ui/widgets/not_found_screen.dart';

/// Every deep-linkable location, built in one place so paths never drift.
abstract final class AppRoutes {
  static const home = '/';
  static const surahs = '/surahs';
  static const juzIndex = '/juz';
  static const search = '/search';
  static const bookmarks = '/bookmarks';
  static const settings = '/settings';
  static const translations = '/settings/translations';
  static const recitation = '/settings/recitation';
  static const about = '/about';
  static const khatam = '/khatam';
  static const stats = '/stats';
  static const names = '/names';
  static const duas = '/duas';

  /// One category of duas ("morning").
  static String duaCategory(String id) => '/duas/$id';
  static const alarm = '/alarm';

  /// The alarm while it rings.
  static const alarmRinging = '/alarm/ringing';
  static const qibla = '/qibla';
  static const calendar = '/calendar';
  static const hadith = '/hadith';
  static const hadithSearch = '/hadith/search';

  /// A collection's books.
  static String hadithCollection(HadithCollection collection) =>
      '/hadith/${collection.id}';

  /// One book's hadith.
  static String hadithBook(HadithCollection collection, int book) =>
      '/hadith/${collection.id}/book/$book';

  /// One hadith ("1", "8a").
  static String hadithEntry(HadithCollection collection, String number) =>
      '/hadith/${collection.id}/${Uri.encodeComponent(number)}';

  static String surah(int number, {int? ayah}) =>
      ayah == null ? '/surah/$number' : '/surah/$number?ayah=$ayah';

  static String juz(int number, {String? verseKey}) => verseKey == null
      ? '/juz/$number'
      : '/juz/$number?verse=${Uri.encodeQueryComponent(verseKey)}';

  static String ayah(int surah, int ayah) => '/ayah/$surah/$ayah';

  /// The mushaf page view, at [page] (and briefly marking [verseKey]).
  static String mushaf({int page = 1, String? verseKey}) => verseKey == null
      ? '/mushaf?page=$page'
      : '/mushaf?page=$page&verse=${Uri.encodeQueryComponent(verseKey)}';

  /// Smart search: [query] answered by meaning.
  static String ask(String query) =>
      '/ask?q=${Uri.encodeQueryComponent(query)}';

  static String searchFor(String query) =>
      '/search?q=${Uri.encodeQueryComponent(query)}';

  /// Where a parsed reference leads.
  static String forTarget(NavigationTarget target) => switch (target) {
    SurahTarget(:final surah) => AppRoutes.surah(surah),
    VerseTarget(:final surah, :final ayah) => AppRoutes.surah(
      surah,
      ayah: ayah,
    ),
    JuzTarget(:final juz) => AppRoutes.juz(juz),
  };
}

int? _int(String? value) => value == null ? null : int.tryParse(value);

HadithCollection? _collection(GoRouterState state) =>
    HadithCollection.byId(state.pathParameters['collection'] ?? '');

/// Builds the app's router. Invalid parameters render [NotFoundScreen].
///
/// Each router has its own root navigator key, so two copies of the app
/// (as in the store screenshots) never share one.
GoRouter buildRouter({String initialLocation = AppRoutes.home}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // The Quran tab: the surahs, or the juz.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.surahs,
                builder: (context, state) => const QuranIndexScreen(),
              ),
              GoRoute(
                path: AppRoutes.juzIndex,
                builder: (context, state) =>
                    const QuranIndexScreen(initialView: QuranView.juz),
                routes: [
                  GoRoute(
                    path: ':n',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) {
                      final juz = _int(state.pathParameters['n']);
                      if (juz == null || juz < 1 || juz > juzCount) {
                        return const NotFoundScreen();
                      }
                      final verse = state.uri.queryParameters['verse'];
                      final valid =
                          verse != null && parseVerseKey(verse) != null;
                      return JuzReaderScreen(
                        key: ValueKey('juz-$juz-$verse'),
                        juz: juz,
                        initialVerseKey: valid ? verse : null,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.hadith,
                builder: (context, state) => const HadithScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => const HadithSearchScreen(),
                  ),
                  GoRoute(
                    path: ':collection',
                    builder: (context, state) => switch (_collection(state)) {
                      final c? => HadithBooksScreen(collection: c),
                      null => const NotFoundScreen(),
                    },
                    routes: [
                      GoRoute(
                        path: 'book/:book',
                        builder: (context, state) {
                          final collection = _collection(state);
                          final book = _int(state.pathParameters['book']);
                          if (collection == null || book == null) {
                            return const NotFoundScreen();
                          }
                          return HadithBookScreen(
                            collection: collection,
                            book: book,
                          );
                        },
                      ),
                      GoRoute(
                        path: ':number',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) {
                          final collection = _collection(state);
                          final number = state.pathParameters['number'];
                          if (collection == null || number == null) {
                            return const NotFoundScreen();
                          }
                          return HadithDetailScreen(
                            key: ValueKey('hadith-${collection.id}-$number'),
                            collection: collection,
                            number: number,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => SearchScreen(
                  initialQuery: state.uri.queryParameters['q'] ?? '',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookmarks,
                builder: (context, state) => const BookmarksScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/surah/:n',
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final surah = _int(state.pathParameters['n']);
          if (surah == null || ayahCount(surah) == null) {
            return const NotFoundScreen();
          }
          final ayahParam = state.uri.queryParameters['ayah'];
          final ayah = _int(ayahParam);
          if (ayahParam != null &&
              (ayah == null || !isValidVerseKey(surah, ayah))) {
            return const NotFoundScreen();
          }
          return SurahReaderScreen(
            key: ValueKey('surah-$surah-$ayah'),
            surah: surah,
            initialAyah: ayah,
          );
        },
      ),
      GoRoute(
        path: '/mushaf',
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final pageParam = state.uri.queryParameters['page'];
          final page = pageParam == null ? 1 : _int(pageParam);
          if (page == null || page < 1 || page > mushafPageCount) {
            return const NotFoundScreen();
          }
          final verse = state.uri.queryParameters['verse'];
          final valid = verse != null && parseVerseKey(verse) != null;
          return MushafScreen(
            key: ValueKey('mushaf-$page-$verse'),
            initialPage: page,
            initialVerseKey: valid ? verse : null,
          );
        },
      ),
      GoRoute(
        path: '/ayah/:surah/:ayah',
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final surah = _int(state.pathParameters['surah']);
          final ayah = _int(state.pathParameters['ayah']);
          if (surah == null || ayah == null || !isValidVerseKey(surah, ayah)) {
            return const NotFoundScreen();
          }
          return AyahDetailScreen(
            key: ValueKey('ayah-$surah:$ayah'),
            surah: surah,
            ayah: ayah,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'translations',
            parentNavigatorKey: rootKey,
            builder: (context, state) => const TranslationsScreen(),
          ),
          GoRoute(
            path: 'recitation',
            parentNavigatorKey: rootKey,
            builder: (context, state) => const RecitationSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.about,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.khatam,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const KhatamScreen(),
      ),
      GoRoute(
        path: AppRoutes.stats,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: AppRoutes.names,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const NamesScreen(),
      ),
      GoRoute(
        path: AppRoutes.duas,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const DuasScreen(),
        routes: [
          GoRoute(
            path: ':category',
            parentNavigatorKey: rootKey,
            builder: (context, state) =>
                DuaCategoryScreen(id: state.pathParameters['category']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.alarm,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const AlarmScreen(),
      ),
      GoRoute(
        path: AppRoutes.alarmRinging,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const RingScreen(),
      ),
      GoRoute(
        path: AppRoutes.qibla,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const QiblaScreen(),
      ),
      GoRoute(
        path: '/ask',
        parentNavigatorKey: rootKey,
        builder: (context, state) =>
            AskScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        parentNavigatorKey: rootKey,
        builder: (context, state) => const HijriCalendarScreen(),
      ),
    ],
  );
}
