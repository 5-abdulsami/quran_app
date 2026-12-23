import 'package:flutter/material.dart';

import '../../../ui/theme/app_theme.dart';
import '../../../ui/widgets/ornament_divider.dart';
import '../../../ui/widgets/readable_width.dart';

/// The frame every task shares, on the green backdrop: its icon, what to do,
/// how far along it is, and the task itself. Centred when there is room and
/// scrolling when there is not.
class TaskLayout extends StatelessWidget {
  const TaskLayout({
    required this.icon,
    required this.title,
    required this.child,
    this.step = 0,
    this.steps = 0,
    super.key,
  });

  final IconData icon;
  final String title;

  /// Steps done, of [steps]; no steps are shown for a task without them.
  final int step;
  final int steps;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: ReadableWidth(
          maxWidth: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: QuranColors.heroGold.withValues(alpha: 0.12),
                    border: Border.all(
                      color: QuranColors.heroGold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Icon(icon, size: 28, color: QuranColors.heroGold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                key: const ValueKey('task-title'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: QuranColors.heroInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (steps > 0) ...[
                const SizedBox(height: 12),
                _Steps(step: step, steps: steps),
              ],
              const SizedBox(height: 20),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A bar for each step: gold up to the one being done. The title says the
/// same in words.
class _Steps extends StatelessWidget {
  const _Steps({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        for (var i = 0; i < steps; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: QuranColors.heroGold.withValues(
                alpha: i <= step ? 1 : 0.25,
              ),
            ),
          ),
      ],
    ),
  );
}

/// The warm "paper" the task's text is written on, as quoted text is
/// elsewhere in the app.
class TaskPaper extends StatelessWidget {
  const TaskPaper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.quranColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.sourceBackground,
        border: Border.all(color: QuranColors.heroGold.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const OrnamentDivider(),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
