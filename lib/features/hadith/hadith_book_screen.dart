import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../../ui/theme/translation_typography.dart';
import '../../ui/widgets/selectable_paragraphs.dart';
import 'hadith_actions.dart';
import 'hadith_providers.dart';
import 'hadith_widgets.dart';

/// One book: its hadith under their chapter (bab) headings, each with the
/// start of its Urdu.
class HadithBookScreen extends ConsumerWidget {
  const HadithBookScreen({
    required this.collection,
    required this.book,
    super.key,
  });

  final HadithCollection collection;
  final int book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final books = watchHadithBooks(ref, collection);
    final info = books.where((b) => b.id == book).firstOrNull;
    final (:chapters, :hadiths) = ref.watch(
      hadithBookProvider((collection, book)),
    );
    final chapterById = {for (final c in chapters) c.id: c};

    // A heading wherever the chapter changes.
    final rows = <Object>[];
    int? chapter;
    for (final h in hadiths) {
      if (h.chapter != chapter) {
        chapter = h.chapter;
        if (chapterById[chapter] case final c?) rows.add(c);
      }
      rows.add(h);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          info == null
              ? l10n.hadithBookNumber(book)
              : '${l10n.hadithBookNumber(book)} · ${info.name}',
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: rows.length,
        itemBuilder: (context, index) => switch (rows[index]) {
          final HadithChapter c => _ChapterHeading(chapter: c),
          final HadithEntry h => _HadithTile(entry: h),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _ChapterHeading extends StatelessWidget {
  const _ChapterHeading({required this.chapter});

  final HadithChapter chapter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SelectionArea(
        child: SelectableParagraphs(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (chapter.arabic.isNotEmpty)
                HadithArabicText(chapter.arabic, fontSize: 24),
              if (chapter.english.isNotEmpty)
                Text(
                  chapter.english,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HadithTile extends ConsumerWidget {
  const _HadithTile({required this.entry});

  final HadithEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final urdu = entry.urdu;
    final preview = urdu ?? entry.english;
    final isUrdu = urdu != null;
    final style = isUrdu
        ? TranslationTypography.style(
            context,
            language: 'ur',
            isRtl: true,
            fontSize: 15,
            base: theme.textTheme.bodyMedium,
          )
        : theme.textTheme.bodyMedium;

    return InkWell(
      key: ValueKey('hadith-${entry.number}'),
      onTap: () =>
          context.push(AppRoutes.hadithEntry(entry.collection, entry.number)),
      onLongPress: () => showHadithActions(context, entry),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.citation,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                HadithGradeChip(entry: entry),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: style,
            ),
          ],
        ),
      ),
    );
  }
}
