// Fetches the Urdu word-by-word meanings of the whole Quran from Quran.com
// ("Urdu wbw translation", by Quran.com) into assets/wbw/ur/SSS.json, one
// file per surah, which the app bundles: the app itself never calls the API.
//
// Usage (from the quran_app directory):
//   dart run tool/fetch_word_meanings.dart
//
// Each file maps an ayah number to its words in order, each word as
// [Arabic (Uthmani), Urdu meaning]. Only words are kept: verse-end numbers
// are not. Text is stored as the API gives it, trimmed, with
// whitespace runs folded to one space, and any HTML tags and stray
// direction marks removed; a few meanings are tidied further (see [_clean]).
// 280 words have no meaning of their own: the
// source gives it with a neighbouring word (e.g. مِن in مِنۢ بَعْدِ).
//
// API responses are cached in tool/cache/quran-com-wbw/ (git-ignored), so a
// re-run is offline and deterministic.

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:unorm_dart/unorm_dart.dart' as unorm;

const _api = 'https://api.quran.com/api/v4';
const _cache = 'tool/cache/quran-com-wbw';
const _out = 'assets/wbw/ur';

/// Verses per surah (from the mushaf); a fetched surah must have them all.
const _ayahCounts = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, //
  111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
  54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
  49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
  28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30,
  20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4,
  5, 6,
];

Future<void> main() async {
  Directory(_cache).createSync(recursive: true);
  Directory(_out).createSync(recursive: true);
  final client = http.Client();
  var words = 0;
  try {
    for (var surah = 1; surah <= 114; surah++) {
      final verses = <String, List<List<String>>>{};
      for (var page = 1; ; page++) {
        final body = await _get(
          client,
          '$_api/verses/by_chapter/$surah?language=ur&words=true'
              '&word_fields=text_uthmani&per_page=50&page=$page',
          '$_cache/${surah.toString().padLeft(3, '0')}-$page.json',
        );
        final json = jsonDecode(body) as Map<String, dynamic>;
        for (final verse
            in (json['verses'] as List).cast<Map<String, dynamic>>()) {
          verses['${verse['verse_number']}'] = [
            for (final word
                in (verse['words'] as List).cast<Map<String, dynamic>>())
              if (word['char_type_name'] == 'word')
                [
                  _unmarked(word['text_uthmani'] as String).trim(),
                  _clean((word['translation'] as Map)['text'] as String? ?? ''),
                ],
          ];
        }
        final next = (json['pagination'] as Map)['next_page'];
        if (next == null) break;
      }
      final expected = _ayahCounts[surah - 1];
      if (verses.length != expected ||
          verses.values.any((w) => w.isEmpty || w.any((p) => p[0].isEmpty))) {
        throw StateError('surah $surah: ${verses.length} of $expected verses');
      }
      words += verses.values.fold(0, (n, w) => n + w.length);
      File(
        '$_out/${surah.toString().padLeft(3, '0')}.json',
      ).writeAsStringSync(jsonEncode(verses));
    }
  } finally {
    client.close();
  }
  stdout.writeln('Wrote 114 surahs, $words words, to $_out/.');
}

Future<String> _get(http.Client client, String url, String cachePath) async {
  final cached = File(cachePath);
  if (cached.existsSync()) return cached.readAsStringSync();
  for (var attempt = 1; ; attempt++) {
    final response = await client.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final body = utf8.decode(response.bodyBytes);
      cached.writeAsStringSync(body);
      return body;
    }
    if (attempt == 3) {
      throw HttpException('${response.statusCode} for $url');
    }
    await Future<void>.delayed(Duration(seconds: attempt * 2));
  }
}

/// An Urdu meaning, tidied: no HTML; no Quranic pause marks (a few meanings
/// carry the mark that follows the Arabic word, which is not Urdu); Arabic
/// presentation-form letters as the plain letters they are (ﻇ as ظ).
String _clean(String text) => _unmarked(text.replaceAll(RegExp('<[^>]*>'), ''))
    .replaceAll(RegExp('[ۖ-ۭ]'), '')
    .replaceAllMapped(RegExp('[ﭐ-﷿ﹰ-ﻼ]'), (m) => unorm.nfkc(m[0]!))
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Without stray direction marks: the app sets the direction itself.
String _unmarked(String text) =>
    text.replaceAll(RegExp('[\u200E\u200F\u202A-\u202E\u2066-\u2069]'), '');
