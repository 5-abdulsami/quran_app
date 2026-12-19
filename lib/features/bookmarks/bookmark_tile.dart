import 'package:flutter/material.dart';

import '../../domain/models/ayah.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/widgets/quran_text.dart';
import '../reader/verse_actions.dart';

/// What a bookmark's menu can do.
enum BookmarkAction { editNote, editCollection }

/// A bookmarked verse: reference, collection, a one-line Arabic snippet and
/// the note, with a labelled menu for the note and the collection.
class BookmarkTile extends StatelessWidget {
  const BookmarkTile({
    required this.bookmark,
    required this.ayah,
    required this.surah,
    required this.onTap,
    this.onAction,
    super.key,
  });

  final Bookmark bookmark;
  final Ayah ayah;
  final Surah surah;
  final VoidCallback onTap;

  /// The menu's choice; no menu when null (e.g. on Home).
  final ValueChanged<BookmarkAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = bookmark.note;
    final collection = bookmark.collection;

    return Semantics(
      button: true,
      label: l10n.verseSemantics(surah.nameSimple, ayah.ayahNumber),
      child: InkWell(
        onTap: onTap,
        onLongPress: () => showVerseActions(
          context,
          ayah: ayah,
          surah: surah,
          showReadInContext: true,
        ),
        child: Padding(
          // The menu brings its own 48 dp of space on the end side; without
          // it the Arabic needs the same margin as the start side.
          padding: EdgeInsetsDirectional.fromSTEB(
            16,
            10,
            onAction == null ? 16 : 4,
            10,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${surah.nameSimple} · ${ayah.verseKey}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        if (collection != null) CollectionPill(collection),
                      ],
                    ),
                    QuranText.ayah(
                      ayah,
                      fontSize: 20,
                      showNumber: false,
                      maxLines: 1,
                    ),
                    if (note != null) BookmarkNote(note),
                  ],
                ),
              ),
              if (onAction case final onAction?)
                BookmarkMenu(
                  hasNote: note != null,
                  hasCollection: collection != null,
                  onSelected: onAction,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The reader's collection name, as a small pill beside a bookmark's title.
class CollectionPill extends StatelessWidget {
  const CollectionPill(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        name,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// A bookmark's labelled menu: its note and its collection.
class BookmarkMenu extends StatelessWidget {
  const BookmarkMenu({
    required this.hasNote,
    required this.hasCollection,
    required this.onSelected,
    super.key,
  });

  final bool hasNote;
  final bool hasCollection;
  final ValueChanged<BookmarkAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<BookmarkAction>(
      tooltip: l10n.moreOptions,
      onSelected: onSelected,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: BookmarkAction.editNote,
          child: ListTile(
            leading: Icon(hasNote ? Icons.edit_note : Icons.note_add_outlined),
            title: Text(hasNote ? l10n.editNote : l10n.addNote),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: BookmarkAction.editCollection,
          child: ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(
              hasCollection ? l10n.changeCollection : l10n.addToCollection,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

/// A bookmark's note, under its text.
class BookmarkNote extends StatelessWidget {
  const BookmarkNote(this.note, {super.key});

  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      note,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
