import 'package:flutter/material.dart';

import '../../data/hadith/hadith_bookmark_repository.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/translation_typography.dart';
import '../bookmarks/bookmark_tile.dart';
import 'hadith_actions.dart';
import 'hadith_widgets.dart';

/// A bookmarked hadith, laid out like a bookmarked verse: reference,
/// collection and grade, a snippet of its translation and the note, with
/// the same labelled menu for the note and the collection.
class HadithBookmarkTile extends StatelessWidget {
  const HadithBookmarkTile({
    required this.bookmark,
    required this.entry,
    required this.onTap,
    this.onAction,
    super.key,
  });

  final HadithBookmark bookmark;

  /// The hadith itself; null when its collection is not on the device.
  final HadithEntry? entry;
  final VoidCallback onTap;

  /// The menu's choice; no menu when null.
  final ValueChanged<BookmarkAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = l10n.hadithCollection(bookmark.collection);
    final title = '$name ${bookmark.number}';
    final note = bookmark.note;
    final collection = bookmark.savedCollection;
    final entry = this.entry;
    final urdu = entry?.urdu;

    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        onLongPress: entry == null
            ? null
            : () => showHadithActions(context, entry),
        child: Padding(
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
                  spacing: 2,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        if (collection != null) CollectionPill(collection),
                        if (entry != null) HadithGradeChip(entry: entry),
                      ],
                    ),
                    if (entry == null)
                      Text(
                        l10n.hadithNotDownloaded(name),
                        style: theme.textTheme.bodyMedium,
                      )
                    else
                      Text(
                        urdu ?? entry.english,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textDirection: urdu != null
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: urdu != null
                            ? TranslationTypography.style(
                                context,
                                language: 'ur',
                                isRtl: true,
                                fontSize: 15,
                              )
                            : theme.textTheme.bodyMedium,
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
