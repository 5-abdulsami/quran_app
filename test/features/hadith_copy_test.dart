import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/hadith/hadith_citation.dart';
import 'package:quran_app/domain/hadith/hadith_library.dart';
import 'package:quran_app/domain/models/app_settings.dart';
import 'package:quran_app/domain/models/hadith.dart';
import 'package:quran_app/features/hadith/hadith_actions.dart';

void main() {
  HadithEntry entry({String? urdu}) => HadithEntry(
    collection: HadithCollection.bukhari,
    sequence: 1,
    urn: 1,
    number: '1',
    book: 1,
    chapter: 1,
    arabic: 'عربي',
    english: 'English',
    urdu: urdu,
    grade: 'Sahih',
    gradeArabic: 'صحيح',
  );

  test('copies the translations the reader shows', () {
    const both = AppSettings(hadithEnglish: true);
    const none = AppSettings(hadithUrdu: false);
    expect(hadithTranslation(const AppSettings(), entry(urdu: 'اردو')), 'اردو');
    expect(hadithTranslation(both, entry(urdu: 'اردو')), 'اردو\n\nEnglish');
    expect(hadithTranslation(none, entry(urdu: 'اردو')), 'اردو');
    expect(hadithTranslation(const AppSettings(), entry()), 'English');
  });

  test('the Arabic alone still carries its citation and link', () {
    final hadith = entry();
    expect(
      hadithPayload(
        arabic: hadith.arabic,
        citation: hadith.citation,
        source: hadith.source,
      ),
      'عربي\n\nSahih al-Bukhari 1 · https://sunnah.com/bukhari:1',
    );
  });
}
