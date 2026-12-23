import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/alarm/fajr_alarm.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/widgets/hero_backdrop.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../daily/daily_providers.dart';
import 'alarm_labels.dart';
import 'alarm_providers.dart';
import 'tasks/task_screen.dart';

/// The alarm ringing, over the lock screen: the time, snooze, and turning it
/// off, which opens the task. Leaves by itself when the ringing ends.
class RingScreen extends ConsumerStatefulWidget {
  const RingScreen({super.key});

  @override
  ConsumerState<RingScreen> createState() => _RingScreenState();
}

class _RingScreenState extends ConsumerState<RingScreen> {
  bool _turningOff = false;

  /// The alarm as it was when the screen opened.
  late final FajrAlarm _alarm;

  @override
  void initState() {
    super.initState();
    _alarm = ref.read(alarmProvider);
    if (ref.read(ringingAlarmProvider) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _leave());
    }
  }

  void _leave() {
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(ringingAlarmProvider, (_, ringing) {
      if (ringing == null) _leave();
    });
    final ringing = ref.read(ringingAlarmProvider.notifier);
    final l10n = AppLocalizations.of(context);
    return PopScope(
      // Back closes the task, never the alarm.
      canPop: false,
      onPopInvokedWithResult: (_, _) => setState(() => _turningOff = false),
      child: _turningOff
          ? TaskScreen(
              task: _alarm.task,
              title: l10n.alarmTurnOff,
              onDone: ringing.turnOff,
              onBack: () => setState(() => _turningOff = false),
            )
          : _RingingFace(
              alarm: _alarm,
              onTurnOff: () => setState(() => _turningOff = true),
              onSnooze: ringing.snooze,
            ),
    );
  }
}

class _RingingFace extends ConsumerWidget {
  const _RingingFace({
    required this.alarm,
    required this.onTurnOff,
    required this.onSnooze,
  });

  final FajrAlarm alarm;
  final VoidCallback onTurnOff;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.quranColors;
    const ink = QuranColors.heroInk;
    final hijri = ref.watch(dailyDateProvider.select((d) => d.hijri));

    return Scaffold(
      body: HeroBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const ExcludeSemantics(
                            child: SizedBox.square(
                              dimension: 96,
                              child: CustomPaint(
                                painter: MihrabMarkPainter(
                                  color: QuranColors.heroGold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const _Clock(),
                          Text(
                            l10n.hijri(hijri),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: ink.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 28),
                          // From the Fajr adhan: "Prayer is better than
                          // sleep".
                          const Text(
                            'الصلاة خير من النوم',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            locale: QuranTypography.locale,
                            style: TextStyle(
                              fontFamily: 'ScheherazadeNew',
                              fontSize: 32,
                              height: 1.8,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (alarm.snooze) ...[
                  OutlinedButton.icon(
                    key: const ValueKey('ring-snooze'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ink,
                      side: BorderSide(color: ink.withValues(alpha: 0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: onSnooze,
                    icon: const Icon(Icons.snooze),
                    label: Text(l10n.alarmSnoozeButton(alarm.snoozeMinutes)),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton.icon(
                  key: const ValueKey('ring-turn-off'),
                  style: FilledButton.styleFrom(
                    backgroundColor: ink,
                    foregroundColor: colors.heroEnd,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: onTurnOff,
                  icon: Icon(wakeTaskIcon(alarm.task)),
                  label: Text(l10n.alarmTurnOff),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The time, large.
class _Clock extends ConsumerStatefulWidget {
  const _Clock();

  @override
  ConsumerState<_Clock> createState() => _ClockState();
}

class _ClockState extends ConsumerState<_Clock> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    return FittedBox(
      child: Text(
        formatMinutes(context, now.hour * 60 + now.minute),
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
          color: QuranColors.heroInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
