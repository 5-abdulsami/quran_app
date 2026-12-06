import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/bookmark.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/keyboard.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/readable_width.dart';
import '../hadith/hadith_bookmark_list.dart';
import 'bookmark_providers.dart';
import 'bookmark_tile.dart';

enum BookmarkSort { newest, mushaf }

/// Every bookmark: tap to read in context, swipe to delete (with undo).
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  BookmarkSort _sort = BookmarkSort.newest;

  /// Shows only this collection; null shows every bookmark.
  String? _collection;

  /// The hadith bookmarks instead of the verses.
  var _hadith = false;

  Future<void> _onAction(Bookmark bookmark, BookmarkAction action) =>
      switch (action) {
        BookmarkAction.editNote => _editNote(bookmark.verseKey, bookmark.note),
        BookmarkAction.editCollection => _editCollection(bookmark),
      };

  Future<void> _editCollection(Bookmark bookmark) async {
    final existing = ref.read(bookmarkCollectionsProvider).value ?? const [];
    final chosen = await showDialog<(String?,)>(
      context: context,
      builder: (_) =>
          _CollectionDialog(current: bookmark.collection, existing: existing),
    );
    if (chosen == null) return;
    await ref
        .read(bookmarkRepositoryProvider)
        .setCollection(bookmark.verseKey, chosen.$1);
  }

  Future<void> _editNote(String verseKey, String? current) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: current),
    );
    if (note != null) {
      await ref.read(bookmarkRepositoryProvider).setNote(verseKey, note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navBookmarks),
        actions: [
          if (!_hadith)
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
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
          Expanded(
            child: _hadith ? const HadithBookmarkList() : _verses(context),
          ),
        ],
      ),
    );
  }

  Widget _verses(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verses = ref.watch(bookmarkedVersesProvider);
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    final collections =
        ref.watch(bookmarkCollectionsProvider).value ?? const <String>[];
    final filter = collections.contains(_collection) ? _collection : null;
    return AsyncValueView(
      value: verses,
      onRetry: () => ref.invalidate(bookmarkedVersesProvider),
      data: (all) {
        if (all.isEmpty || surahs.isEmpty) {
          return const _EmptyBookmarks();
        }
        final filtered = filter == null
            ? all
            : all.where((v) => v.bookmark.collection == filter).toList();
        final sorted = _sort == BookmarkSort.newest
            ? filtered
            : ([...filtered]..sort((a, b) => a.ayah.id.compareTo(b.ayah.id)));
        return Column(
          children: [
            if (collections.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.filterAll),
                      selected: filter == null,
                      onSelected: (_) => setState(() => _collection = null),
                    ),
                    for (final name in collections)
                      ChoiceChip(
                        label: Text(name),
                        selected: filter == name,
                        onSelected: (_) => setState(() => _collection = name),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.separated(
                itemCount: sorted.length,
                separatorBuilder: (_, _) =>
                    const Divider(indent: 16, endIndent: 16),
                itemBuilder: (context, index) {
                  final (:bookmark, :ayah) = sorted[index];
                  return ReadableWidth(
                    child: Dismissible(
                      key: ValueKey('bookmark-${bookmark.verseKey}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: Icon(
                          Icons.delete_outline,
                          semanticLabel: l10n.delete,
                        ),
                      ),
                      onDismissed: (_) async {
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
                          AppRoutes.surah(
                            ayah.surahNumber,
                            ayah: ayah.ayahNumber,
                          ),
                        ),
                        onAction: (action) => _onAction(bookmark, action),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Picks an existing collection, names a new one, or removes it from any.
/// Pops `(name,)`, `(null,)` for none, or nothing when cancelled.
class _CollectionDialog extends StatefulWidget {
  const _CollectionDialog({required this.current, required this.existing});

  final String? current;
  final List<String> existing;

  @override
  State<_CollectionDialog> createState() => _CollectionDialogState();
}

class _CollectionDialogState extends State<_CollectionDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pop(String? name) => Navigator.of(context).pop((name,));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.collection),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in widget.existing)
              ListTile(
                leading: Icon(
                  name == widget.current ? Icons.folder : Icons.folder_outlined,
                ),
                title: Text(name),
                selected: name == widget.current,
                onTap: () => _pop(name),
              ),
            if (widget.current != null)
              ListTile(
                leading: const Icon(Icons.folder_off_outlined),
                title: Text(l10n.noCollection),
                onTap: () => _pop(null),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: TextField(
                key: const ValueKey('new-collection'),
                controller: _name,
                onTapOutside: dismissKeyboard,
                maxLength: Bookmark.maxCollectionLength,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.newCollection,
                  hintText: l10n.newCollectionHint,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) _pop(value);
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : () => _pop(_name.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({this.initial});
  final String? initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.initial == null ? l10n.addNote : l10n.editNote),
      content: TextField(
        onTapOutside: dismissKeyboard,
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        maxLength: 500,
        decoration: InputDecoration(hintText: l10n.note),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: 64,
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.bookmarksEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => context.go(AppRoutes.surahs),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(l10n.browseSurahs),
            ),
          ],
        ),
      ),
    );
  }
}
