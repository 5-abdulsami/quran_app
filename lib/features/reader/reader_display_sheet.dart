import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/translation_edition.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/language_names.dart';
import '../../ui/theme/quran_typography.dart';
import '../settings/quran_font_picker.dart';
import '../settings/settings_controller.dart';
import 'reader_controls.dart';

/// The reader's one "Aa" sheet: which translations to show, text sizes,
/// fonts and markers, all with a live effect on the page behind it.
Future<void> showReaderDisplaySheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scroll) => _ReaderDisplaySheet(scroll: scroll),
      ),
    );

class _ReaderDisplaySheet extends StatelessWidget {
  const _ReaderDisplaySheet({required this.scroll});

  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: ListView(
        controller: scroll,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SheetSectionTitle(l10n.translations),
          const TranslationPicker(),
          SheetSectionTitle(l10n.textSize),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TextSizeControls(),
          ),
          SheetSectionTitle(l10n.display),
          const FontChoices(),
        ],
      ),
    );
  }
}

/// A small accent-coloured heading inside a sheet or settings list.
class SheetSectionTitle extends StatelessWidget {
  const SheetSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// "Arabic only", or any combination of the installed translations.
class TranslationPicker extends ConsumerWidget {
  const TranslationPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final editions =
        ref.watch(editionsProvider).value ?? const <TranslationEdition>[];
    final shown = settings.visibleTranslationIds;

    return Column(
      children: [
        RadioGroup<bool>(
          groupValue: shown.isEmpty,
          onChanged: (_) => controller.showArabicOnly(),
          child: RadioListTile<bool>(
            key: const ValueKey('arabic-only'),
            value: true,
            title: Text(l10n.arabicOnly),
          ),
        ),
        for (final edition in editions)
          CheckboxListTile(
            key: ValueKey('translation-${edition.id}'),
            value: shown.contains(edition.id),
            onChanged: (_) => controller.toggleTranslation(edition.id),
            title: Text(edition.name),
            subtitle: Text(
              languageEndonym(edition.language),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ListTile(
          leading: const Icon(Icons.add),
          title: Text(l10n.manageTranslations),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.translations);
          },
        ),
      ],
    );
  }
}

/// Quran font, Urdu font and the juz / hizb / page markers. Shared by the
/// reader's sheet and Settings.
class FontChoices extends ConsumerWidget {
  const FontChoices({this.showMarkers = true, super.key});

  /// Settings lists the marker switch in its own group.
  final bool showMarkers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.font_download_outlined),
          title: Text(l10n.quranFont),
          subtitle: Text(QuranFonts.of(settings.quranFont).label),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showQuranFontPicker(context),
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l10n.urduFont),
          subtitle: Text(l10n.urduFontHint),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<UrduFont>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: UrduFont.nastaliq,
                  label: Text(l10n.urduFontNastaliq),
                ),
                ButtonSegment(
                  value: UrduFont.naskh,
                  label: Text(l10n.urduFontNaskh),
                ),
              ],
              selected: {settings.urduFont},
              onSelectionChanged: (s) => controller.setUrduFont(s.single),
            ),
          ),
        ),
        if (showMarkers)
          SwitchListTile(
            secondary: const Icon(Icons.bookmark_border),
            title: Text(l10n.showMarkers),
            value: settings.showMarkers,
            onChanged: (show) => controller.setShowMarkers(show: show),
          ),
      ],
    );
  }
}
