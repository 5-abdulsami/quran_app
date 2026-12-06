import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/translation_typography.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/readable_width.dart';
import 'hadith_providers.dart';
import 'hadith_widgets.dart';

/// The Saved tab's hadith: tap to read, swipe to remove (with undo).
class HadithBookmarkList extends ConsumerWidget {
  const HadithBookmarkList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bookmarks = ref.watch(hadithBookmarksProvider).value ?? const [];
    ref.watch(installedHadithProvider);
    final store = ref.watch(hadithStoreProvider);

    if (bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.noHadithBookmarks, textAlign: TextAlign.center),
        ),
      );
    }

    return ListView.separated(
      itemCount: bookmarks.length,
      separatorBuilder: (_, _) => const Divider(indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        final bookmark = bookmarks[index];
        final entry = store.byNumber(bookmark.collection, bookmark.number);
        final name = l10n.hadithCollection(bookmark.collection);
        final urdu = entry?.urdu;
        return ReadableWidth(
          child: Dismissible(
            key: ValueKey('hadith-bookmark-${bookmark.key}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: AlignmentDirectional.centerEnd,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              color: theme.colorScheme.errorContainer,
              child: Icon(Icons.delete_outline, semanticLabel: l10n.delete),
            ),
            onDismissed: (_) async {
              final repo = ref.read(hadithBookmarkRepositoryProvider);
              final messenger = ScaffoldMessenger.of(context);
              await repo.toggle(bookmark.collection, bookmark.number);
              messenger.showToast(
                l10n.bookmarkRemoved,
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: () =>
                      repo.toggle(bookmark.collection, bookmark.number),
                ),
              );
            },
            child: ListTile(
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$name ${bookmark.number}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (entry != null) HadithGradeChip(entry: entry),
                ],
              ),
              subtitle: entry == null
                  ? Text(l10n.hadithNotDownloaded(name))
                  : Text(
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
                          : null,
                    ),
              onTap: () => context.push(
                entry == null
                    ? AppRoutes.hadith
                    : AppRoutes.hadithEntry(entry.collection, entry.number),
              ),
            ),
          ),
        );
      },
    );
  }
}
