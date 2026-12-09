import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/stats/reading_log.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../../ui/widgets/readable_width.dart';
import '../daily/daily_providers.dart';
import 'reading_stats.dart';

/// The home screen's quiet summary: the streak, and the last seven days.
/// Hidden until there is something to show.
class ReadingStatsCard extends ConsumerWidget {
  const ReadingStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(readingLogProvider);
    if (log.isEmpty) return const SizedBox.shrink();
    final today = ref.watch(todayProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = log.streakOn(today);
    final week = log.week(today);
    final minutes = (week.fold(0, (a, b) => a + b) / 60).round();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Card(
        key: const ValueKey('reading-stats'),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.stats),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: streak > 0 ? scheme.primary : scheme.outline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        streak > 0 ? l10n.streakDays(streak) : l10n.noStreak,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        l10n.minutesThisWeek(minutes),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                WeekBars(seconds: week, today: today, height: 30),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Seven bars, one a day, ending today: how long was read each day.
class WeekBars extends StatelessWidget {
  const WeekBars({
    required this.seconds,
    required this.today,
    this.height = 30,
    this.labels = false,
    super.key,
  });

  /// Oldest first; today last.
  final List<int> seconds;
  final DateTime today;
  final double height;

  /// Each day's minutes above its bar, and its weekday below.
  final bool labels;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final weekdays = MaterialLocalizations.of(context).narrowWeekdays;
    final most = seconds.fold(
      ReadingLog.activeSeconds,
      (a, b) => a > b ? a : b,
    );
    final small = Theme.of(context).textTheme.labelSmall;

    return Row(
      mainAxisSize: labels ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, s) in seconds.indexed)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: labels ? 0 : 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (labels)
                  Text(s >= 60 ? l10n.minutesShort(s ~/ 60) : '', style: small),
                Container(
                  width: labels ? 22 : 7,
                  height: s == 0 ? 3 : 3 + (height - 3) * s / most,
                  decoration: BoxDecoration(
                    color: s >= ReadingLog.activeSeconds
                        ? scheme.primary
                        : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                if (labels) ...[
                  const SizedBox(height: 4),
                  Text(
                    weekdays[DateTime(
                          today.year,
                          today.month,
                          today.day - (6 - i),
                        ).weekday %
                        7],
                    style: small,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Streaks, days read, Khatams, and the last weeks at a glance.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final log = ref.watch(readingLogProvider);
    final today = ref.watch(todayProvider);
    final week = log.week(today);

    Widget tile(String label, String value, IconData icon) => Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary, size: 22),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.headlineSmall),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.yourReading)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: readableChildren([
          // Two tiles a row, each row as tall as its taller tile: the
          // tiles grow with the text size instead of clipping it.
          for (final (i, pair) in [
            [
              tile(
                l10n.currentStreak,
                l10n.khatamDays(log.streakOn(today)),
                Icons.local_fire_department,
              ),
              tile(
                l10n.bestStreak,
                l10n.khatamDays(log.bestStreak),
                Icons.emoji_events_outlined,
              ),
            ],
            [
              tile(l10n.daysRead, '${log.daysRead}', Icons.event_available),
              tile(
                l10n.khatamsCompleted,
                '${log.khatams}',
                Icons.workspace_premium_outlined,
              ),
            ],
          ].indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: pair[0]),
                  const SizedBox(width: 12),
                  Expanded(child: pair[1]),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(l10n.thisWeek, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          WeekBars(seconds: week, today: today, height: 90, labels: true),
          const SizedBox(height: 28),
          Text(l10n.last30Days, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 29; i >= 0; i--)
                _DayDot(
                  read: log.readOn(
                    DateTime(today.year, today.month, today.day - i),
                  ),
                  today: i == 0,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.readingStatsHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ]),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.read, required this.today});

  final bool read;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: read ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        border: today ? Border.all(color: scheme.primary, width: 2) : null,
      ),
    );
  }
}
