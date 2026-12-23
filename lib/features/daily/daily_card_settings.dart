import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/daily/daily_content.dart';
import '../../domain/models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/toast.dart';
import '../reminder/daily_reminders.dart';
import '../settings/settings_controller.dart';
import 'daily_providers.dart';

/// The Settings rows for the home screen's Ayah / Hadith of the Day.
class DailyCardSettings extends ConsumerWidget {
  const DailyCardSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final enabled = settings.showDailyCard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.wb_twilight_outlined),
          title: Text(l10n.dailyCardShow),
          subtitle: Text(l10n.dailyContentHint),
          value: enabled,
          onChanged: (show) => controller.setShowDailyCard(show: show),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SegmentedButton<DailyContentMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: DailyContentMode.both,
                label: Text(l10n.dailyContentBoth),
              ),
              ButtonSegment(
                value: DailyContentMode.ayahOnly,
                label: Text(l10n.ayah),
              ),
              ButtonSegment(
                value: DailyContentMode.hadithOnly,
                label: Text(l10n.hadith),
              ),
            ],
            selected: {settings.dailyContentMode},
            onSelectionChanged: enabled
                ? (s) => controller.setDailyContentMode(s.single)
                : null,
          ),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.format_quote_outlined),
          title: Text(l10n.hadithArabicSetting),
          value: settings.showHadithArabic,
          onChanged: enabled && settings.dailyContentMode.includesHadith
              ? (show) => controller.setShowHadithArabic(show: show)
              : null,
        ),
        const HijriAdjustmentTile(),
        const _ReminderTiles(),
      ],
    );
  }
}

/// The daily notification: on or off, and when it comes. It is on once the
/// phone allows notifications; turning it on asks for that.
class _ReminderTiles extends ConsumerStatefulWidget {
  const _ReminderTiles();

  @override
  ConsumerState<_ReminderTiles> createState() => _ReminderTilesState();
}

class _ReminderTilesState extends ConsumerState<_ReminderTiles> {
  // Back from the system settings: notifications may be allowed now.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(notificationsAllowedProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (chosen, minutes) = ref.watch(
      settingsControllerProvider.select(
        (s) => (s.dailyReminder, s.reminderMinutes),
      ),
    );
    final controller = ref.read(settingsControllerProvider.notifier);
    final on =
        chosen && (ref.watch(notificationsAllowedProvider).value ?? false);
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

    Future<void> toggle(bool turnOn) async {
      if (turnOn &&
          !await ref.read(reminderSchedulerProvider).requestPermission()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showToast(l10n.notificationsBlocked);
        }
        return;
      }
      ref.invalidate(notificationsAllowedProvider);
      await controller.setDailyReminder(on: turnOn);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const ValueKey('daily-reminder'),
          secondary: const Icon(Icons.notifications_active_outlined),
          title: Text(l10n.dailyReminder),
          subtitle: Text(l10n.dailyReminderHint),
          value: on,
          onChanged: toggle,
        ),
        ListTile(
          key: const ValueKey('reminder-time'),
          enabled: on,
          leading: const Icon(Icons.schedule),
          title: Text(l10n.reminderTime),
          trailing: Text(
            time.format(context),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: on ? null : Theme.of(context).disabledColor,
            ),
          ),
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: time,
            );
            if (picked != null) {
              await controller.setReminderMinutes(
                picked.hour * 60 + picked.minute,
              );
            }
          },
        ),
      ],
    );
  }
}

/// Moves the Hijri date a day or two to match the local moon sighting,
/// previewing the resulting date.
class HijriAdjustmentTile extends ConsumerWidget {
  const HijriAdjustmentTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final adjustment = ref.watch(
      settingsControllerProvider.select((s) => s.hijriAdjustment),
    );
    final hijri = ref.watch(dailyDateProvider.select((d) => d.hijri));
    final controller = ref.read(settingsControllerProvider.notifier);
    const max = AppSettings.maxHijriAdjustment;
    final value = switch (adjustment) {
      0 => l10n.hijriAdjustmentNone,
      > 0 => '+$adjustment',
      _ => '−${-adjustment}',
    };

    return ListTile(
      leading: const Icon(Icons.nightlight_outlined),
      title: Text(l10n.hijriAdjustment),
      subtitle: Text(l10n.hijri(hijri)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.decrease,
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: adjustment > -max
                ? () => controller.setHijriAdjustment(adjustment - 1)
                : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              adjustment == 0 ? '0' : value,
              key: const ValueKey('hijri-adjustment-value'),
              textAlign: TextAlign.center,
              semanticsLabel: value,
            ),
          ),
          IconButton(
            tooltip: l10n.increase,
            icon: const Icon(Icons.add_circle_outline),
            onPressed: adjustment < max
                ? () => controller.setHijriAdjustment(adjustment + 1)
                : null,
          ),
        ],
      ),
    );
  }
}
