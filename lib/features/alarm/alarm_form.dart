import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/alarm/fajr_alarm.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../daily/daily_providers.dart';
import '../location/place_provider.dart';
import 'alarm_labels.dart';
import 'alarm_providers.dart';
import 'locate_for_fajr.dart';
import 'select_tile.dart';
import 'sound_picker.dart';
import 'tasks/task_screen.dart';

/// The parts of the alarm form, one card each. All take the alarm and hand
/// back a changed one; none knows how it is kept.
typedef AlarmChanged = ValueChanged<FajrAlarm>;

/// A titled card of the form.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

/// When it rings: at Fajr, whenever that is, or at a set time.
class AlarmTimeCard extends ConsumerWidget {
  const AlarmTimeCard({
    required this.alarm,
    required this.onChanged,
    super.key,
  });

  final FajrAlarm alarm;
  final AlarmChanged onChanged;

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref, {
    required bool atFajr,
  }) async {
    final fajr = ref.read(fajrTableProvider);
    if (!atFajr) {
      // The wheel starts from Fajr.
      final minutes = alarm.minutesOn(ref.read(clockProvider)(), fajr);
      return onChanged(alarm.copyWith(atFajr: false, minutes: minutes));
    }
    if (fajr == null) {
      if (!await locateForFajr(context, ref)) return;
    } else {
      // The reader may have moved; the last place does until that is known.
      ref.read(placeProvider.notifier).locate().ignore();
    }
    onChanged(alarm.copyWith(atFajr: true));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              key: const ValueKey('alarm-when'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.schedule),
                  label: Text(l10n.alarmSetTime),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.wb_twilight_outlined),
                  label: Text(l10n.alarmAtFajr),
                ),
              ],
              selected: {alarm.atFajr},
              onSelectionChanged: (s) =>
                  _choose(context, ref, atFajr: s.single),
            ),
            const SizedBox(height: 12),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: alarm.atFajr
                  ? const _FajrTime()
                  : _TimeWheel(
                      minutes: alarm.minutes,
                      onChanged: (minutes) =>
                          onChanged(alarm.copyWith(minutes: minutes)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// When Fajr next is.
class _FajrTime extends ConsumerWidget {
  const _FajrTime();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final fajr = ref.watch(fajrTableProvider);
    final today = ref.watch(todayProvider);
    final now = ref.watch(clockProvider)();
    final passed = fajr != null && now.hour * 60 + now.minute >= fajr.on(today);
    final day = DateTime(today.year, today.month, today.day + (passed ? 1 : 0));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          if (fajr != null)
            Text(
              '${passed ? l10n.fajrTomorrow : l10n.fajrToday} · '
              '${formatMinutes(context, fajr.on(day))}',
              key: const ValueKey('fajr-time'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 4),
          Text(l10n.alarmAtFajrHint, textAlign: TextAlign.center, style: muted),
        ],
      ),
    );
  }
}

/// The look of both wheels, in the app's own colours and font.
class _WheelTheme extends StatelessWidget {
  const _WheelTheme({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.headlineSmall?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    return SizedBox(
      height: height,
      child: CupertinoTheme(
        data: CupertinoThemeData(
          brightness: theme.brightness,
          primaryColor: theme.colorScheme.primary,
          textTheme: CupertinoTextThemeData(
            dateTimePickerTextStyle: style,
            pickerTextStyle: style,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _TimeWheel extends StatelessWidget {
  const _TimeWheel({required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => _WheelTheme(
    height: 160,
    child: CupertinoDatePicker(
      key: const ValueKey('alarm-time'),
      mode: CupertinoDatePickerMode.time,
      use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      // Once it comes to rest: every change sets the phone's alarm again.
      changeReportingBehavior: ChangeReportingBehavior.onScrollEnd,
      initialDateTime: DateTime(2024, 1, 1, minutes ~/ 60, minutes % 60),
      onDateTimeChanged: (time) => onChanged(time.hour * 60 + time.minute),
    ),
  );
}

/// The weekdays it rings on, in one row.
class AlarmRepeatCard extends StatelessWidget {
  const AlarmRepeatCard({
    required this.alarm,
    required this.onChanged,
    super.key,
  });

  final FajrAlarm alarm;
  final AlarmChanged onChanged;

  void _toggle(int day) {
    final days = {...alarm.days};
    if (!days.remove(day)) days.add(day);
    onChanged(alarm.copyWith(days: days));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _FormCard(
      title: l10n.alarmRepeat,
      // Every day and once are named; other days show in the row itself.
      trailing: switch (alarm.days.length) {
        0 || 7 => Text(
          l10n.repeat(alarm.days),
          key: const ValueKey('alarm-repeat'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        _ => null,
      },
      child: Row(
        spacing: 5,
        children: [
          for (final day in FajrAlarm.everyDay)
            Expanded(
              child: SelectTile(
                key: ValueKey('alarm-day-$day'),
                selected: alarm.days.contains(day),
                onTap: () => _toggle(day),
                label: l10n.weekday(day),
                semanticsLabel: l10n.weekdayName(day),
                radius: 12,
              ),
            ),
        ],
      ),
    );
  }
}

/// How it is turned off: the ways side by side, what the chosen one asks
/// for, and a way to try it.
class AlarmTaskCard extends StatelessWidget {
  const AlarmTaskCard({
    required this.alarm,
    required this.onChanged,
    super.key,
  });

  final FajrAlarm alarm;
  final AlarmChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _FormCard(
      title: l10n.alarmTask,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 10,
            children: [
              for (final task in WakeTask.values)
                Expanded(
                  child: SelectTile(
                    key: ValueKey('task-${task.name}'),
                    selected: alarm.task == task,
                    onTap: () => onChanged(alarm.copyWith(task: task)),
                    label: l10n.wakeTask(task),
                    icon: wakeTaskIcon(task),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.wakeTaskHint(alarm.task),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                key: const ValueKey('alarm-task-try'),
                onPressed: () => _try(context, alarm.task),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.alarmTaskTry),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _try(BuildContext context, WakeTask task) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (context) => TaskScreen(
            task: task,
            title: AppLocalizations.of(context).alarmTaskTry,
            onDone: () => Navigator.of(context).pop(),
            onBack: () => Navigator.of(context).pop(),
          ),
        ),
      );
}

/// Its sound; the choices, and hearing them, are in a sheet.
class AlarmSoundCard extends StatelessWidget {
  const AlarmSoundCard({
    required this.alarm,
    required this.onChanged,
    super.key,
  });

  final FajrAlarm alarm;
  final AlarmChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const ValueKey('alarm-sound'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: const Icon(Icons.music_note_outlined),
        title: Text(l10n.alarmSound),
        subtitle: Text(l10n.sound(alarm.sound)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showSoundPicker(
          context,
          selected: alarm.sound,
          onSelected: (sound) => onChanged(alarm.copyWith(sound: sound)),
        ),
      ),
    );
  }
}

/// Whether it can be snoozed, and for how long.
class AlarmSnoozeCard extends StatelessWidget {
  const AlarmSnoozeCard({
    required this.alarm,
    required this.onChanged,
    super.key,
  });

  final FajrAlarm alarm;
  final AlarmChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            key: const ValueKey('alarm-snooze'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            secondary: const Icon(Icons.snooze),
            title: Text(l10n.alarmSnooze),
            value: alarm.snooze,
            onChanged: (on) => onChanged(alarm.copyWith(snooze: on)),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: alarm.snooze
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: _SnoozeWheel(
                      minutes: alarm.snoozeMinutes,
                      onChanged: (minutes) =>
                          onChanged(alarm.copyWith(snoozeMinutes: minutes)),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _SnoozeWheel extends StatefulWidget {
  const _SnoozeWheel({required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  State<_SnoozeWheel> createState() => _SnoozeWheelState();
}

class _SnoozeWheelState extends State<_SnoozeWheel> {
  static const _choices = FajrAlarm.snoozeChoices;

  late final _controller = FixedExtentScrollController(
    initialItem: _choices.indexOf(widget.minutes).clamp(0, _choices.length - 1),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.alarmSnoozeFor,
      child: _WheelTheme(
        height: 120,
        child: CupertinoPicker(
          key: const ValueKey('alarm-snooze-minutes'),
          scrollController: _controller,
          itemExtent: 38,
          changeReportingBehavior: ChangeReportingBehavior.onScrollEnd,
          onSelectedItemChanged: (i) => widget.onChanged(_choices[i]),
          children: [
            for (final minutes in _choices)
              Center(child: Text(l10n.minutesShort(minutes))),
          ],
        ),
      ),
    );
  }
}
