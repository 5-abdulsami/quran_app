import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/alarm/alarm_platform.dart';
import '../../domain/alarm/fajr_alarm.dart';
import '../../l10n/generated/app_localizations.dart';
import 'alarm_labels.dart';
import 'alarm_providers.dart';

/// Chooses the alarm's sound. Choosing one plays it; tapping it again, or
/// closing the sheet, stops it.
Future<void> showSoundPicker(
  BuildContext context, {
  required AlarmSound selected,
  required ValueChanged<AlarmSound> onSelected,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _SoundPicker(selected: selected, onSelected: onSelected),
);

class _SoundPicker extends ConsumerStatefulWidget {
  const _SoundPicker({required this.selected, required this.onSelected});

  final AlarmSound selected;
  final ValueChanged<AlarmSound> onSelected;

  @override
  ConsumerState<_SoundPicker> createState() => _SoundPickerState();
}

class _SoundPickerState extends ConsumerState<_SoundPicker> {
  late final SoundPreview _preview;
  late final AppLifecycleListener _lifecycle;
  late AlarmSound _selected = widget.selected;
  AlarmSound? _playing;

  @override
  void initState() {
    super.initState();
    _preview = ref.read(soundPreviewProvider);
    // The phone stops the sound when the app is left.
    _lifecycle = AppLifecycleListener(
      onHide: () => setState(() => _playing = null),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _preview.stop().ignore();
    super.dispose();
  }

  Future<void> _tap(AlarmSound sound) async {
    final playing = _playing == sound ? null : sound;
    setState(() {
      _selected = sound;
      _playing = playing;
    });
    widget.onSelected(sound);
    playing == null ? await _preview.stop() : await _preview.play(sound);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.alarmSound,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                l10n.alarmSoundHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final sound in AlarmSound.values)
              ListTile(
                key: ValueKey('sound-${sound.name}'),
                selected: sound == _selected,
                leading: Icon(
                  sound == _playing
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                ),
                title: Text(l10n.sound(sound)),
                trailing: sound == _selected ? const Icon(Icons.check) : null,
                onTap: () => _tap(sound),
              ),
          ],
        ),
      ),
    );
  }
}
