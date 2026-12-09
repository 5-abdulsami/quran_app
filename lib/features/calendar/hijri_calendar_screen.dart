import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar/hijri_date.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/system_ui.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/readable_width.dart';
import '../daily/daily_card_settings.dart';
import '../daily/daily_providers.dart';
import '../settings/settings_controller.dart';

/// The days of the year everyone keeps, by Hijri month and day.
String? _eventOf(AppLocalizations l10n, int month, int day) =>
    switch ((month, day)) {
      (1, 1) => l10n.eventNewYear,
      (1, 10) => l10n.eventAshura,
      (9, 1) => l10n.eventRamadan,
      (10, 1) => l10n.eventEidFitr,
      (12, 9) => l10n.eventArafah,
      (12, 10) => l10n.eventEidAdha,
      _ => null,
    };

/// A month of the Islamic calendar, with each day's Gregorian date, today
/// marked, the main days of the year noted, and the reader's moon-sighting
/// adjustment applied.
class HijriCalendarScreen extends ConsumerStatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  ConsumerState<HijriCalendarScreen> createState() =>
      _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends ConsumerState<HijriCalendarScreen> {
  /// Months from the current one.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(dailyDateProvider);
    final adjustment = ref.watch(
      settingsControllerProvider.select((s) => s.hijriAdjustment),
    );
    final first = today.hijri.addMonths(_offset);
    final length = first.daysInMonth;
    final firstGregorian = first.toGregorian(adjustmentDays: adjustment);
    final lastGregorian = HijriDate(
      first.year,
      first.month,
      length,
    ).toGregorian(adjustmentDays: adjustment);
    final material = MaterialLocalizations.of(context);
    final gregorianRange = firstGregorian.month == lastGregorian.month
        ? material.formatMonthYear(firstGregorian)
        : '${material.formatMonthYear(firstGregorian)} – '
              '${material.formatMonthYear(lastGregorian)}';

    // Columns start on the locale's first day of the week.
    final firstDay = material.firstDayOfWeekIndex; // 0 = Sunday
    final lead = (firstGregorian.weekday % 7 - firstDay + 7) % 7;
    final events = [
      for (var d = 1; d <= length; d++)
        if (_eventOf(l10n, first.month, d) case final name?) (d, name),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hijriCalendar),
        actions: [
          if (_offset != 0)
            TextButton(
              onPressed: () => setState(() => _offset = 0),
              child: Text(l10n.calendarToday),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          4,
          16,
          24,
        ).withSafeBottom(context),
        children: readableChildren([
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: l10n.previousMonth,
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _offset--),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${l10n.hijriMonth('${first.month}')} ${first.year}',
                      key: const ValueKey('calendar-month'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      gregorianRange,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: l10n.nextMonth,
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() => _offset++),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Text(
                            material.narrowWeekdays[(firstDay + i) % 7],
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var week = 0; week * 7 < lead + length; week++)
                    Row(
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: switch (week * 7 + i - lead + 1) {
                              final day when day >= 1 && day <= length =>
                                _DayCell(
                                  hijri: HijriDate(
                                    first.year,
                                    first.month,
                                    day,
                                  ),
                                  gregorian: HijriDate(
                                    first.year,
                                    first.month,
                                    day,
                                  ).toGregorian(adjustmentDays: adjustment),
                                  today: _offset == 0 && day == today.hijri.day,
                                  event:
                                      _eventOf(l10n, first.month, day) != null,
                                ),
                              _ => const SizedBox.shrink(),
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (events.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final (day, name) in events)
                    ListTile(
                      leading: Icon(
                        Icons.star_rounded,
                        color: context.quranColors.ornament,
                      ),
                      title: Text(name),
                      subtitle: Text(
                        '${l10n.hijri(HijriDate(first.year, first.month, day))}'
                        ' · ${material.formatMediumDate(HijriDate(first.year, first.month, day).toGregorian(adjustmentDays: adjustment))}',
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Card(child: HijriAdjustmentTile()),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.calendarNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// One day: the Hijri day large, the Gregorian day small beneath.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.hijri,
    required this.gregorian,
    required this.today,
    required this.event,
  });

  final HijriDate hijri;
  final DateTime gregorian;
  final bool today;
  final bool event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gold = context.quranColors.ornament;
    final ink = today ? scheme.onPrimary : scheme.onSurface;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: AspectRatio(
        aspectRatio: 0.85,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: today
                ? scheme.primary
                : event
                ? gold.withValues(alpha: 0.14)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          // The cell keeps its shape; with very large text the numbers
          // scale down to fit it.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${hijri.day}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: ink,
                    fontWeight: today || event
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
                Text(
                  '${gregorian.day}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: today
                        ? scheme.onPrimary.withValues(alpha: 0.8)
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
