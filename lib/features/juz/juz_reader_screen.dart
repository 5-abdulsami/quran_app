import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/models/bookmark.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../reader/reader_providers.dart';
import '../reader/reader_scaffold.dart';
import '../reader/swipe_between.dart';

/// Reads one juz in mushaf order across surah boundaries, with the same ayah
/// tile and actions as the surah reader.
class JuzReaderScreen extends ConsumerWidget {
  const JuzReaderScreen({required this.juz, this.initialVerseKey, super.key});

  final int juz;

  /// Open at (and highlight) this verse; otherwise resume the saved position.
  final String? initialVerseKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(juzsProvider).value?.elementAtOrNull(juz - 1);
    ReaderNeighbour? neighbour(int number) => number < 1 || number > juzCount
        ? null
        : (
            label: l10n.juzNumber(number),
            open: () => context.pushReplacement(AppRoutes.juz(number)),
          );

    return ReaderScaffold(
      title: l10n.juzNumber(juz),
      subtitleFor: (item) => [
        ?name?.nameTransliterated,
        if (item != null) '${item.surah.nameSimple} ${item.ayah.verseKey}',
      ].join(' · '),
      content: ref.watch(juzContentProvider(juz)),
      mode: ReadingMode.juz,
      ref: juz,
      initialVerseKey: initialVerseKey,
      menuActions: [
        // The mushaf, at the page of the verse on screen.
        ReaderMenuAction(l10n.mushafView, (item) {
          if (item == null) return;
          context.pushReplacement(AppRoutes.mushaf(page: item.ayah.page));
        }),
        // Switch to the surah reader at the verse currently on screen.
        ReaderMenuAction(l10n.readBySurah, (item) {
          if (item == null) return;
          context.pushReplacement(
            AppRoutes.surah(item.ayah.surahNumber, ayah: item.ayah.ayahNumber),
          );
        }),
      ],
      previous: neighbour(juz - 1),
      next: neighbour(juz + 1),
    );
  }
}
