import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/hadith.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/keyboard.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/time_ago.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../../ui/widgets/readable_width.dart';
import '../bookmarks/bookmark_providers.dart';
import '../bookmarks/bookmark_tile.dart';
import '../daily/daily_providers.dart';
import '../daily/daily_reminder_card.dart';
import '../hadith/hadith_providers.dart';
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

/// Resumes the exact ayah last read, in surah, juz or mushaf mode, with how
/// long ago and how far through it was.
class _ContinueReadingCard extends ConsumerWidget {
  const _ContinueReadingCard({required this.surahs});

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
                          Text(
                            started ? l10n.resumeReading : l10n.startReading,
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

  /// Numbers only ("2:300", "115"): a reference that does not exist, not a
  /// question.
  static final _looksLikeReference = RegExp(r'^[\s\d:.\-–۰-۹٠-٩]+$');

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
      _leave();
      await context.push(AppRoutes.hadithEntry(collection, entry.number));
      return;
    }
    final names = await ref.read(surahNameIndexProvider.future);
    final target = parseNavigationTarget(text, names: names);
    if (!mounted) return;
    if (target == null && _looksLikeReference.hasMatch(text)) {
      setState(() => _error = l10n.invalidReference);
      return;
    }
    if (target == null) {
      // Not a reference: a question, answered by smart search.
      setState(() => _error = null);
      _leave();
      await context.push(AppRoutes.ask(text.trim()));
      return;
    }
    setState(() => _error = null);
    _leave();
    await context.push(AppRoutes.forTarget(target));
  }

  /// Clears the field and lets go of focus before another page opens, so
  /// coming back does not refocus it and bring the keyboard up.
  void _leave() {
    _controller.clear();
    FocusManager.instance.primaryFocus?.unfocus();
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
        prefixIcon: const Icon(Icons.auto_awesome_outlined),
        suffixIcon: IconButton(
          tooltip: l10n.goTo,
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => _submit(_controller.text),
        ),
      ),
    );
  }
}

class _Shortcuts extends ConsumerWidget {
  const _Shortcuts({required this.surahs});

  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // A collection once downloaded, else the Hadith tab, to download it.
    String hadith(HadithCollection c) =>
        ref.read(installedHadithProvider).contains(c)
        ? AppRoutes.hadithCollection(c)
        : AppRoutes.hadith;
    Surah? surah(int n) => surahs.elementAtOrNull(n - 1);
    String name(int n) => surah(n)?.nameSimple ?? '$n';
    String arabic(int n) => surah(n)?.nameArabic ?? '';

    final shortcuts =
        <({String arabic, String label, String Function() location})>[
          (
            arabic: arabic(18),
            label: name(18),
            location: () => AppRoutes.surah(18),
          ),
          (
            arabic: arabic(36),
            label: name(36),
            location: () => AppRoutes.surah(36),
          ),
          (
            arabic: arabic(67),
            label: name(67),
            location: () => AppRoutes.surah(67),
          ),
          (
            arabic: arabic(56),
            label: name(56),
            location: () => AppRoutes.surah(56),
          ),
          (
            arabic: 'آية الكرسي',
            label: l10n.ayatAlKursi,
            location: () => AppRoutes.surah(2, ayah: 255),
          ),
          (
            arabic: 'آمن الرسول',
            label: '2:285–286',
            location: () => AppRoutes.surah(2, ayah: 285),
          ),
          (
            arabic: 'البخاري',
            label: l10n.bukhariShort,
            location: () => hadith(HadithCollection.bukhari),
          ),
          (
            arabic: 'مسلم',
            label: l10n.muslimShort,
            location: () => hadith(HadithCollection.muslim),
          ),
        ];

    return Column(
      key: const ValueKey('quick-access'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One row of shortcuts that scrolls sideways.
        SizedBox(
          height: _ShortcutTile.height(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: shortcuts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final s = shortcuts[index];
              return SizedBox(
                width: 92,
                child: _ShortcutTile(
                  arabic: s.arabic,
                  label: s.label,
                  onTap: () => context.push(s.location()),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // The tools: Qibla and the Islamic calendar.
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: _ToolTile(
                key: const ValueKey('tool-qibla'),
                icon: Icons.explore_outlined,
                title: l10n.qibla,
                subtitle: l10n.qiblaSubtitle,
                onTap: () => context.push(AppRoutes.qibla),
              ),
            ),
            Expanded(
              child: _ToolTile(
                key: const ValueKey('tool-calendar'),
                icon: Icons.calendar_month_outlined,
                title: l10n.hijriCalendar,
                subtitle: l10n.hijri(
                  ref.watch(dailyDateProvider.select((d) => d.hijri)),
                ),
                onTap: () => context.push(AppRoutes.calendar),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A tool on the home screen: an icon in a tinted circle, a name and a line
/// about it.
class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Icon(icon, size: 22, color: scheme.primary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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

/// A quick-access tile: the Arabic name over its everyday label.
class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.arabic,
    required this.label,
    required this.onTap,
  });

  final String arabic;
  final String label;
  final VoidCallback onTap;

  /// The row's height: the Arabic line and the label, grown with the
  /// system text size.
  static double height(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(19 * 1.7 + 18) + 22;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
          child: Column(
            children: [
              Text(
                arabic,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                textDirection: TextDirection.rtl,
                locale: QuranTypography.locale,
                style: TextStyle(
                  fontFamily: QuranTypography.fontOf(context).family,
                  fontSize: 19,
                  height: 1.7,
                  color: theme.colorScheme.primary,
                ),
              ),
              // Shrinks a little rather than cut a longer name short.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
