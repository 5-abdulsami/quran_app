import 'package:meta/meta.dart';

import '../../core/text/spelling.dart';
import '../models/hadith.dart';

/// How a hadith is graded, for its tag. Every hadith of Sahih al-Bukhari
/// and Sahih Muslim is sahih; other collections carry their graders' words.
enum HadithGrade {
  sahih,
  hasan,
  daif,

  /// No grade given, or one the app does not classify ("Maudu'", ...).
  other;

  /// The grade sunnah.com gives in English ("Sahih", "Hasan Sahih",
  /// "Da'if (Al-Albani)"), classified.
  static HadithGrade of(String english) {
    final g = english.toLowerCase();
    if (g.contains('da\'if') || g.contains('daif') || g.contains('da`if')) {
      return daif;
    }
    // "Hasan Sahih" (as at-Tirmidhi grades) counts as sahih.
    if (g.contains('sahih')) return sahih;
    if (g.contains('hasan')) return hasan;
    return other;
  }
}

/// One book (kitab) of a collection.
@immutable
class HadithBook {
  const HadithBook({
    required this.collection,
    required this.id,
    required this.name,
    required this.count,
  });

  final HadithCollection collection;

  /// Its number in the collection; Muslim's introduction is 0.
  final int id;

  /// Its name, in English ("Revelation").
  final String name;

  /// How many hadith it holds.
  final int count;
}

/// One chapter (bab) of a book.
@immutable
class HadithChapter {
  const HadithChapter({
    required this.id,
    required this.book,
    required this.number,
    required this.arabic,
    required this.english,
  });

  final int id;
  final int book;

  /// As sunnah.com numbers it, e.g. "1"; may be empty.
  final String number;
  final String arabic;
  final String english;
}

/// One hadith, in every language the pack carries.
@immutable
class HadithEntry {
  const HadithEntry({
    required this.collection,
    required this.sequence,
    required this.urn,
    required this.number,
    required this.book,
    required this.chapter,
    required this.arabic,
    required this.english,
    required this.urdu,
    required this.grade,
    required this.gradeArabic,
  });

  final HadithCollection collection;

  /// Its position in the collection, in reading order.
  final int sequence;

  /// sunnah.com's permanent id for it.
  final int urn;

  /// As sunnah.com numbers it, e.g. "1", "8a", "5641,5642".
  final String number;
  final int book;
  final int chapter;

  /// The whole narration, chain and matn.
  final String arabic;
  final String english;

  /// Null where no Urdu translation of this exact narration is available.
  final String? urdu;

  /// The grade in English ("Sahih") and in Arabic ("صحيح"), as given.
  final String grade;
  final String gradeArabic;

  HadithGrade get gradeKind => HadithGrade.of(grade);

  /// "Sahih al-Bukhari 1", in every UI language, as Quran citations are.
  String get citation => '${collection.englishName} $number';

  /// Its page on sunnah.com.
  Uri get source => Uri.parse('https://sunnah.com/${collection.id}:$number');
}

/// A hadith reference typed into search: "bukhari 2559", "Muslim 812a",
/// "sahih muslim:733", "بخاری 2559", "مسلم ۷۳۳", or just "2559" (then
/// [collection] is null: every collection).
typedef HadithReference = ({HadithCollection? collection, String number});

final _reference = RegExp(r'^(.*?)[\s:#.,-]*(\d+[a-z]?)$');
final _nameWords = RegExp(r'^(?:(?:sa+h[ie]{1,2}h?|صحیح|صحيح)\s+)?(.+)$');

const _collectionNames = {
  HadithCollection.bukhari: [
    'bukhari', 'bukhaari', 'bokhari', 'al-bukhari', 'albukhari', //
    'بخاری', 'بخاري', 'البخاری', 'البخاري',
  ],
  HadithCollection.muslim: ['muslim', 'moslim', 'مسلم'],
};

/// Reads [query] as a hadith reference, or null when it is not one.
HadithReference? parseHadithReference(String query) {
  // Urdu and Arabic digits as ASCII.
  final text = String.fromCharCodes([
    for (final c in query.trim().toLowerCase().runes)
      if (c >= 0x0660 && c <= 0x0669)
        c - 0x0660 + 0x30
      else if (c >= 0x06F0 && c <= 0x06F9)
        c - 0x06F0 + 0x30
      else
        c,
  ]).replaceAll(RegExp(r'\s+'), ' ');
  final match = _reference.firstMatch(text);
  if (match == null) return null;
  final number = match[2]!;
  final name = match[1]!.trim();
  if (name.isEmpty) return (collection: null, number: number);
  final bare = _nameWords.firstMatch(name)![1]!.replaceAll(' ', '');
  for (final MapEntry(key: collection, value: names)
      in _collectionNames.entries) {
    if (names.contains(bare)) return (collection: collection, number: number);
  }
  // A typo ("bukkhari", "muslm"): the one name within a letter or two.
  final close = {
    for (final MapEntry(key: collection, value: names)
        in _collectionNames.entries)
      for (final n in names)
        if (bare.length >= 4 &&
            editDistance(bare, n) <= (n.length >= 7 ? 2 : 1))
          collection,
  };
  return close.length == 1 ? (collection: close.single, number: number) : null;
}
