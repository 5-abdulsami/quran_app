import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/translation_edition.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/keyboard.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/input_dialog.dart';
import '../../ui/widgets/quran_text.dart';
import '../../ui/widgets/translation_text.dart';
import '../settings/settings_controller.dart';

/// Asks for a number in 1..[max]; null when cancelled.
Future<int?> showGoToNumberDialog(
  BuildContext context, {
  required String title,
  required String label,
  required int max,
}) => showDialog<int>(
  context: context,
  builder: (_) => _GoToNumberDialog(title: title, label: label, max: max),
);

class _GoToNumberDialog extends StatefulWidget {
  const _GoToNumberDialog({
    required this.title,
    required this.label,
    required this.max,
  });
  final String title;
  final String label;
  final int max;

  @override
  State<_GoToNumberDialog> createState() => _GoToNumberDialogState();
}

class _GoToNumberDialogState extends State<_GoToNumberDialog> {
  final _controller = TextEditingController();
  int? get _value {
    final value = int.tryParse(_controller.text);
    return value != null && value >= 1 && value <= widget.max ? value : null;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_value case final value?) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InputDialog(
      title: Text(widget.title),
      content: TextField(
        onTapOutside: dismissKeyboard,
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: widget.label),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _value == null ? null : _submit,
          child: Text(l10n.goTo),
        ),
      ],
    );
  }
}

/// Arabic and translation size sliders with a live preview.
/// Text sizes for the readers, or for the mushaf when [mushaf] (which has
/// its own Arabic size).
Future<void> showTextSizeSheet(BuildContext context, {bool mushaf = false}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        // Scrolls when it is taller than the screen (a small phone held
        // sideways).
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: TextSizeControls(mushaf: mushaf),
        ),
      ),
    );

/// Shared by the reader's sheet and the Settings screen.
class TextSizeControls extends ConsumerWidget {
  const TextSizeControls({this.mushaf = false, super.key});

  /// Sizes the mushaf's Arabic instead of the readers'.
  final bool mushaf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);
    const defaults = AppSettings.defaults;
    final (arabicSize, defaultArabicSize, setArabicSize) = mushaf
        ? (
            settings.mushafFontSize,
            defaults.mushafFontSize,
            controller.setMushafFontSize,
          )
        : (
            settings.arabicFontSize,
            defaults.arabicFontSize,
            controller.setArabicFontSize,
          );
    final isDefault =
        arabicSize == defaultArabicSize &&
        settings.translationFontSize == defaults.translationFontSize;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.preview, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        // The preview sits in its own framed area, clear of the sliders.
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: context.quranColors.sourceBackground,
            border: Border.all(color: context.quranColors.sourceBorder),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuranText.basmalah(fontSize: arabicSize),
              const SizedBox(height: 4),
              // The translation line in the reader's first translation's
              // script, so the preview shows the size that will be read.
              _TranslationPreview(fontSize: settings.translationFontSize),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SizeSlider(
          label: l10n.fontSizeArabic,
          value: arabicSize,
          min: AppSettings.minArabicFontSize,
          max: AppSettings.maxArabicFontSize,
          onChanged: setArabicSize,
        ),
        _SizeSlider(
          label: l10n.fontSizeTranslation,
          value: settings.translationFontSize,
          min: AppSettings.minTranslationFontSize,
          max: AppSettings.maxTranslationFontSize,
          onChanged: controller.setTranslationFontSize,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: isDefault
                ? null
                : () => controller.resetTextSizes(mushaf: mushaf),
            icon: const Icon(Icons.restart_alt, size: 18),
            label: Text(l10n.resetToDefault),
          ),
        ),
      ],
    );
  }
}

class _TranslationPreview extends ConsumerWidget {
  const _TranslationPreview({required this.fontSize});

  final double fontSize;

  /// A sample in the translation's own language: the basmalah's meaning.
  static const _urduSample =
      'شروع اللہ کا نام لے کر جو بڑا مہربان نہایت رحم والا ہے';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final firstId = ref.watch(
      settingsControllerProvider.select(
        (s) => s.visibleTranslationIds.firstOrNull,
      ),
    );
    final editions =
        ref.watch(editionsProvider).value ?? const <TranslationEdition>[];
    final edition = editions.where((e) => e.id == firstId).firstOrNull;
    final urdu = edition?.language == 'ur';
    return Center(
      child: TranslationText(
        urdu ? _urduSample : l10n.fontSizeTranslation,
        language: urdu ? 'ur' : Localizations.localeOf(context).languageCode,
        isRtl: urdu,
        fontSize: fontSize,
      ),
    );
  }
}

class _SizeSlider extends StatelessWidget {
  const _SizeSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label · ${value.round()}'),
      Slider(
        value: value,
        min: min,
        max: max,
        divisions: (max - min).round(),
        label: '${value.round()}',
        semanticFormatterCallback: (v) => '$label ${v.round()}',
        onChanged: onChanged,
      ),
    ],
  );
}

/// Keeps the screen on while a reader is open, when the setting asks for it
/// (on by default), following the setting if it changes meanwhile.
mixin KeepAwakeWhileReading<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  @override
  void initState() {
    super.initState();
    _container; // Resolved now: in dispose it can no longer be looked up.
    ref.listenManual(
      settingsControllerProvider.select((s) => s.keepScreenAwake),
      (_, keepAwake) => ref.read(screenWakeProvider)(on: keepAwake),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _container.read(screenWakeProvider)(on: false);
    super.dispose();
  }

  /// Read once: `ref` can no longer be used in dispose.
  late final ProviderContainer _container = ProviderScope.containerOf(
    context,
    listen: false,
  );
}

/// Turns the screen's keep-awake on or off. Overridden in tests.
final screenWakeProvider = Provider<void Function({required bool on})>(
  (ref) =>
      ({required on}) =>
          (on ? WakelockPlus.enable() : WakelockPlus.disable()).ignore(),
);
