import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/text/normalize.dart';
import '../../../domain/alarm/wake_tasks.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../ui/keyboard.dart';
import 'task_layout.dart';

/// Type each phrase without a mistake. In Urdu they are in Roman Urdu, which
/// every phone's keyboard can type.
class PhraseTask extends StatefulWidget {
  const PhraseTask({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<PhraseTask> createState() => _PhraseTaskState();
}

class _PhraseTaskState extends State<PhraseTask> {
  final _typed = TextEditingController();
  int _index = 0;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _changed(PhraseCheck check, int total) {
    if (!check.isComplete(_typed.text)) return setState(() {});
    HapticFeedback.mediumImpact();
    _typed.clear();
    if (_index + 1 < total) return setState(() => _index++);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phrases = [l10n.alarmPhrase1, l10n.alarmPhrase2, l10n.alarmPhrase3];
    final check = PhraseCheck(phrases[_index]);
    final onTrack = check.isOnTrack(_typed.text);
    final matched = check.matched(_typed.text);
    final statusColor = onTrack ? scheme.primary : scheme.error;
    final direction = hasArabicScript(check.phrase)
        ? TextDirection.rtl
        : TextDirection.ltr;

    return TaskLayout(
      icon: Icons.keyboard_outlined,
      title: l10n.alarmPhraseOf(_index + 1, phrases.length),
      step: _index,
      steps: phrases.length,
      child: TaskPaper(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Fills in as it is typed.
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: check.phrase.substring(0, matched),
                    style: TextStyle(color: scheme.primary),
                  ),
                  TextSpan(
                    text: check.phrase.substring(matched),
                    style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
              key: const ValueKey('phrase'),
              textAlign: TextAlign.center,
              textDirection: direction,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const ValueKey('phrase-field'),
              controller: _typed,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              // Typed, not pasted.
              enableInteractiveSelection: false,
              textAlign: TextAlign.center,
              textDirection: direction,
              style: theme.textTheme.titleMedium,
              decoration: InputDecoration(hintText: l10n.alarmPhraseTypeHere),
              onChanged: (_) => _changed(check, phrases.length),
              onTapOutside: dismissKeyboard,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  onTrack ? Icons.check_circle_outline : Icons.error_outline,
                  size: 18,
                  color: statusColor,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    onTrack ? l10n.alarmPhraseOnTrack : l10n.alarmPhraseMistake,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
