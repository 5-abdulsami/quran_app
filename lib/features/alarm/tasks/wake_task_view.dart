import 'package:flutter/widgets.dart';

import '../../../domain/alarm/fajr_alarm.dart';
import 'ayah_task.dart';
import 'phrase_task.dart';
import 'shake_task.dart';

/// The task that turns the alarm off. Calls [onDone] once, when it is done.
///
/// A new task is a new [WakeTask], its widget here, and its name in
/// alarm_labels.dart. One that cannot run on this phone must fall back to
/// [PhraseTask]: the alarm has to be possible to turn off.
class WakeTaskView extends StatelessWidget {
  const WakeTaskView({required this.task, required this.onDone, super.key});

  final WakeTask task;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => switch (task) {
    WakeTask.phrase => PhraseTask(onDone: onDone),
    WakeTask.shake => ShakeTask(onDone: onDone),
    WakeTask.ayah => AyahTask(onDone: onDone),
  };
}
