import 'package:flutter/material.dart';

import '../../core/hadith/hadith_citation.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/theme/translation_typography.dart';
import '../share_image/verse_image.dart';

/// A hadith as a picture to share: its Urdu (or English, where there is no
/// Urdu), optionally its Arabic above, the reference and grade, in the same
/// frame and looks as a shared verse.
class HadithImage extends StatelessWidget {
  const HadithImage({
    required this.entry,
    required this.style,
    required this.withArabic,
    required this.appName,
    super.key,
  });

  final HadithEntry entry;
  final VerseImageStyle style;
  final bool withArabic;
  final String appName;

  @override
  Widget build(BuildContext context) {
    final urdu = entry.urdu;
    final text = urdu ?? entry.english;
    final language = urdu != null ? 'ur' : 'en';
    final isRtl = urdu != null;
    final size = switch (text.length) {
      < 250 => 17.0,
      < 600 => 15.0,
      _ => 13.0,
    };
    final script = TranslationTypography.scriptFor(
      language: language,
      isRtl: isRtl,
      urduFont: TranslationFontScope.of(context),
    );

    return ShareImageFrame(
      style: style,
      reference: '${entry.citation} · ${entry.grade}',
      appName: appName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (withArabic) ...[
            Text(
              entry.arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              locale: QuranTypography.locale,
              style: TextStyle(
                fontFamily: 'ScheherazadeNew',
                fontSize: size + 3,
                height: 1.9,
                color: style.text,
                locale: QuranTypography.locale,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 56,
              height: 1.5,
              color: style.accent.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            TranslationTypography.displayText(text, script),
            textAlign: TextAlign.center,
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            style: TranslationTypography.style(
              context,
              language: language,
              isRtl: isRtl,
              fontSize: size,
              base: TextStyle(color: style.text),
            ),
          ),
          // Nastaliq strokes reach below the last line's box.
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

/// Previews [entry] as a picture, in a choice of looks, and shares it.
Future<void> showHadithImage(BuildContext context, HadithEntry entry) {
  final l10n = AppLocalizations.of(context);
  return showShareImageSheet(
    context,
    fileName: 'hadith-${entry.collection.id}-${entry.number}.png',
    text: hadithPayload(
      translation: '',
      citation: entry.citation,
      source: entry.source,
    ).trim(),
    optionLabel: l10n.showArabic,
    image: (style, withArabic) => HadithImage(
      entry: entry,
      style: style,
      withArabic: withArabic,
      appName: l10n.appTitle,
    ),
  );
}
