import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/hadith.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../../ui/theme/quran_typography.dart';
import '../alarm/alarm_providers.dart';
import '../hadith/hadith_providers.dart';

class QuickAccess extends ConsumerWidget {
  const QuickAccess({required this.surahs, super.key});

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
            arabic: arabic(55),
            label: name(55),
            location: () => AppRoutes.surah(55),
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
            arabic: 'أسماء الله',
            label: l10n.namesShort,
            location: () => AppRoutes.names,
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
        // The tools: the Fajr alarm, Qibla and the Islamic calendar.
        Row(
          spacing: 10,
          children: [
            for (final (key, icon, label, route) in [
              if (ref.watch(alarmSupportedProvider))
                ('alarm', Icons.alarm, l10n.fajrAlarm, AppRoutes.alarm),
              ('qibla', Icons.explore_outlined, l10n.qibla, AppRoutes.qibla),
              (
                'calendar',
                Icons.calendar_month_outlined,
                l10n.calendar,
                AppRoutes.calendar,
              ),
            ])
              Expanded(
                child: _ToolTile(
                  key: ValueKey('tool-$key'),
                  icon: icon,
                  label: label,
                  onTap: () => context.push(route),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A tool on the home screen: an icon in a tinted circle, over its name.
class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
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
          padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
          child: Column(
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
              const SizedBox(height: 6),
              // Shrinks a little rather than cut a longer name short.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
