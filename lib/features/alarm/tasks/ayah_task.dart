import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/word_meanings_repository.dart';
import '../../../domain/alarm/wake_tasks.dart';
import '../../../domain/models/app_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../providers.dart';
import '../../../ui/theme/app_theme.dart';
import '../../../ui/theme/quran_typography.dart';
import '../../../ui/theme/translation_typography.dart';
import 'phrase_task.dart';
import 'task_layout.dart';

typedef _Verse = ({String reference, List<WordMeaning> words});

/// Tap the words of short verses in order. The verse is shown whole, and
/// fills in as its words are tapped; each word has its Urdu meaning.
class AyahTask extends ConsumerStatefulWidget {
  const AyahTask({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<AyahTask> createState() => _AyahTaskState();
}

class _AyahTaskState extends ConsumerState<AyahTask> {
  /// Short, well-known verses.
  static const _verses = [
    (1, 2),
    (2, 152),
    (87, 1),
    (94, 5),
    (94, 6),
    (110, 3),
    (112, 1),
  ];
  static const _rounds = 3;

  final _random = math.Random();
  late final Future<List<_Verse>> _loaded = _load();
  int _round = 0;

  Future<List<_Verse>> _load() async {
    final meanings = ref.read(wordMeaningsRepositoryProvider);
    final names = await ref.read(surahsProvider.future);
    final chosen = [..._verses]..shuffle(_random);
    final verses = [
      for (final (surah, ayah) in chosen.take(_rounds))
        (
          reference: '${names[surah - 1].nameSimple} · $surah:$ayah',
          words: await meanings.verse(surah, ayah),
        ),
    ];
    // Never a verse that cannot be finished: the phrases take over instead.
    if (verses.any((v) => v.words.length < 2)) {
      throw StateError('A verse has no words');
    }
    return verses;
  }

  void _next() {
    HapticFeedback.mediumImpact();
    if (_round + 1 < _rounds) return setState(() => _round++);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _loaded,
    builder: (context, loaded) {
      if (loaded.hasError) return PhraseTask(onDone: widget.onDone);
      final verses = loaded.data;
      if (verses == null) {
        return const Center(
          child: CircularProgressIndicator(color: QuranColors.heroGold),
        );
      }
      return TaskLayout(
        icon: Icons.auto_stories_outlined,
        step: _round,
        steps: _rounds,
        title: AppLocalizations.of(context).alarmAyahOf(_round + 1, _rounds),
        child: _VerseWords(
          key: ValueKey(_round),
          verse: verses[_round],
          random: _random,
          onDone: _next,
        ),
      );
    },
  );
}

class _VerseWords extends StatefulWidget {
  const _VerseWords({
    required this.verse,
    required this.random,
    required this.onDone,
    super.key,
  });

  final _Verse verse;
  final math.Random random;
  final VoidCallback onDone;

  @override
  State<_VerseWords> createState() => _VerseWordsState();
}

class _VerseWordsState extends State<_VerseWords> {
  late final _order = WordOrder([
    for (final word in widget.verse.words) word.arabic,
  ], widget.random);
  bool _wrong = false;

  void _tap(int word) {
    final right = _order.tap(word);
    right ? HapticFeedback.selectionClick() : HapticFeedback.heavyImpact();
    setState(() => _wrong = !right);
    if (_order.isDone) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.quranColors;
    final words = widget.verse.words;
    // The words' own Uthmani spelling needs a font made for it.
    final font = QuranFonts.of(QuranFont.scheherazadeNew);
    TextStyle arabic(double size, Color color) => QuranTypography.style(
      font: font,
      fontSize: size,
      color: color,
    ).copyWith(height: 1.9);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskPaper(
          child: Column(
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    for (final (i, word) in words.indexed)
                      TextSpan(
                        text: i == 0 ? word.arabic : ' ${word.arabic}',
                        style: TextStyle(
                          color: i < _order.placed
                              ? colors.quranText
                              : colors.quranText.withValues(alpha: 0.35),
                        ),
                      ),
                  ],
                ),
                key: const ValueKey('ayah'),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                locale: QuranTypography.locale,
                style: arabic(30, colors.quranText),
              ),
              const SizedBox(height: 4),
              Text(
                widget.verse.reference,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _wrong ? l10n.alarmAyahWrong : l10n.alarmAyahPrompt,
          key: const ValueKey('ayah-prompt'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: _wrong ? QuranColors.heroGold : QuranColors.heroInk,
            fontWeight: _wrong ? FontWeight.w700 : null,
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final word in _order.shuffled)
                _WordButton(
                  key: ValueKey('word-$word'),
                  word: words[word],
                  arabicStyle: arabic(24, colors.quranText),
                  onTap: _order.isTapped(word) ? null : () => _tap(word),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A word to tap, over its meaning; faded once it is in place.
class _WordButton extends StatelessWidget {
  const _WordButton({
    required this.word,
    required this.arabicStyle,
    required this.onTap,
    super.key,
  });

  final WordMeaning word;
  final TextStyle arabicStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final script = TranslationTypography.scriptFor(
      language: 'ur',
      isRtl: true,
      urduFont: TranslationFontScope.of(context),
    );
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: onTap == null ? 0.25 : 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72, maxWidth: 180),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    word.arabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    locale: QuranTypography.locale,
                    style: arabicStyle,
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
                        fontSize: 13,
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
