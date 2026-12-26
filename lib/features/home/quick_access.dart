import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/surah.dart';
import '../../domain/quick_access.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../../ui/theme/quran_typography.dart';
import '../alarm/alarm_providers.dart';
import '../settings/settings_controller.dart';

/// The reader's shortcuts, then the tools.
class QuickAccess extends ConsumerWidget {
  const QuickAccess({required this.surahs, super.key});

  final List<Surah> surahs;

  static const double _tileWidth = 92;
  static const double _gap = 10;

  /// What [item]'s tile says, and where it leads.
  ({String arabic, String label, String location}) _look(
    QuickAccessItem item,
    AppLocalizations l10n,
  ) => switch (item) {
    SurahShortcut(:final surah) => (
      arabic: surahs.elementAtOrNull(surah - 1)?.nameArabic ?? '',
      label: surahs.elementAtOrNull(surah - 1)?.nameSimple ?? '$surah',
      location: AppRoutes.surah(surah),
    ),
    NamesShortcut() => (
      arabic: 'أسماء الله',
      label: l10n.namesShort,
      location: AppRoutes.names,
    ),
    VerseShortcut(:final surah, :final ayah) => (
      arabic: switch (item) {
        QuickAccessItem.ayatAlKursi => 'آية الكرسي',
        QuickAccessItem.lastVersesOfBaqarah => 'آمن الرسول',
        _ => surahs.elementAtOrNull(surah - 1)?.nameArabic ?? '',
      },
      label: switch (item) {
        QuickAccessItem.ayatAlKursi => l10n.ayatAlKursi,
        QuickAccessItem.lastVersesOfBaqarah => '2:285–286',
        _ => '$surah:$ayah',
      },
      location: AppRoutes.surah(surah, ayah: ayah),
    ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(
      settingsControllerProvider.select((s) => s.quickAccess),
    );

    return Column(
      key: const ValueKey('quick-access'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One row of shortcuts that scrolls sideways; a long press picks one
        // up to move it.
        SizedBox(
          height: _ShortcutTile.height(context),
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderStart: (_) => HapticFeedback.mediumImpact(),
            // The new index counts the item as still in its old place.
            onReorder: (from, to) => ref
                .read(settingsControllerProvider.notifier)
                .moveQuickAccess(from, to > from ? to - 1 : to),
            proxyDecorator: (child, _, animation) => ScaleTransition(
              scale: Tween<double>(begin: 1, end: 1.08).animate(animation),
              child: child,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final look = _look(item, l10n);
              return ReorderableDelayedDragStartListener(
                key: ValueKey('quick-${item.id}'),
                index: index,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: _gap),
                  child: SizedBox(
                    width: _tileWidth,
                    child: _ShortcutTile(
                      arabic: look.arabic,
                      label: look.label,
                      onTap: () => context.push(look.location),
                    ),
                  ),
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
