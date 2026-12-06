import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/keyboard.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/time_ago.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../../ui/widgets/readable_width.dart';
import '../bookmarks/bookmark_providers.dart';
import '../bookmarks/bookmark_tile.dart';
import '../daily/daily_reminder_card.dart';
import '../juz/juz_index_screen.dart';
import '../khatam/khatam_card.dart';
import '../settings/settings_controller.dart';
import '../stats/stats_screen.dart';
import 'friday_kahf_card.dart';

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
          _ContinueReadingCard(surahs: surahs),
          // Fridays only.
          const FridayKahfCard(),
          const SizedBox(height: 16),
          const _GoToVerseField(),
          const SizedBox(height: 24),
          _SectionTitle(l10n.quickAccess),
          _Shortcuts(surahs: surahs),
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
                  for (final (:bookmark, :ayah) in recent.take(3))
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
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Resumes the exact ayah last read, in surah, juz or mushaf mode, with how
/// long ago and how far through it was.
class _ContinueReadingCard extends ConsumerWidget {
  const _ContinueReadingCard({required this.surahs});

  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final position = ref.watch(mostRecentPositionProvider).value;
    final juzs = ref.watch(juzsProvider).value ?? const <Juz>[];
    final now = ref.watch(clockProvider)();
    final verse = position == null ? null : parseVerseKey(position.verseKey);
    final surah = verse == null
        ? null
        : surahs.elementAtOrNull(verse.surah - 1);

    String subtitle;
    String location;
    double? progress;
    if (position != null && verse != null && surah != null) {
      final where = '${surah.nameSimple} · ${position.verseKey}';
      final ago = timeAgo(l10n, position.updatedAt, now);
      (subtitle, location, progress) = switch (position.mode) {
        ReadingMode.surah => (
          '$where · $ago',
          AppRoutes.surah(verse.surah, ayah: verse.ayah),
          verse.ayah / surah.ayahCount,
        ),
        ReadingMode.juz => (
          '${l10n.juzNumber(position.ref)} · $where · $ago',
          AppRoutes.juz(position.ref, verseKey: position.verseKey),
          switch (juzs.elementAtOrNull(position.ref - 1)) {
            final juz? => juzProgress(juz, position.verseKey),
            null => null,
          },
        ),
        ReadingMode.page => (
          '${l10n.mushaf} · ${l10n.pageNumber(position.ref)} · $where · $ago',
          AppRoutes.mushaf(page: position.ref, verseKey: position.verseKey),
          position.ref / mushafPageCount,
        ),
      };
    } else {
      // Nothing read yet: the card starts at the beginning of the mushaf.
      subtitle = l10n.continueReadingEmpty;
      location = AppRoutes.surah(1);
    }

    return Card(
      key: const ValueKey('continue-reading'),
      color: scheme.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(location),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
          child: Row(
            children: [
              Icon(Icons.auto_stories, color: scheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.continueReading,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 10),
                      Semantics(
                        label: l10n.progressRead(
                          (progress.clamp(0, 1) * 100).round(),
                        ),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0, 1),
                          minHeight: 4,
                          color: scheme.primary,
                          backgroundColor: scheme.surface.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: scheme.onPrimaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

/// Accepts anything the reference parser does ("2:255", "Yaseen",
/// "juz 30"), and hadith references ("bukhari 733", "muslim 812").
class _GoToVerseField extends ConsumerStatefulWidget {
  const _GoToVerseField();

  @override
  ConsumerState<_GoToVerseField> createState() => _GoToVerseFieldState();
}

class _GoToVerseFieldState extends ConsumerState<_GoToVerseField> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(String text) async {
    if (text.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context);
    // "bukhari 733", "muslim 812": a hadith. A bare number stays a surah.
    if (parseHadithReference(text) case (
      collection: final collection?,
      :final number,
    )) {
      final name = l10n.hadithCollection(collection);
      final store = ref.read(hadithStoreProvider);
      final entry = store.installed.contains(collection)
          ? store.find(collection, number)
          : null;
      setState(
        () => _error = entry != null
            ? null
            : store.installed.contains(collection)
            ? l10n.hadithNotFound(name)
            : l10n.hadithNotDownloaded(name),
      );
      if (entry == null) return;
      _controller.clear();
      await context.push(AppRoutes.hadithEntry(collection, entry.number));
      return;
    }
    final names = await ref.read(surahNameIndexProvider.future);
    final target = parseNavigationTarget(text, names: names);
    if (!mounted) return;
    if (target == null) {
      setState(() => _error = AppLocalizations.of(context).invalidReference);
      return;
    }
    setState(() => _error = null);
    _controller.clear();
    await context.push(AppRoutes.forTarget(target));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      onTapOutside: dismissKeyboard,
      key: const ValueKey('go-to-verse'),
      controller: _controller,
      textInputAction: TextInputAction.go,
      onSubmitted: _submit,
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
      },
      decoration: InputDecoration(
        labelText: l10n.goToVerseOrHadith,
        hintText: l10n.goToVerseOrHadithHint,
        errorText: _error,
        prefixIcon: const Icon(Icons.near_me_outlined),
        suffixIcon: IconButton(
          tooltip: l10n.goTo,
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => _submit(_controller.text),
        ),
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.surahs});

  final List<Surah> surahs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String name(int n) => surahs.elementAtOrNull(n - 1)?.nameSimple ?? '$n';

    final shortcuts = <(String, String)>[
      (name(18), AppRoutes.surah(18)),
      (name(36), AppRoutes.surah(36)),
      (name(67), AppRoutes.surah(67)),
      (name(56), AppRoutes.surah(56)),
      ('${l10n.ayatAlKursi} · 2:255', AppRoutes.surah(2, ayah: 255)),
      ('2:285–286', AppRoutes.surah(2, ayah: 285)),
      (l10n.juzNumber(30), AppRoutes.juz(30)),
      (l10n.mushaf, AppRoutes.mushaf()),
    ];

    // One row that scrolls sideways, so the shortcuts never push the rest
    // of the home screen down.
    return SingleChildScrollView(
      key: const ValueKey('quick-access'),
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final (i, (label, location)) in shortcuts.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            ActionChip(
              label: Text(label),
              onPressed: () => context.push(location),
            ),
          ],
        ],
      ),
    );
  }
}
