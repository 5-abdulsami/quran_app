// The hadith-api dataset (github.com/fawazahmed0/hadith-api, Unlicense):
// one JSON file per edition (a collection in one language), pinned to one
// commit so a re-run gives the same output, and cached in
// tool/cache/hadith-api/ (git-ignored).

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const hadithApiCommit = 'df57907be35291c91ad6a6691180e22ca9920784';
const _cdn =
    'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@$hadithApiCommit/editions';
const _cacheDir = 'tool/cache/hadith-api/$hadithApiCommit';

/// One record of an edition.
class HadithApiRecord {
  const HadithApiRecord(this.index, this.number, this.text, {this.book = -1});

  /// Position in the edition, shared by its other-language editions.
  final num index;

  /// The book's own number ("13", "2564.03").
  final String number;
  final String text;

  /// The book it belongs to (0 is Muslim's introduction).
  final int book;
}

/// One edition: its records, and the collection's section (book) names.
class HadithApiEdition {
  HadithApiEdition(this.records, this.sections)
    : byNumber = {for (final r in records) r.number: r},
      byIndex = {for (final r in records) r.index: r};

  /// Every record, in the edition's order.
  final List<HadithApiRecord> records;

  final Map<String, HadithApiRecord> byNumber;
  final Map<num, HadithApiRecord> byIndex;

  /// Book names (English), by book number.
  final Map<String, String> sections;
}

/// Edition [name] ("urd-bukhari", "ara-muslim1"), from the cache or the CDN.
Future<HadithApiEdition> loadHadithApiEdition(
  http.Client client,
  String name,
) async {
  final cache = File('$_cacheDir/$name.json');
  if (!cache.existsSync()) {
    final response = await client.get(
      Uri.parse('$_cdn/$name.min.json'),
      headers: {'User-Agent': 'quran-app-build-tool'},
    );
    if (response.statusCode != 200) {
      throw HttpException('${response.statusCode} for $name');
    }
    await cache.parent.create(recursive: true);
    await cache.writeAsBytes(response.bodyBytes);
  }
  final body = jsonDecode(await cache.readAsString()) as Map;
  final metadata = body['metadata'] as Map? ?? const {};
  return HadithApiEdition(
    [
      for (final h in body['hadiths'] as List)
        HadithApiRecord(
          (h as Map)['hadithnumber'] as num,
          _bookNumber(h['arabicnumber'] ?? h['hadithnumber']),
          h['text'] as String,
          book: ((h['reference'] as Map?)?['book'] as num?)?.toInt() ?? -1,
        ),
    ],
    {
      for (final MapEntry(:key, :value)
          in ((metadata['sections'] as Map?) ?? const {}).entries)
        '$key': '$value',
    },
  );
}

/// The dataset writes a number as 13, 2564.03 or "11.01".
String _bookNumber(Object? value) => switch (value) {
  final int i => '$i',
  final num n when n == n.roundToDouble() => '${n.toInt()}',
  final num n => n.toStringAsFixed(2),
  _ => '$value',
};

/// sunnah.com's number as the dataset writes it: Bukhari's are the same;
/// Muslim's sub-narration letter becomes a two-digit fraction
/// ("2564c" -> "2564.03").
String datasetNumber(String collection, String number) {
  final match = RegExp(r'^(\d+)([a-z]?)$').firstMatch(number);
  if (match == null) throw ArgumentError.value(number, 'number');
  final [base, letter] = [match.group(1)!, match.group(2)!];
  if (collection != 'muslim' || letter.isEmpty) return base;
  final index = letter.codeUnitAt(0) - 'a'.codeUnitAt(0) + 1;
  return '$base.${index.toString().padLeft(2, '0')}';
}
