import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/quran/references.dart';
import 'package:quran_app/core/quran/surah_other_names.dart';
import 'package:quran_app/core/text/spoken_numbers.dart';
import 'package:quran_app/domain/spoken_query.dart';

void main() {
  final names = SurahNameIndex({
    2: ['Al-Baqara', 'البقرة'],
    36: ['Yaseen', 'يس', ...otherSurahNames[36]!],
    49: ['Al-Hujuraat', 'الحجرات'],
    55: ['Ar-Rahmaan', 'الرحمن', ...otherSurahNames[55]!],
  });

  for (final (said, query) in [
    ('Open Surah Yaseen', 'surah yaseen'),
    ('surah baqarah ayat 255', 'surah baqarah 255'),
    ('surah two verse two hundred fifty five', '2:255'),
    ('Ayat ul Qursi', 'ayat ul qursi'),
    ('juice 30', 'juz 30'),
    ('Sahih Bukhari hadith number 2,559', 'sahih bukhari 2559'),
    ('surah hujrat', 'surah 49'),
    ('سورہ یاسین', 'سورہ یاسین'),
    ('سورہ بقرہ آیت نمبر دو سو پچپن', 'سورہ بقرہ 255'),
    ('آیت الکرسی', 'آیت الکرسی'),
    ('صحیح مسلم حدیث نمبر 812', 'صحیح مسلم 812'),
    // Not a place: searched as said.
    ('Patience in hardship', 'Patience in hardship'),
  ]) {
    test('"$said" searches "$query"', () {
      expect(spokenQuery([said], names), query);
    });
  }

  test('a less likely hearing wins when only it names a place', () {
    expect(
      spokenQuery(['sorry a seen', 'surah yaseen'], names),
      'surah yaseen',
    );
  });

  test('nothing heard searches nothing', () {
    expect(spokenQuery(const [], names), '');
  });

  test('Urdu number words count up to 99', () {
    expect(digitsForNumberWords(['ننانوے']), ['99']);
    expect(digitsForNumberWords(['پچاس']), ['50']);
  });

  test('surah names typed in Urdu letters are found', () {
    expect(
      parseNavigationTarget('سورہ بقرہ 255', names: names),
      const VerseTarget(2, 255),
    );
  });
}
