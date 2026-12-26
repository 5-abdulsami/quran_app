import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../../ui/keyboard.dart';
import '../../ui/widgets/input_dialog.dart';
import '../settings/settings_controller.dart';
import 'recitation_controller.dart';

/// The full player: transport, repeat each verse, loop, a verse range,
/// speed and the sleep timer.
Future<void> showPlayerSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        builder: (context, scroll) => _PlayerSheet(scroll: scroll),
      ),
    );

class _PlayerSheet extends ConsumerWidget {
  const _PlayerSheet({required this.scroll});

  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(recitationControllerProvider);
    final controller = ref.read(recitationControllerProvider.notifier);
    final speed = ref.watch(
      settingsControllerProvider.select((s) => s.playbackSpeed),
    );
    final track = state.current;
    if (track == null) {
      // Playback ended while the sheet was open.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return SafeArea(
      top: false,
      child: ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          // Now playing.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text(
                  '${track.surah.nameSimple} · ${track.verseKey}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  track.reciter.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                StreamBuilder<double>(
                  stream: controller.trackProgress,
                  builder: (context, snapshot) => LinearProgressIndicator(
                    value: state.buffering ? null : (snapshot.data ?? 0),
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 32,
                      tooltip: l10n.previousVerse,
                      icon: const Icon(Icons.skip_previous),
                      onPressed: controller.previousVerse,
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      key: const ValueKey('player-sheet-play'),
                      iconSize: 40,
                      tooltip: state.playing ? l10n.pause : l10n.play,
                      icon: Icon(
                        state.stalled
                            ? Icons.refresh
                            : state.playing
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      onPressed: controller.togglePlay,
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      iconSize: 32,
                      tooltip: l10n.nextVerse,
                      icon: const Icon(Icons.skip_next),
                      onPressed: controller.nextVerse,
                    ),
                  ],
                ),
              ],
            ),
          ),
          section(l10n.repeatEachVerse),
          _Choices<int>(
            key: const ValueKey('repeat-choices'),
            values: RecitationState.repeatChoices,
            selected: state.verseRepeat,
            label: (n) => n == 1 ? l10n.repeatOff : l10n.repeatTimes(n),
            onSelected: controller.setVerseRepeat,
          ),
          SwitchListTile(
            key: const ValueKey('loop-switch'),
            secondary: const Icon(Icons.repeat),
            title: Text(l10n.loopSelection),
            subtitle: Text(l10n.loopSelectionHint),
            value: state.loop,
            onChanged: (loop) => controller.setLoop(loop: loop),
          ),
          ListTile(
            key: const ValueKey('play-range'),
            leading: const Icon(Icons.format_list_numbered),
            title: Text(l10n.playRange),
            subtitle: Text(l10n.playRangeHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickRange(context, ref, track.surah),
          ),
          section(l10n.playbackSpeed),
          _Choices<double>(
            key: const ValueKey('speed-choices'),
            values: AppSettings.playbackSpeeds,
            selected: speed,
            label: (s) => '${_formatSpeed(s)}×',
            onSelected: ref
                .read(settingsControllerProvider.notifier)
                .setPlaybackSpeed,
          ),
          section(l10n.sleepTimer),
          _SleepTimerChoices(state: state),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(l10n.goToRecitedVerse),
            onTap: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              router.push(
                AppRoutes.surah(track.surah.number, ayah: track.ayah),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.stop_circle_outlined),
            title: Text(l10n.stopPlayback),
            onTap: () {
              Navigator.of(context).pop();
              controller.stop();
            },
          ),
        ],
      ),
    );
  }

  static String _formatSpeed(double speed) =>
      speed == speed.roundToDouble() ? '${speed.round()}' : '$speed';

  Future<void> _pickRange(
    BuildContext context,
    WidgetRef ref,
    Surah surah,
  ) async {
    final range = await showDialog<(int, int)>(
      context: context,
      builder: (_) => _RangeDialog(surah: surah),
    );
    if (range == null) return;
    await ref
        .read(recitationControllerProvider.notifier)
        .playSurah(surah, fromAyah: range.$1, toAyah: range.$2);
  }
}

/// A row of choice chips that wraps on narrow screens.
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    super.key,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(label(value)),
            selected: value == selected,
            onSelected: (_) => onSelected(value),
          ),
      ],
    ),
  );
}

/// Off, 15 / 30 / 60 minutes or the end of the surah, with the time left.
class _SleepTimerChoices extends ConsumerStatefulWidget {
  const _SleepTimerChoices({required this.state});

  final RecitationState state;

  @override
  ConsumerState<_SleepTimerChoices> createState() => _SleepTimerChoicesState();
}

class _SleepTimerChoicesState extends ConsumerState<_SleepTimerChoices> {
  /// Refreshes the minutes left while a timer runs.
  Timer? _tick;

  static const _minutes = [15, 30, 60];

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && widget.state.sleepAt != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(recitationControllerProvider.notifier);
    final state = widget.state;
    final left = state.sleepAt?.difference(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.sleepOff),
                selected: !state.sleepTimerOn,
                onSelected: (_) => controller.setSleepTimer(null),
              ),
              for (final minutes in _minutes)
                ChoiceChip(
                  label: Text(l10n.minutesShort(minutes)),
                  selected: false,
                  onSelected: (_) =>
                      controller.setSleepTimer(Duration(minutes: minutes)),
                ),
              ChoiceChip(
                label: Text(l10n.sleepEndOfSurah),
                selected: state.sleepAtSurahEnd,
                onSelected: (_) => controller.sleepAtEndOfSurah(),
              ),
            ],
          ),
        ),
        if (left != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l10n.sleepTimeLeft((left.inSeconds / 60).ceil().clamp(1, 999)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}

/// From and to ayah within one surah.
class _RangeDialog extends StatefulWidget {
  const _RangeDialog({required this.surah});

  final Surah surah;

  @override
  State<_RangeDialog> createState() => _RangeDialogState();
}

class _RangeDialogState extends State<_RangeDialog> {
  final _from = TextEditingController();
  final _to = TextEditingController();

  int get _max => widget.surah.ayahCount;

  int? _parse(TextEditingController c) {
    final value = int.tryParse(c.text);
    return value != null && value >= 1 && value <= _max ? value : null;
  }

  (int, int)? get _range {
    final from = _parse(_from);
    final to = _parse(_to);
    return from != null && to != null && from <= to ? (from, to) : null;
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    InputDecoration decoration(String label) =>
        InputDecoration(labelText: label, helperText: '1–$_max');
    Widget field(TextEditingController c, String label, {bool first = false}) =>
        TextField(
          controller: c,
          autofocus: first,
          onTapOutside: dismissKeyboard,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: decoration(label),
          onChanged: (_) => setState(() {}),
        );

    return InputDialog(
      title: Text('${l10n.playRange} · ${widget.surah.nameSimple}'),
      content: Row(
        children: [
          Expanded(child: field(_from, l10n.fromAyah, first: true)),
          const SizedBox(width: 12),
          Expanded(child: field(_to, l10n.toAyah)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _range == null
              ? null
              : () => Navigator.of(context).pop(_range),
          child: Text(l10n.play),
        ),
      ],
    );
  }
}
