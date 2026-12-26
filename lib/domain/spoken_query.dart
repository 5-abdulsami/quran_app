import '../core/quran/references.dart';
import '../core/text/arabic_digits.dart';
import '../core/text/spoken_numbers.dart';
import 'hadith/hadith_library.dart';

/// Turns what was said into a search.
///
/// [heard] is everything the phone thinks was said, likeliest first. The
/// first that names a place ("open surah Yaseen", "سورہ بقرہ آیت 255",
/// "sahih bukhari hadith number 733") wins, written as the search reads it;
/// then the first that is nearly a surah's name. Otherwise these are words to
/// search for, and the likeliest is returned as heard.
String spokenQuery(List<String> heard, SurahNameIndex names) {
  final said = [
    for (final text in heard)
      if (text.trim().isNotEmpty) text.trim(),
  ];
  if (said.isEmpty) return '';
  final candidates = [for (final text in said) ..._readings(text)];

  for (final text in candidates) {
    if (parseHadithReference(text)?.collection != null) return text;
    if (parseNavigationTarget(text, names: names) != null) return text;
  }
  for (final text in candidates) {
    final match = _nameAndAyah.firstMatch(text)!;
    final ayah = int.tryParse(match[2] ?? '');
    // Only when a surah is clearly meant: any word is near some name.
    if (ayah == null && !_surahWords.contains(text.split(' ').first)) continue;
    final surah = names.lookupClose(match[1]!);
    if (surah == null) continue;
    if (ayah == null) return 'surah $surah';
    if (isValidVerseKey(surah, ayah)) return '$surah:$ayah';
  }
  return said.first;
}

final _nameAndAyah = RegExp(r'^(.*?)(?:\s+(\d{1,3}))?$');
final _punctuation = RegExp(r'[.,?!،؟۔"“”]+(?=\s|$)');
final _thousands = RegExp(r'(?<=\d),(?=\d{3})');

/// [text] without the words around a reference, in the forms worth trying.
Iterable<String> _readings(String text) sync* {
  final words = digitsForNumberWords([
    for (final word
        in toAsciiDigits(text)
            .toLowerCase()
            .replaceAll(_thousands, '')
            .replaceAll(_punctuation, ' ')
            .split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ]).where((w) => !_filler.contains(w)).toList();
  bool numberAt(int i) => i < words.length && int.tryParse(words[i]) != null;

  final kept = [
    for (final (i, word) in words.indexed)
      if (_juzMisheard.contains(word) && numberAt(i + 1))
        'juz'
      // "ayat 255", but not "ayat ul kursi".
      else if (!(_verseWords.contains(word) && numberAt(i + 1)))
        word,
  ];
  if (kept.isEmpty) return;
  yield kept.join(' ');
  // "surah 2 ayat 255" → "2 255".
  final numbers = kept.where((w) => !_surahWords.contains(w)).toList();
  if (numbers.length == 2 && numbers.every((w) => int.tryParse(w) != null)) {
    yield numbers.join(':');
  }
}

/// How English speech recognition hears "juz".
const _juzMisheard = {'juice', 'jews', 'just', 'jos', 'jus', 'joos', 'جز'};

const _surahWords = {
  'surah',
  'sura',
  'surat',
  'chapter',
  'سورہ',
  'سورة',
  'سورۃ',
};

const _verseWords = {
  'ayat', 'ayah', 'aya', 'ayaat', 'aayat', 'verse', 'verses', //
  'آیت', 'ایت', 'آیات', 'آية', 'الآية', 'اية',
};

/// Words said around a reference.
const _filler = {
  'open', 'show', 'me', 'search', 'find', 'read', 'play', 'go', 'to', 'for', //
  'the', 'please', 'number', 'no', 'of', 'hadith', 'hadees', 'hadis', 'sharif',
  'shareef', 'kholo', 'dikhao', 'numbar',
  'حدیث', 'نمبر', 'شریف', 'کھولو', 'کھولیں', 'کھول', 'دکھاؤ', 'دکھائیں',
  'سناؤ', 'پڑھو', 'کی', 'کا', 'حديث', 'رقم', 'افتح', 'ابحث', 'عن',
};
