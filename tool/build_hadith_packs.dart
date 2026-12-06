// Builds the downloadable hadith packs: one gzipped JSON file per collection
// (Sahih al-Bukhari, Sahih Muslim), which the app downloads on demand from
// the quran_app GitHub release named in lib/data/hadith/hadith_catalog.dart.
//
// Usage (from the quran_app directory):
//   dart run tool/build_hadith_packs.dart [path/to/HadithTable.sql]
// Writes build/hadith_packs/<collection>.json.gz and prints each file's
// size and SHA-256 for the catalog.
//
// Sources:
//   - sunnah.com's HadithTable dump (default ./HadithTable.sql, git-ignored):
//     the Arabic, the English translation, the books and chapters (bab), the
//     grades and sunnah.com's record ids;
//   - hadith-api (tool/src/hadith_api.dart): the Urdu translations (Maulana
//     Muhammad Dawood Raz for Bukhari, Sultan Mahmood Jalalpuri for Muslim)
//     and the books' English names.
//
// An Urdu translation is paired with a hadith only when the dataset's Arabic
// is the same narration as sunnah.com's: under the same number with the same
// matn, or a record or two away with nearly the same words, chain included
// (see [_UrduMatcher]). Otherwise the hadith ships without Urdu rather than
// with another narration's.
//
// Texts are used as published. Only markup and spacing change: sunnah.com's
// narrator / place tags, HTML and direction marks; the Urdu's spacing around
// punctuation and its quotation marks (tidyUrdu).

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'fetch_sahihayn_urdu.dart' show tidyUrdu;
import 'src/hadith_api.dart';
import 'src/matn.dart';
import 'src/sunnah_hadith.dart';

/// Bumped when the pack layout changes; the app checks it.
const packFormat = 1;

const _outDir = 'build/hadith_packs';

const _collections = {
  'bukhari': (
    urdu: 'Maulana Muhammad Dawood Raz',
    english: 'Muhammad Muhsin Khan',
  ),
  'muslim': (urdu: 'Sultan Mahmood Jalalpuri', english: 'Abdul Hamid Siddiqui'),
};

Future<void> main(List<String> args) async {
  final dumpPath = args.isEmpty ? 'HadithTable.sql' : args.first;
  if (!File(dumpPath).existsSync()) {
    stderr.writeln('HadithTable dump not found at $dumpPath.');
    exitCode = 66;
    return;
  }
  final sql = File(dumpPath).readAsStringSync();
  final rows = sunnahDumpRows(sql, collections: _collections.keys.toSet());
  final byCollection = <String, List<SunnahHadithRow>>{};
  for (final row in rows) {
    (byCollection[row.collection] ??= []).add(row);
  }

  Directory(_outDir).createSync(recursive: true);
  final client = http.Client();
  try {
    for (final MapEntry(key: collection, value: credit)
        in _collections.entries) {
      final urdu = await loadHadithApiEdition(client, 'urd-$collection');
      final arabic = await loadHadithApiEdition(client, 'ara-${collection}1');
      final pack = _pack(
        collection,
        byCollection[collection] ?? const [],
        urdu: urdu,
        arabic: arabic,
        credit: credit,
      );
      final bytes = gzip.encode(utf8.encode(jsonEncode(pack.json)));
      final file = File('$_outDir/$collection.json.gz')
        ..writeAsBytesSync(bytes);
      stdout.writeln(
        '$collection: ${pack.hadiths} hadith, ${pack.books} books, '
        '${pack.chapters} chapters; Urdu for ${pack.withUrdu} '
        '(${pack.hadiths - pack.withUrdu} without)\n'
        '  ${file.path}: ${bytes.length} bytes, '
        'sha256 ${sha256.convert(bytes)}',
      );
    }
  } finally {
    client.close();
  }
}

typedef _Pack = ({
  Map<String, Object?> json,
  int hadiths,
  int books,
  int chapters,
  int withUrdu,
});

_Pack _pack(
  String collection,
  List<SunnahHadithRow> rows, {
  required HadithApiEdition urdu,
  required HadithApiEdition arabic,
  required ({String urdu, String english}) credit,
}) {
  // Books in reading order: Muslim's introduction first, then by number.
  int bookOrder(String book) => book == 'introduction' ? 0 : int.parse(book);
  rows.sort((a, b) {
    final byBook = bookOrder(a.bookNumber).compareTo(bookOrder(b.bookNumber));
    return byBook != 0
        ? byBook
        : a.ourHadithNumber.compareTo(b.ourHadithNumber);
  });

  final matcher = _UrduMatcher(collection, urdu, arabic);
  final books = <String, Map<String, Object?>>{};
  final chapters = <String, Map<String, Object?>>{};
  final hadiths = <Map<String, Object?>>[];
  var withUrdu = 0;

  for (final row in rows) {
    final book = row.bookNumber;
    final bookKey = book == 'introduction' ? '0' : book;
    final bookEntry = books[bookKey] ??= {
      'id': bookOrder(book),
      'name': urdu.sections[bookKey] ?? '',
      'count': 0,
    };
    bookEntry['count'] = (bookEntry['count']! as int) + 1;

    final chapterKey = '$bookKey:${row.babId}';
    final chapter = chapters[chapterKey] ??= {
      'id': chapters.length + 1,
      'book': bookOrder(book),
      'number': row.englishBabNumber,
      'ar': cleanArabicText(row.arabicBabName),
      'en': cleanEnglishText(row.englishBabName),
    };

    final urduText = matcher.urduFor(row);
    if (urduText != null) withUrdu++;
    hadiths.add({
      'urn': row.arabicUrn,
      'n': row.urlNumber,
      'book': bookOrder(book),
      'ch': chapter['id'],
      'ar': cleanArabicText(row.arabicText),
      'en': cleanEnglishText(row.englishText),
      'ur': ?urduText,
      'grade': row.englishGrade.trim(),
      'gradeAr': row.arabicGrade.trim(),
    });
  }

  return (
    json: {
      'format': packFormat,
      'collection': collection,
      'credits': {
        'source': 'sunnah.com',
        'english': credit.english,
        'urdu': credit.urdu,
        'urduSource': 'hadith-api@$hadithApiCommit',
      },
      'books': books.values.toList(),
      'chapters': chapters.values.toList(),
      'hadiths': hadiths,
    },
    hadiths: hadiths.length,
    books: books.length,
    chapters: chapters.length,
    withUrdu: withUrdu,
  );
}

/// Finds each hadith's Urdu in the dataset, for one collection.
class _UrduMatcher {
  _UrduMatcher(this.collection, this.urdu, this.arabic)
    : _introduction = [
        for (final r in urdu.records)
          if (r.book == 0) r,
      ];

  final String collection;
  final HadithApiEdition urdu;
  final HadithApiEdition arabic;

  /// Muslim's introduction, which the two sources number differently: its
  /// records are matched in order.
  final List<HadithApiRecord> _introduction;
  var _introductionNext = 0;

  /// The Urdu of [row], or null when the dataset has none for this exact
  /// narration. sunnah.com joins a few numbers into one record ("5641,
  /// 5642"): their translations are joined in order.
  String? urduFor(SunnahHadithRow row) {
    final ours = cleanArabicText(row.arabicText);
    final matn = arabicMatn(row.arabicText);
    if (row.bookNumber == 'introduction') return _inIntroduction(ours);

    // 1. Under its own number (every number of a joined record).
    final records = <HadithApiRecord>[];
    for (final number in row.urlNumber.split(',')) {
      final HadithApiRecord? record;
      try {
        record = urdu.byNumber[datasetNumber(collection, number.trim())];
      } on ArgumentError {
        return null;
      }
      if (record == null) return null;
      records.add(record);
    }
    if (records.every((r) => r.text.trim().isNotEmpty) &&
        _sameNarration(ours, matn, records.map(_arabicOf).join(' '))) {
      return records.map((r) => tidyUrdu(r.text)).join('\n\n');
    }

    // 2. A record or two off: the same chain and wording, nearly word for
    //    word (a matn alone is shared by sister narrations, so it is not
    //    enough here).
    if (records.length == 1) {
      for (final step in const [1, -1, 2, -2, 3, -3]) {
        final near = urdu.byIndex[records.first.index + step];
        if (near != null &&
            near.text.trim().isNotEmpty &&
            wordSimilarity(ours, _arabicOf(near)) >= 0.85) {
          return tidyUrdu(near.text);
        }
      }
    }
    return null;
  }

  String? _inIntroduction(String ours) {
    final end = (_introductionNext + 8).clamp(0, _introduction.length);
    for (var i = _introductionNext; i < end; i++) {
      final record = _introduction[i];
      if (record.text.trim().isNotEmpty &&
          wordSimilarity(ours, _arabicOf(record)) >= 0.7) {
        _introductionNext = i + 1;
        return tidyUrdu(record.text);
      }
    }
    return null;
  }

  String _arabicOf(HadithApiRecord record) =>
      arabic.byIndex[record.index]?.text ?? '';
}

/// Whether the dataset's Arabic [theirs] is the narration sunnah.com gives
/// as [ours]: it holds every word of sunnah.com's matn in order, or (with no
/// matn marked) the two texts share most of their words.
bool _sameNarration(String ours, String? matn, String theirs) {
  if (theirs.trim().isEmpty) return false;
  if (matn != null && containsMatn(theirs, matn)) return true;
  return wordSimilarity(ours, theirs) >= 0.6;
}
