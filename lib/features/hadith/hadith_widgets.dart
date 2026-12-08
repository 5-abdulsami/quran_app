import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/language_names.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/widgets/ornament_divider.dart';
import '../../ui/widgets/translation_text.dart';
import '../settings/settings_controller.dart';

/// Who compiled [collection].
String hadithCompiler(AppLocalizations l10n, HadithCollection collection) =>
    switch (collection) {
      HadithCollection.bukhari => l10n.compilerBukhari,
      HadithCollection.muslim => l10n.compilerMuslim,
    };

/// A hadith's grade as a coloured tag: Sahih green, Hasan blue, Da'if
/// amber. Tapping it shows the grade as given, in Arabic and English.
class HadithGradeChip extends StatelessWidget {
  const HadithGradeChip({required this.entry, super.key});

  final HadithEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (label, color) = switch (entry.gradeKind) {
      HadithGrade.sahih => (l10n.gradeSahih, const Color(0xFF2E7D32)),
      HadithGrade.hasan => (l10n.gradeHasan, const Color(0xFF1565C0)),
      HadithGrade.daif => (l10n.gradeDaif, const Color(0xFFB26A00)),
      HadithGrade.other => (entry.grade, const Color(0xFF6B6457)),
    };
    if (label.isEmpty) return const SizedBox.shrink();
    final shown = dark ? Color.lerp(color, Colors.white, 0.35)! : color;
    final details = [
      entry.grade,
      entry.gradeArabic,
    ].where((g) => g.trim().isNotEmpty).join(' · ');

    return Tooltip(
      message: details,
      triggerMode: TooltipTriggerMode.tap,
      child: Container(
        key: const ValueKey('hadith-grade'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: shown.withValues(alpha: 0.14),
          border: Border.all(color: shown.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: shown),
        ),
      ),
    );
  }
}

/// A hadith's Arabic. Not Quranic text, so set in Scheherazade New (as the
/// daily card's hadith is), never the Quran font.
class HadithArabicText extends StatelessWidget {
  const HadithArabicText(this.text, {required this.fontSize, super.key});

  final String text;
  final double fontSize;

  /// Prose reads comfortably a little smaller than Quran text.
  static const _scale = 0.8;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Text(
      text,
      textDirection: TextDirection.rtl,
      locale: QuranTypography.locale,
      style: TextStyle(
        fontFamily: 'ScheherazadeNew',
        fontSize: fontSize * _scale,
        height: 2,
        color: context.quranColors.quranText,
        locale: QuranTypography.locale,
      ),
    ),
  );
}

/// A hadith's texts, those the reader shows (Settings, or the Hadith
/// display sheet): Arabic, Urdu, English, in that order.
class HadithTexts extends ConsumerWidget {
  const HadithTexts({required this.entry, super.key});

  final HadithEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Only what this draws: a list of hadith must not rebuild for every
    // unrelated setting.
    final s = ref.watch(
      settingsControllerProvider.select(
        (s) => (
          hadithArabic: s.hadithArabic,
          hadithUrdu: s.hadithUrdu,
          hadithEnglish: s.hadithEnglish,
          arabicFontSize: s.arabicFontSize,
          translationFontSize: s.translationFontSize,
        ),
      ),
    );
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final urdu = entry.urdu;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.hadithArabic) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            decoration: BoxDecoration(
              color: context.quranColors.sourceBackground,
              border: Border.all(
                color: context.quranColors.ornament.withValues(alpha: 0.35),
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const OrnamentDivider(),
                const SizedBox(height: 4),
                HadithArabicText(entry.arabic, fontSize: s.arabicFontSize),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (s.hadithUrdu) ...[
          if (urdu != null)
            TranslationText(
              urdu,
              language: 'ur',
              isRtl: true,
              fontSize: s.translationFontSize,
            )
          else
            Text(l10n.hadithNoUrdu, style: muted),
          const SizedBox(height: 12),
        ],
        if (s.hadithEnglish && entry.english.isNotEmpty)
          TranslationText(
            entry.english,
            language: 'en',
            isRtl: false,
            fontSize: s.translationFontSize,
          ),
      ],
    );
  }
}

/// The hadith display: which texts show, and their size.
Future<void> showHadithDisplaySheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _HadithDisplaySheet(),
    );

class _HadithDisplaySheet extends ConsumerWidget {
  const _HadithDisplaySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    // The last text shown cannot be turned off.
    final shown = [
      s.hadithArabic,
      s.hadithUrdu,
      s.hadithEnglish,
    ].where((v) => v).length;
    Widget toggle(String label, bool value, void Function(bool) set) =>
        CheckboxListTile(
          title: Text(label),
          value: value,
          onChanged: value && shown == 1 ? null : (v) => set(v ?? false),
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(
                l10n.hadithTexts,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            toggle(
              languageEndonym('ar'),
              s.hadithArabic,
              (v) => controller.setHadithTexts(arabic: v),
            ),
            toggle(
              languageEndonym('ur'),
              s.hadithUrdu,
              (v) => controller.setHadithTexts(urdu: v),
            ),
            toggle(
              languageEndonym('en'),
              s.hadithEnglish,
              (v) => controller.setHadithTexts(english: v),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${l10n.fontSizeArabic} · ${s.arabicFontSize.round()}'),
                  Slider(
                    value: s.arabicFontSize,
                    min: 20,
                    max: 44,
                    divisions: 24,
                    onChanged: controller.setArabicFontSize,
                  ),
                  Text(
                    '${l10n.fontSizeTranslation} · '
                    '${s.translationFontSize.round()}',
                  ),
                  Slider(
                    value: s.translationFontSize,
                    min: 13,
                    max: 26,
                    divisions: 13,
                    onChanged: controller.setTranslationFontSize,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
