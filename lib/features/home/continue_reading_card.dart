import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/time_ago.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../bookmarks/bookmark_providers.dart';
import '../daily/daily_providers.dart';
import '../juz/juz_index_screen.dart';

/// Resumes the exact ayah last read, in surah, juz or mushaf mode, with how
/// long ago and how far through it was.
class ContinueReadingCard extends ConsumerWidget {
  const ContinueReadingCard({required this.surahs, super.key});

  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hijri = ref.watch(dailyDateProvider.select((d) => d.hijri));
    final position = ref.watch(mostRecentPositionProvider).value;
    final juzs = ref.watch(juzsProvider).value ?? const <Juz>[];
    final now = ref.watch(clockProvider)();
    final verse = position == null ? null : parseVerseKey(position.verseKey);
    final surah = verse == null
        ? null
        : surahs.elementAtOrNull(verse.surah - 1);

    String title;
    String? detail;
    String location;
    double? progress;
    if (position != null && verse != null && surah != null) {
      title = '${surah.nameSimple} · ${position.verseKey}';
      final ago = timeAgo(l10n, position.updatedAt, now);
      (detail, location, progress) = switch (position.mode) {
        ReadingMode.surah => (
          ago,
          AppRoutes.surah(verse.surah, ayah: verse.ayah),
          verse.ayah / surah.ayahCount,
        ),
        ReadingMode.juz => (
          '${l10n.juzNumber(position.ref)} · $ago',
          AppRoutes.juz(position.ref, verseKey: position.verseKey),
          switch (juzs.elementAtOrNull(position.ref - 1)) {
            final juz? => juzProgress(juz, position.verseKey),
            null => null,
          },
        ),
        ReadingMode.page => (
          '${l10n.mushaf} · ${l10n.pageNumber(position.ref)} · $ago',
          AppRoutes.mushaf(page: position.ref, verseKey: position.verseKey),
          position.ref / mushafPageCount,
        ),
      };
    } else {
      // Nothing read yet: the card starts at the beginning of the mushaf.
      title = l10n.continueReadingEmpty;
      detail = null;
      location = AppRoutes.surah(1);
    }
    final started = position != null;
    final colors = context.quranColors;
    const ink = QuranColors.heroInk;
    final percent = progress?.clamp(0.0, 1.0);

    // The deep green header card: the Hijri date, where the reader left off and
    // how far through it they are.
    return DecoratedBox(
      key: const ValueKey('continue-reading'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [colors.heroStart, colors.heroEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.heroEnd.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(location),
          child: Stack(
            children: [
              // The app's mark, faint, as the card's ornament.
              PositionedDirectional(
                end: -24,
                top: -12,
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 150,
                    child: CustomPaint(
                      painter: MihrabMarkPainter(
                        color: ink.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.hijri(hijri),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: ink.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _ProgressRing(value: percent),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.continueReading,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: ink.withValues(alpha: 0.75),
                                ),
                              ),
                              const SizedBox(height: 2),
                              // The name in English and in Arabic, side by
                              // side where they fit.
                              Wrap(
                                spacing: 10,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    title,
                                    style:
                                        (started
                                                ? theme.textTheme.titleLarge
                                                : theme.textTheme.bodyMedium)
                                            ?.copyWith(
                                              color: ink,
                                              fontWeight: started
                                                  ? FontWeight.w800
                                                  : FontWeight.w500,
                                            ),
                                  ),
                                  if (started && surah != null)
                                    Text(
                                      surah.nameArabic,
                                      key: const ValueKey('continue-arabic'),
                                      textDirection: TextDirection.rtl,
                                      locale: QuranTypography.locale,
                                      style: TextStyle(
                                        fontFamily: QuranTypography.fontOf(
                                          context,
                                        ).family,
                                        fontSize: 21,
                                        height: 1.6,
                                        color: QuranColors.heroGold,
                                      ),
                                    ),
                                ],
                              ),
                              if (detail != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  detail,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: ink.withValues(alpha: 0.75),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: colors.heroEnd,
                        textStyle: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => context.push(location),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Shrinks (with an ellipsis) only when very large
                          // text leaves no room beside the arrow.
                          Flexible(
                            child: Text(
                              started ? l10n.resumeReading : l10n.startReading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How far through the reader is, as a gold ring with the percentage; a book
/// when nothing has been read yet.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const ink = QuranColors.heroInk;
    final value = this.value;
    return SizedBox.square(
      dimension: 60,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value ?? 0,
            strokeWidth: 5,
            strokeCap: StrokeCap.round,
            color: QuranColors.heroGold,
            backgroundColor: ink.withValues(alpha: 0.18),
            semanticsLabel: value == null
                ? null
                : l10n.progressRead((value * 100).round()),
          ),
          Center(
            child: value == null
                ? const Icon(Icons.auto_stories, color: ink, size: 24)
                : FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        '${(value * 100).round()}%',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
