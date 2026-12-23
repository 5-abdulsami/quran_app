import 'package:flutter/material.dart';

import '../../../domain/alarm/fajr_alarm.dart';
import '../../../ui/theme/app_theme.dart';
import '../../../ui/widgets/hero_backdrop.dart';
import 'wake_task_view.dart';

/// A task as a whole screen, the same whether it turns off the alarm or is
/// only being tried.
class TaskScreen extends StatelessWidget {
  const TaskScreen({
    required this.task,
    required this.title,
    required this.onDone,
    required this.onBack,
    super.key,
  });

  final WakeTask task;
  final String title;
  final VoidCallback onDone;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => HeroBackdrop(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: QuranColors.heroInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: BackButton(onPressed: onBack),
        title: Text(title, style: const TextStyle(color: QuranColors.heroInk)),
      ),
      body: WakeTaskView(task: task, onDone: onDone),
    ),
  );
}
