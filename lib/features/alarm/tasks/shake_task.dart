import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../domain/alarm/wake_tasks.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/theme/app_theme.dart';
import 'phrase_task.dart';
import 'task_layout.dart';

/// The phone's movement (m/s² on each axis). Overridden in tests.
final accelerometerProvider =
    Provider<Stream<({double x, double y, double z})> Function()>(
      (ref) =>
          () => accelerometerEventStream(
            samplingPeriod: SensorInterval.gameInterval,
          ).map((e) => (x: e.x, y: e.y, z: e.z)),
    );

/// Shake the phone enough times. A phone that cannot feel it gets the
/// phrases instead.
class ShakeTask extends ConsumerStatefulWidget {
  const ShakeTask({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<ShakeTask> createState() => _ShakeTaskState();
}

class _ShakeTaskState extends ConsumerState<ShakeTask> {
  final _counter = ShakeCounter();
  StreamSubscription<Object?>? _readings;
  Timer? _silence;
  bool _unavailable = false;

  @override
  void initState() {
    super.initState();
    // Even a phone lying still sends readings all the time.
    _silence = Timer(const Duration(seconds: 3), _giveUp);
    _readings = ref.read(accelerometerProvider)().listen((r) {
      _silence?.cancel();
      if (!_counter.add(r.x, r.y, r.z, DateTime.now())) return;
      HapticFeedback.lightImpact();
      setState(() {});
      if (_counter.isDone) {
        _readings?.cancel();
        widget.onDone();
      }
    }, onError: (Object _) => _giveUp());
  }

  void _giveUp() {
    _readings?.cancel();
    if (mounted) setState(() => _unavailable = true);
  }

  @override
  void dispose() {
    _silence?.cancel();
    _readings?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_unavailable) return PhraseTask(onDone: widget.onDone);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TaskLayout(
      icon: Icons.vibration,
      title: l10n.alarmShakePrompt,
      child: Center(
        child: SizedBox.square(
          dimension: 240,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: _counter.count / _counter.target),
                duration: const Duration(milliseconds: 200),
                builder: (_, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: QuranColors.heroGold,
                  backgroundColor: QuranColors.heroGold.withValues(alpha: 0.2),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tips from side to side with each shake.
                  AnimatedRotation(
                    turns: _counter.count.isEven ? -0.04 : 0.04,
                    duration: const Duration(milliseconds: 150),
                    child: const Icon(
                      Icons.smartphone,
                      size: 76,
                      color: QuranColors.heroInk,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_counter.count} / ${_counter.target}',
                    key: const ValueKey('shake-count'),
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: QuranColors.heroInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
