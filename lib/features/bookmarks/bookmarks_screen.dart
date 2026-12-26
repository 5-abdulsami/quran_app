import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/hadith/hadith_bookmark_repository.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/hadith.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/keyboard.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/list_with_header.dart';
import '../../ui/widgets/readable_width.dart';
import '../hadith/hadith_bookmark_tile.dart';
import '../hadith/hadith_providers.dart';
import 'bookmark_dialogs.dart';
import 'bookmark_providers.dart';
import 'bookmark_search.dart';
import 'bookmark_tile.dart';

enum BookmarkSort { newest, mushaf }

/// Every bookmark, verses and hadith: tap to read in context, swipe to
/// delete (with undo), file under collections and add notes from each
/// one's menu. One search finds both, by note, collection or text.
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  BookmarkSort _sort = BookmarkSort.newest;

  /// Shows only the verses in this collection; null shows every one.
  String? _verseFilter;

  /// Shows only the hadith in this collection; null shows every one.
  String? _hadithFilter;

  /// The hadith bookmarks instead of the verses.
  var _hadith = false;

  final _query = TextEditingController();
  final _verseText = FoldedTextCache();
  final _hadithText = FoldedTextCache();

  /// Each hadith bookmark's hadith, looked up once per set of installed
  /// collections rather than on every build.
  final _entries = <String, HadithEntry?>{};
  Set<HadithCollection>? _entriesFor;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  // --- Actions ----------------------------------------------------------------

  /// Every collection name in use, verses' and hadith's, so a collection
  /// can hold both.
  List<String> get _allCollections => {
    ...?ref.read(bookmarkCollectionsProvider).value,
    ...?ref.read(hadithBookmarkCollectionsProvider).value,
  }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  Future<void> _onVerseAction(Bookmark bookmark, BookmarkAction action) async {
    final repo = ref.read(bookmarkRepositoryProvider);
    switch (action) {
      case BookmarkAction.editNote:
        final note = await showNoteDialog(context, current: bookmark.note);
        if (note != null) await repo.setNote(bookmark.verseKey, note);
      case BookmarkAction.editCollection:
        final chosen = await showCollectionDialog(
          context,
          current: bookmark.collection,
          existing: _allCollections,
        );
        if (chosen != null) {
          await repo.setCollection(bookmark.verseKey, chosen.$1);
        }
    }
  }

  Future<void> _onHadithAction(
    HadithBookmark bookmark,
    BookmarkAction action,
  ) async {
    final repo = ref.read(hadithBookmarkRepositoryProvider);
    switch (action) {
      case BookmarkAction.editNote:
        final note = await showNoteDialog(context, current: bookmark.note);
        if (note != null) {
          await repo.setNote(bookmark.collection, bookmark.number, note);
        }
      case BookmarkAction.editCollection:
        final chosen = await showCollectionDialog(
          context,
          current: bookmark.savedCollection,
          existing: _allCollections,
        );
        if (chosen != null) {
          await repo.setCollection(
            bookmark.collection,
            bookmark.number,
            chosen.$1,
          );
        }
    }
  }

  HadithEntry? _entryFor(HadithBookmark bookmark) {
    final installed = ref.read(installedHadithProvider);
    if (!identical(installed, _entriesFor)) {
      _entries.clear();
      _entriesFor = installed;
    }
    return _entries.putIfAbsent(
      bookmark.key,
      () => installed.contains(bookmark.collection)
          ? ref
                .read(hadithStoreProvider)
                .byNumber(bookmark.collection, bookmark.number)
          : null,
    );
  }

  // --- Layout -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Rebuilds the hadith when a collection is downloaded or removed.
    ref.watch(installedHadithProvider);
    final query = BookmarkQuery(_query.text);
    final searching = !query.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navBookmarks),
        actions: [
          if (!_hadith || searching)
            PopupMenuButton<BookmarkSort>(
              tooltip: l10n.sort,
              icon: const Icon(Icons.sort),
              initialValue: _sort,
              onSelected: (sort) => setState(() => _sort = sort),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: BookmarkSort.newest,
                  child: Text(l10n.sortNewest),
                ),
                PopupMenuItem(
                  value: BookmarkSort.mushaf,
                  child: Text(l10n.sortMushaf),
                ),
              ],
            ),
          const SettingsAction(),
        ],
      ),
      body: ListWithHeader(
        header: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const ValueKey('bookmark-search'),
              controller: _query,
              onTapOutside: dismissKeyboard,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchBookmarks,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clear,
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_query.clear),
                      ),
              ),
            ),
          ),
          if (!searching) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  key: const ValueKey('saved-kind'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.navQuran)),
                    ButtonSegment(value: true, label: Text(l10n.navHadith)),
                  ],
                  selected: {_hadith},
                  onSelectionChanged: (s) => setState(() => _hadith = s.single),
                ),
              ),
            ),
            _collectionChips(),
          ],
        ],
        child: searching
            ? _results(context, query)
            : _hadith
            ? _hadithList(context)
            : _verses(context),
      ),
    );
  }

  List<BookmarkedVerse> _sorted(List<BookmarkedVerse> verses) =>
      _sort == BookmarkSort.newest
      ? verses
      : ([...verses]..sort((a, b) => a.ayah.id.compareTo(b.ayah.id)));

  /// The verses' or the hadith's collections, to show only one.
  Widget _collectionChips() {
    final names =
        ref
            .watch(
              _hadith
                  ? hadithBookmarkCollectionsProvider
                  : bookmarkCollectionsProvider,
            )
            .value ??
        const <String>[];
    final filter = _hadith ? _hadithFilter : _verseFilter;
    return _CollectionChips(
      names: names,
      selected: names.contains(filter) ? filter : null,
      onSelected: (name) =>
          setState(() => _hadith ? _hadithFilter = name : _verseFilter = name),
    );
  }

  Widget _verses(BuildContext context) {
    final verses = ref.watch(bookmarkedVersesProvider);
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    final collections =
        ref.watch(bookmarkCollectionsProvider).value ?? const <String>[];
    final filter = collections.contains(_verseFilter) ? _verseFilter : null;
    return AsyncValueView(
      value: verses,
      onRetry: () => ref.invalidate(bookmarkedVersesProvider),
      data: (all) {
        if (all.isEmpty || surahs.isEmpty) {
          return const _EmptyBookmarks();
        }
        final shown = _sorted(
          filter == null
              ? all
              : all.where((v) => v.bookmark.collection == filter).toList(),
        );
        return ListView.separated(
          itemCount: shown.length,
          separatorBuilder: (_, _) => const _Divider(),
          itemBuilder: (context, index) =>
              _verseItem(context, shown[index], surahs),
        );
      },
    );
  }

  Widget _hadithList(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bookmarks =
        ref.watch(hadithBookmarksProvider).value ?? const <HadithBookmark>[];
    final collections =
        ref.watch(hadithBookmarkCollectionsProvider).value ?? const <String>[];
    final filter = collections.contains(_hadithFilter) ? _hadithFilter : null;
    if (bookmarks.isEmpty) {
      return _EmptyBookmarks(message: l10n.noHadithBookmarks, browse: false);
    }
    final shown = filter == null
        ? bookmarks
        : bookmarks.where((b) => b.savedCollection == filter).toList();
    return ListView.separated(
      itemCount: shown.length,
      separatorBuilder: (_, _) => const _Divider(),
      itemBuilder: (context, index) => _hadithItem(context, shown[index]),
    );
  }

  /// Verses and hadith together, each matching every word of [query] in its
  /// note, collection, reference or text.
  Widget _results(BuildContext context, BookmarkQuery query) {
    final l10n = AppLocalizations.of(context);
    final verses =
        ref.watch(bookmarkedVersesProvider).value ?? const <BookmarkedVerse>[];
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    final hadith =
        ref.watch(hadithBookmarksProvider).value ?? const <HadithBookmark>[];

    final verseHits = surahs.isEmpty
        ? const <BookmarkedVerse>[]
        : [
            for (final v in _sorted(verses))
              if (query.matches(_verseSearchText(v, surahs))) v,
          ];
    final hadithHits = [
      for (final b in hadith)
        if (query.matches(_hadithSearchText(b, l10n))) b,
    ];

    if (verseHits.isEmpty && hadithHits.isEmpty) {
      return _EmptyBookmarks(
        icon: Icons.search_off,
        message: l10n.bookmarksNoMatch,
        browse: false,
      );
    }

    return ListView(
      key: const ValueKey('bookmark-results'),
      children: [
        if (verseHits.isNotEmpty) ...[
          _SectionHeader(l10n.navQuran, count: verseHits.length),
          for (final (i, v) in verseHits.indexed) ...[
            if (i > 0) const _Divider(),
            _verseItem(context, v, surahs),
          ],
        ],
        if (hadithHits.isNotEmpty) ...[
          _SectionHeader(l10n.navHadith, count: hadithHits.length),
          for (final (i, b) in hadithHits.indexed) ...[
            if (i > 0) const _Divider(),
            _hadithItem(context, b),
          ],
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  String _verseSearchText(BookmarkedVerse verse, List<Surah> surahs) {
    final (:bookmark, :ayah) = verse;
    final surah = surahs[ayah.surahNumber - 1];
    final content = _verseText.get(
      bookmark.verseKey,
      ayah,
      () => [
        ayah.verseKey,
        surah.nameSimple,
        surah.nameTranslated,
        surah.nameArabic,
        ayah.textUthmani,
        for (final t in ayah.translations) t.text,
      ],
    );
    return '$content ${foldBookmarkText([bookmark.note, bookmark.collection])}';
  }

  String _hadithSearchText(HadithBookmark bookmark, AppLocalizations l10n) {
    final entry = _entryFor(bookmark);
    final content = _hadithText.get(
      bookmark.key,
      entry ?? bookmark,
      () => [entry?.arabic, entry?.english, entry?.urdu],
    );
    final fresh = foldBookmarkText([
      l10n.hadithCollection(bookmark.collection),
      bookmark.number,
      bookmark.note,
      bookmark.savedCollection,
    ]);
    return '$content $fresh';
  }

  Widget _verseItem(
    BuildContext context,
    BookmarkedVerse verse,
    List<Surah> surahs,
  ) {
    final (:bookmark, :ayah) = verse;
    return _Removable(
      key: ValueKey('bookmark-${bookmark.verseKey}'),
      onRemoved: () async {
        final l10n = AppLocalizations.of(context);
        final repo = ref.read(bookmarkRepositoryProvider);
        final messenger = ScaffoldMessenger.of(context);
        await repo.remove(bookmark.verseKey);
        messenger.showToast(
          l10n.bookmarkRemoved,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => repo.add(bookmark),
          ),
        );
      },
      child: BookmarkTile(
        bookmark: bookmark,
        ayah: ayah,
        surah: surahs[ayah.surahNumber - 1],
        onTap: () => context.push(
          AppRoutes.surah(ayah.surahNumber, ayah: ayah.ayahNumber),
        ),
        onAction: (action) => _onVerseAction(bookmark, action),
      ),
    );
  }

  Widget _hadithItem(BuildContext context, HadithBookmark bookmark) {
    final entry = _entryFor(bookmark);
    return _Removable(
      key: ValueKey('hadith-bookmark-${bookmark.key}'),
      onRemoved: () async {
        final l10n = AppLocalizations.of(context);
        final repo = ref.read(hadithBookmarkRepositoryProvider);
        final messenger = ScaffoldMessenger.of(context);
        await repo.remove(bookmark.collection, bookmark.number);
        messenger.showToast(
          l10n.bookmarkRemoved,
          action: SnackBarAction(
            label: l10n.undo,
            // Puts it back as it was: note, collection and date.
            onPressed: () => repo.add(bookmark),
          ),
        );
      },
      child: HadithBookmarkTile(
        bookmark: bookmark,
        entry: entry,
        onTap: () => context.push(
          entry == null
              ? AppRoutes.hadith
              : AppRoutes.hadithEntry(entry.collection, entry.number),
        ),
        onAction: (action) => _onHadithAction(bookmark, action),
      ),
    );
  }
}

/// Swipe toward the start to delete.
class _Removable extends StatelessWidget {
  const _Removable({
    required super.key,
    required this.onRemoved,
    required this.child,
  });

  final Future<void> Function() onRemoved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReadableWidth(
      child: Dismissible(
        key: key!,
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Icon(Icons.delete_outline, semanticLabel: l10n.delete),
        ),
        onDismissed: (_) => onRemoved(),
        child: child,
      ),
    );
  }
}

/// "All" and each collection in use; nothing when there are none.
class _CollectionChips extends StatelessWidget {
  const _CollectionChips({
    required this.names,
    required this.selected,
    required this.onSelected,
  });

  final List<String> names;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text(l10n.filterAll),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final name in names)
            ChoiceChip(
              label: Text(name),
              selected: selected == name,
              onSelected: (_) => onSelected(name),
            ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(indent: 16, endIndent: 16);
}

/// "Quran  3" above a group of search results.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ReadableWidth(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
        child: Row(
          spacing: 8,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks({
    this.icon = Icons.bookmark_border,
    this.message,
    this.browse = true,
  });

  final IconData icon;

  /// Defaults to the verses' empty message.
  final String? message;

  /// Whether to offer browsing the surahs.
  final bool browse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              message ?? l10n.bookmarksEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (browse) ...[
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () => context.go(AppRoutes.surahs),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l10n.browseSurahs),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
