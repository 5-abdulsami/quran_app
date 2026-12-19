import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/word_meanings_repository.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/theme/translation_typography.dart';
import '../../ui/widgets/selectable_paragraphs.dart';

/// A verse's words, each with its Urdu meaning.
final wordMeaningsProvider = FutureProvider.autoDispose
    .family<List<WordMeaning>, (int, int)>(
      (ref, verse) =>
          ref.watch(wordMeaningsRepositoryProvider).verse(verse.$1, verse.$2),
    );

/// Shows [ayah] word by word: each Arabic word above its Urdu meaning,
/// read right to left.
Future<void> showWordByWord(
  BuildContext context, {
  required Ayah ayah,
  required Surah surah,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.6,
    minChildSize: 0.3,
    maxChildSize: 0.92,
    builder: (context, scroll) =>
        _WordByWord(ayah: ayah, surah: surah, scroll: scroll),
  ),
);

class _WordByWord extends ConsumerWidget {
  const _WordByWord({
    required this.ayah,
    required this.surah,
    required this.scroll,
  });

  final Ayah ayah;
  final Surah surah;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final words = ref
        .watch(wordMeaningsProvider((ayah.surahNumber, ayah.ayahNumber)))
        .value;

    return ListView(
      key: const ValueKey('word-by-word'),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(
          '${l10n.wordByWord} · ${surah.nameSimple} ${ayah.verseKey}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (words == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in words.indexed)
                  WordCard(key: ValueKey('word-${i + 1}'), word: word),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Text(
          l10n.wordMeaningsCredit,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// One word: the Arabic, and under it the meaning. Each card is selected on
/// its own: a selection across cards would copy the words left to right.
class WordCard extends StatelessWidget {
  const WordCard({required this.word, super.key});

  final WordMeaning word;

  /// The words' own Uthmani spelling needs a font made for it.
  static final _arabicFont = QuranFonts.of(QuranFont.scheherazadeNew);

  @override
  Widget build(BuildContext context) {
    final colors = context.quranColors;
    final scheme = Theme.of(context).colorScheme;
    final script = TranslationTypography.scriptFor(
      language: 'ur',
      isRtl: true,
      urduFont: TranslationFontScope.of(context),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 64, maxWidth: 168),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.sourceBackground,
          border: Border.all(color: colors.sourceBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 10, 6),
          child: SelectionArea(
            child: SelectableParagraphs(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    word.arabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    locale: QuranTypography.locale,
                    style: QuranTypography.style(
                      font: _arabicFont,
                      fontSize: 26,
                      color: colors.quranText,
                    ).copyWith(height: 2),
                  ),
                  if (word.meaning.isNotEmpty)
                    Text(
                      TranslationTypography.displayText(word.meaning, script),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TranslationTypography.style(
                        context,
                        language: 'ur',
                        isRtl: true,
                        fontSize: 14,
                        base: TextStyle(color: scheme.primary),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
