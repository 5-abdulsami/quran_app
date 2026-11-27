import 'package:flutter/material.dart';

import '../../domain/models/ayah.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/widgets/quran_text.dart';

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
                        if (collection != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              collection,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                    QuranText.ayah(
                      ayah,
                      fontSize: 20,
                      showNumber: false,
                      maxLines: 1,
                    ),
                    if (note != null)
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (onAction case final onAction?)
                PopupMenuButton<BookmarkAction>(
                  tooltip: l10n.moreOptions,
                  onSelected: onAction,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: BookmarkAction.editNote,
                      child: ListTile(
                        leading: Icon(
                          note == null
                              ? Icons.note_add_outlined
                              : Icons.edit_note,
                        ),
                        title: Text(
                          note == null ? l10n.addNote : l10n.editNote,
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: BookmarkAction.editCollection,
                      child: ListTile(
                        leading: const Icon(Icons.folder_outlined),
                        title: Text(
                          collection == null
                              ? l10n.addToCollection
                              : l10n.changeCollection,
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
