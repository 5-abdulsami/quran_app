import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../../ui/widgets/readable_width.dart';
import '../bookmarks/bookmark_providers.dart';
import '../bookmarks/bookmark_tile.dart';
import '../daily/daily_reminder_card.dart';
import '../khatam/khatam_card.dart';
import '../settings/settings_controller.dart';
import '../stats/stats_screen.dart';
import 'continue_reading_card.dart';
import 'friday_kahf_card.dart';
import 'go_to_field.dart';
import 'quick_access.dart';

/// Continue reading, go to any verse, shortcuts, the Ayah / Hadith of the
/// Day and recent bookmarks: the things used most come first.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    final recent = ref.watch(bookmarkedVersesProvider).value ?? const [];
    final showDailyCard = ref.watch(
      settingsControllerProvider.select((s) => s.showDailyCard),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The app's mark, in the theme's primary colour.
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: 28,
                child: CustomPaint(
                  painter: MihrabMarkPainter(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(child: Text(l10n.appTitle)),
          ],
        ),
        actions: const [SettingsAction()],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: readableChildren([
          ContinueReadingCard(surahs: surahs),
          // Fridays only.
          const FridayKahfCard(),
          const SizedBox(height: 16),
          const GoToField(),
          const SizedBox(height: 24),
          _SectionTitle(l10n.quickAccess),
          QuickAccess(surahs: surahs),
          const SizedBox(height: 24),
          const DailyReminderCard(),
          // The card can be turned off in Settings: no gap is left for it.
          if (showDailyCard) const SizedBox(height: 24),
          const KhatamCard(),
          // Once there is reading to show.
          const ReadingStatsCard(),
          if (recent.isNotEmpty && surahs.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _SectionTitle(l10n.recentBookmarks)),
                TextButton(
                  onPressed: () => context.go(AppRoutes.bookmarks),
                  child: Text(l10n.seeAll),
                ),
              ],
            ),
            Card(
              child: Column(
                children: [
                  for (final (i, (:bookmark, :ayah))
                      in recent.take(3).indexed) ...[
                    if (i > 0) const Divider(indent: 16, endIndent: 16),
                    BookmarkTile(
                      bookmark: bookmark,
                      ayah: ayah,
                      surah: surahs[ayah.surahNumber - 1],
                      onTap: () => context.push(
                        AppRoutes.surah(
                          ayah.surahNumber,
                          ayah: ayah.ayahNumber,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 10),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
