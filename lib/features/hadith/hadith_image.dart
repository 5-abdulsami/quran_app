import 'package:flutter/material.dart';

import '../../core/hadith/hadith_citation.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/theme/translation_typography.dart';
import '../share_image/verse_image.dart';

/// A hadith as a picture to share: its Urdu (or English, where there is no
/// Urdu), optionally its Arabic above, and the reference in Arabic, in the
/// same frame and looks as a shared verse.
class HadithImage extends StatelessWidget {
  const HadithImage({
    required this.arabic,
    required this.translation,
    required this.language,
    required this.reference,
    required this.style,
    required this.withArabic,
    required this.appName,
    super.key,
  });

  final String arabic;
  final String translation;

  /// 'ur' or 'en': the language of [translation].
  final String language;

  /// "صحيح البخاري 735 · صحيح".
  final String reference;
  final VerseImageStyle style;
  final bool withArabic;
  final String appName;

  @override
  Widget build(BuildContext context) {
    final isRtl = language == 'ur';
    final size = switch (translation.length) {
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
      reference: reference,
      appName: appName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (withArabic) ...[
            Text(
              arabic,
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
            TranslationTypography.displayText(translation, script),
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

/// "صحيح البخاري 735 · صحيح": shared pictures name the collection in
/// Arabic, whatever the app's language; the number stays as sunnah.com
/// writes it, so it can be looked up.
String arabicHadithReference(
  HadithCollection collection,
  String number, {
  String grade = '',
}) => [
  '${collection.arabicName} $number',
  if (grade.isNotEmpty) grade,
].join(' · ');

/// Previews [entry] as a picture, in a choice of looks, and shares it.
Future<void> showHadithImage(BuildContext context, HadithEntry entry) {
  final urdu = entry.urdu;
  return _showHadithImage(
    context,
    collection: entry.collection,
    number: entry.number,
    arabic: entry.arabic,
    translation: urdu ?? entry.english,
    language: urdu != null ? 'ur' : 'en',
    reference: arabicHadithReference(
      entry.collection,
      entry.number,
      grade: entry.gradeArabic,
    ),
    source: entry.source,
  );
}

/// Previews the home screen's Hadith of the Day as a picture and shares it.
/// Both collections it draws from are sahih throughout.
Future<void> showDailyHadithImage(BuildContext context, Hadith hadith) {
  final translation = hadith.translationFor(const ['ur', 'en']);
  return _showHadithImage(
    context,
    collection: hadith.collection,
    number: hadith.number,
    arabic: hadith.arabic,
    translation: translation.text,
    language: translation.language == 'ur' ? 'ur' : 'en',
    reference: arabicHadithReference(
      hadith.collection,
      hadith.number,
      grade: 'صحيح',
    ),
    source: hadith.sourceUrl,
  );
}

/// The Urdu alone at first; "Show Arabic" adds the Arabic above it.
Future<void> _showHadithImage(
  BuildContext context, {
  required HadithCollection collection,
  required String number,
  required String arabic,
  required String translation,
  required String language,
  required String reference,
  required Uri source,
}) {
  final l10n = AppLocalizations.of(context);
  return showShareImageSheet(
    context,
    fileName: 'hadith-${collection.id}-$number.png',
    text: hadithPayload(
      translation: '',
      citation: '${collection.englishName} $number',
      source: source,
    ).trim(),
    optionLabel: l10n.showArabic,
    image: (style, withArabic) => HadithImage(
      arabic: arabic,
      translation: translation,
      language: language,
      reference: reference,
      style: style,
      withArabic: withArabic,
      appName: l10n.appTitle,
    ),
  );
}
