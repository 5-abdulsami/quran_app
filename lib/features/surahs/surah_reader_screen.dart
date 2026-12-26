import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/bookmark.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../reader/reader_providers.dart';
import '../reader/reader_scaffold.dart';
import '../reader/swipe_between.dart';

/// Reads one surah from start to finish (mirrors the web's /quran/[surah]).
class SurahReaderScreen extends ConsumerWidget {
  const SurahReaderScreen({required this.surah, this.initialAyah, super.key});

  final int surah;

  /// Open at this ayah and highlight it; otherwise resume where the reader
  /// stopped in this surah.
  final int? initialAyah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value;
    // Surah n is at index n - 1.
    final current = surahs?.elementAtOrNull(surah - 1);
    ReaderNeighbour? neighbour(int number) =>
        switch (number < 1 ? null : surahs?.elementAtOrNull(number - 1)) {
          final other? => (
            label: other.nameSimple,
            open: () => context.pushReplacement(AppRoutes.surah(number)),
          ),
          null => null,
        };

    return ReaderScaffold(
      title: current?.nameSimple ?? '',
      content: ref.watch(surahContentProvider(surah)),
      mode: ReadingMode.surah,
      ref: surah,
      initialVerseKey: initialAyah == null ? null : '$surah:$initialAyah',
      subtitleFor: (item) => item == null
          ? current == null
                ? null
                : l10n.versesCount(current.ayahCount)
          : [
              item.ayah.verseKey,
              l10n.juzNumber(item.ayah.juz),
              l10n.pageNumber(item.ayah.page),
            ].join(' · '),
      menuActions: [
        // The mushaf, at the page of the verse on screen.
        ReaderMenuAction(l10n.mushafView, (item) {
          context.pushReplacement(
            AppRoutes.mushaf(page: item?.ayah.page ?? current?.pageStart ?? 1),
          );
        }),
        // Switch to the juz reader at the verse currently on screen.
        ReaderMenuAction(l10n.readByJuz, (item) {
          if (item == null) return;
          context.pushReplacement(
            AppRoutes.juz(item.ayah.juz, verseKey: item.ayah.verseKey),
          );
        }),
      ],
      previous: neighbour(surah - 1),
      next: neighbour(surah + 1),
    );
  }
}
