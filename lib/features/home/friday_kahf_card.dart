import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/models/bookmark.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../audio/recitation_controller.dart';
import '../bookmarks/bookmark_providers.dart';
import '../daily/daily_providers.dart';

/// Surah Al-Kahf.
const _kahf = 18;

/// On Fridays only: a reminder to read Surah Al-Kahf, with Read and Listen.
/// Once the reader has started it that day, Read continues where they are.
class FridayKahfCard extends ConsumerWidget {
  const FridayKahfCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    if (today.weekday != DateTime.friday) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final position = ref.watch(mostRecentPositionProvider).value;
    final surahs = ref.watch(surahsProvider).value;

    // Al-Kahf already begun today, in the surah reader.
    final verse = position == null ? null : parseVerseKey(position.verseKey);
    final started =
        position != null &&
        position.mode == ReadingMode.surah &&
        verse?.surah == _kahf &&
        DateUtils.isSameDay(position.updatedAt, today);
    final location = started
        ? AppRoutes.surah(_kahf, ayah: verse!.ayah)
        : AppRoutes.surah(_kahf);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        key: const ValueKey('friday-kahf'),
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.mosque_outlined,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.jumuahMubarak,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                started
                    ? l10n.kahfProgress(position.verseKey)
                    : l10n.fridayKahfHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('friday-kahf-read'),
                    icon: const Icon(Icons.menu_book, size: 18),
                    label: Text(started ? l10n.continueReading : l10n.readKahf),
                    onPressed: () => context.push(location),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('friday-kahf-listen'),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(l10n.listen),
                    onPressed: surahs == null
                        ? null
                        : () {
                            ref
                                .read(recitationControllerProvider.notifier)
                                .playSurah(
                                  surahs[_kahf - 1],
                                  fromAyah: started ? verse!.ayah : 1,
                                );
                            context.push(location);
                          },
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
