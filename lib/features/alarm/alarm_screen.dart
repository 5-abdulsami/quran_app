import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/alarm/alarm_platform.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/system_ui.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/readable_width.dart';
import '../reminder/daily_reminders.dart';
import 'alarm_form.dart';
import 'alarm_labels.dart';
import 'alarm_providers.dart';

/// The Fajr alarm, all on one screen: whether it is on and when it rings,
/// and below, everything about it. Changes are kept as they are made.
class AlarmScreen extends ConsumerStatefulWidget {
  const AlarmScreen({super.key});

  @override
  ConsumerState<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends ConsumerState<AlarmScreen> {
  // Back from the system settings: something may be allowed now.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(alarmNeedsProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Switches the alarm on, and asks for what it needs.
  Future<void> _switchOn() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ring = await ref.read(alarmProvider.notifier).switchOn();
    messenger.showToast(l10n.ringsIn(ring, ref.read(clockProvider)()));
    await ref.read(reminderSchedulerProvider).requestPermission();
    if (!mounted) return;
    ref
      ..invalidate(alarmNeedsProvider)
      ..invalidate(notificationsAllowedProvider);
    await _askForExactAlarms();
  }

  /// Without this the phone does not let the alarm ring at all, so it is
  /// asked for, not only shown as a card.
  Future<void> _askForExactAlarms() async {
    final access = ref.read(alarmAccessProvider);
    final missing = await access.missing();
    if (!mounted || !missing.contains(AlarmNeed.exactAlarms)) return;
    final allow = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          scrollable: true,
          content: Text(l10n.alarmNeedExact),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.alarmAllow),
            ),
          ],
        );
      },
    );
    if (allow ?? false) await access.openSettings(AlarmNeed.exactAlarms);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alarm = ref.watch(alarmProvider);
    final notifier = ref.read(alarmProvider.notifier);
    final on = alarm.isOn(ref.watch(clockProvider)());
    final needs = on
        ? ref.watch(alarmNeedsProvider).value ?? const <AlarmNeed>[]
        : const <AlarmNeed>[];
    final notSet = ref.watch(alarmSyncProvider).hasError;
    final cards = [
      _AlarmCard(
        onSwitched: (turnOn) => turnOn ? _switchOn() : notifier.switchOff(),
      ),
      if (notSet)
        _NoticeCard(
          text: l10n.alarmNotSet,
          action: l10n.tryAgain,
          onAction: () => ref.invalidate(alarmSyncProvider),
        ),
      for (final need in needs) _NeedCard(need),
      AlarmTimeCard(alarm: alarm, onChanged: notifier.change),
      AlarmRepeatCard(alarm: alarm, onChanged: notifier.change),
      AlarmTaskCard(alarm: alarm, onChanged: notifier.change),
      AlarmSoundCard(alarm: alarm, onChanged: notifier.change),
      AlarmSnoozeCard(alarm: alarm, onChanged: notifier.change),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fajrAlarm)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24,
        ).withSafeBottom(context),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => ReadableWidth(child: cards[i]),
      ),
      // Until it is on, the one thing left to do is always in reach.
      bottomNavigationBar: on
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              // The column keeps it to the button's own height.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReadableWidth(
                    child: FilledButton.icon(
                      key: const ValueKey('alarm-turn-on'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _switchOn,
                      icon: const Icon(Icons.alarm_on),
                      label: Text(l10n.alarmTurnOn),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// When the alarm rings, how long that is from now, and its switch, on the
/// app's green card.
class _AlarmCard extends ConsumerStatefulWidget {
  const _AlarmCard({required this.onSwitched});

  final ValueChanged<bool> onSwitched;

  @override
  ConsumerState<_AlarmCard> createState() => _AlarmCardState();
}

class _AlarmCardState extends ConsumerState<_AlarmCard> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    // The time left goes down while the screen is open.
    _tick = Timer.periodic(const Duration(seconds: 10), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.quranColors;
    final now = ref.watch(clockProvider)();
    final alarm = ref.watch(alarmProvider);
    final ring = alarm.nextRing(now, ref.watch(fajrTableProvider));
    final on = alarm.isOn(now);
    final time = formatMinutes(context, ring.hour * 60 + ring.minute);
    final ink = QuranColors.heroInk.withValues(alpha: on ? 1 : 0.65);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [colors.heroStart, colors.heroEnd],
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      time,
                      key: const ValueKey('alarm-rings-at'),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    on ? l10n.ringsIn(ring, now) : l10n.alarmOff,
                    style: theme.textTheme.bodyLarge?.copyWith(color: ink),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            MergeSemantics(
              child: Semantics(
                label: l10n.fajrAlarm,
                child: Switch(
                  key: const ValueKey('alarm-switch'),
                  value: on,
                  activeThumbColor: colors.heroEnd,
                  activeTrackColor: QuranColors.heroGold,
                  onChanged: widget.onSwitched,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Something the phone must allow, and the way there.
class _NeedCard extends ConsumerWidget {
  const _NeedCard(this.need);

  final AlarmNeed need;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void open() => ref.read(alarmAccessProvider).openSettings(need);
    if (need != AlarmNeed.lockScreen) {
      return _NoticeCard(
        key: ValueKey('alarm-need-${need.name}'),
        text: l10n.alarmNeed(need),
        action: need == AlarmNeed.volume
            ? l10n.qiblaOpenSettings
            : l10n.alarmAllow,
        onAction: open,
      );
    }
    // The app cannot see this switch: the reader says when it is done.
    return _NoticeCard(
      key: ValueKey('alarm-need-${need.name}'),
      text: l10n.alarmNeed(need),
      action: l10n.qiblaOpenSettings,
      onAction: open,
      secondAction: l10n.alarmDone,
      onSecondAction: () async {
        await ref.read(alarmRepositoryProvider).setLockScreenTipDone();
        ref.invalidate(alarmNeedsProvider);
      },
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.text,
    required this.action,
    required this.onAction,
    this.secondAction,
    this.onSecondAction,
    super.key,
  });

  final String text;
  final String action;
  final VoidCallback onAction;
  final String? secondAction;
  final VoidCallback? onSecondAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.error),
                const SizedBox(width: 12),
                Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
              ],
            ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                if (secondAction case final label?)
                  TextButton(onPressed: onSecondAction, child: Text(label)),
                TextButton(onPressed: onAction, child: Text(action)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
