// Fills in the Urdu of every daily hadith HadeethEnc does not translate,
// from the standard Urdu translations of the two Sahihs:
//   - Sahih al-Bukhari: Maulana Muhammad Dawood Raz;
//   - Sahih Muslim: Sultan Mahmood Jalalpuri.
// Writes tool/daily/translations/{bukhari_dawood_raz,muslim_jalalpuri}_ur.json,
// which tool/build_daily_content.dart then bundles.
//
// Usage (from the quran_app directory), after tool/fetch_hadeethenc.dart:
//   dart run tool/fetch_sahihayn_urdu.dart
//
// The texts come from the hadith-api dataset (github.com/fawazahmed0/
// hadith-api, Unlicense), pinned to one commit so a re-run gives the same
// output, and cached in tool/cache/hadith-api/ (git-ignored).
//
// A translation is accepted for one of our hadith only if the dataset's
// Arabic under the same number contains every word of our matn, in order
// (see containsMatn), so the Urdu is always of the narration we cite.
// HadeethEnc stays first wherever it matches: its entries are skipped here.
//
// Texts are used as published. The only changes are
//   - an excerpt, for Bukhari: the chain of narrators is shortened to begin
//     at the Companion (tool/daily/urdu_excerpts.json says where); and
//   - typography: spacing around punctuation, quotation marks set as ”…“,
//     a quotation the dataset leaves open closed, and stray invisible
//     characters removed.
// Every output is checked to have exactly the words of the published text
// between its start and end.

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'src/matn.dart';

const _commit = 'df57907be35291c91ad6a6691180e22ca9920784';
const _cdn =
    'https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@$_commit/editions';
const _cacheDir = 'tool/cache/hadith-api/$_commit';
const _contentPath = 'assets/daily/daily_content.json';
const _excerptsPath = 'tool/daily/urdu_excerpts.json';
const _translationsDir = 'tool/daily/translations';
const _hadeethEncPath = '$_translationsDir/hadeethenc_ur.json';

/// One Sahih's Urdu translation.
class UrduTranslation {
  const UrduTranslation({
    required this.collection,
    required this.source,
    required this.file,
    required this.needsExcerpt,
  });

  final String collection;

  /// The credit shown under each hadith.
  final String source;
  final String file;

  /// Whether the translation carries the whole chain of narrators, so every
  /// hadith needs an excerpt.
  final bool needsExcerpt;
}

const translations = [
  UrduTranslation(
    collection: 'bukhari',
    source: 'Urdu translation: Maulana Muhammad Dawood Raz',
    file: 'bukhari_dawood_raz_ur.json',
    needsExcerpt: true,
  ),
  UrduTranslation(
    collection: 'muslim',
    source: 'Urdu translation: Sultan Mahmood Jalalpuri',
    file: 'muslim_jalalpuri_ur.json',
    needsExcerpt: false,
  ),
];

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('Run this from the quran_app directory.');
    exitCode = 64;
    return;
  }
  final content = _json(_contentPath) as Map;
  final ours = {
    for (final h in content['hadiths'] as List)
      '${(h as Map)['collection']}:${h['number']}': h['arabic'] as String,
  };
  final fromHadeethEnc = File(_hadeethEncPath).existsSync()
      ? ((_json(_hadeethEncPath) as Map)['hadiths'] as Map).keys.toSet()
      : const <Object?>{};
  final excerpts = {
    for (final MapEntry(:key, :value) in (_json(_excerptsPath) as Map).entries)
      if (!(key as String).startsWith(r'$'))
        key: Excerpt.fromJson(value as Map),
  };

  final client = http.Client();
  final errors = <String>[];
  try {
    for (final translation in translations) {
      final urdu = await _edition(client, 'urd-${translation.collection}');
      final arabic = await _edition(client, 'ara-${translation.collection}1');
      final output = <String, Object?>{};

      for (final MapEntry(key: ref, value: matn) in ours.entries) {
        final [collection, number] = ref.split(':');
        if (collection != translation.collection ||
            fromHadeethEnc.contains(ref)) {
          continue;
        }
        final record = urdu.byNumber[datasetNumber(collection, number)];
        if (record == null) {
          errors.add('$ref: not in urd-$collection');
          continue;
        }
        final arabicText = arabic.byIndex[record.index]?.text ?? '';
        if (!containsMatn(arabicText, matn)) {
          errors.add('$ref: the Arabic under this number is another narration');
          continue;
        }
        final excerpt = excerpts[ref];
        if (excerpt?.from == null && translation.needsExcerpt) {
          errors.add('$ref: needs an excerpt in $_excerptsPath');
          continue;
        }
        try {
          output[ref] = {
            'number': record.number,
            'text': urduForDisplay(record.text, excerpt),
          };
        } on FormatException catch (e) {
          errors.add('$ref: ${e.message}');
        }
      }

      final file = File('$_translationsDir/${translation.file}');
      await file.writeAsString(
        '${const JsonEncoder.withIndent('  ').convert({r'$comment': 'Generated by tool/fetch_sahihayn_urdu.dart from '
            'hadith-api@$_commit. Do not edit.', 'source': translation.source, 'language': 'ur', 'hadiths': output})}\n',
      );
      stdout.writeln('Wrote ${file.path}: ${output.length} hadith.');
    }
  } finally {
    client.close();
  }

  final unused = excerpts.keys.where(
    (ref) => fromHadeethEnc.contains(ref) || !ours.containsKey(ref),
  );
  for (final ref in unused) {
    stdout.writeln('Note: the excerpt for $ref is not used.');
  }
  if (errors.isNotEmpty) {
    stderr
      ..writeln('${errors.length} problems:')
      ..writeAll(errors.map((e) => '  - $e'), '\n')
      ..writeln();
    exitCode = 1;
  }
}

/// Which part of a published translation the card shows.
class Excerpt {
  const Excerpt({this.from, this.to, this.spacing = const {}});

  factory Excerpt.fromJson(Map<Object?, Object?> json) => Excerpt(
    from: json['from'] as String?,
    to: json['to'] as String?,
    spacing: {
      for (final MapEntry(:key, :value)
          in ((json['spacing'] as Map?) ?? const {}).entries)
        key as String: value as String,
    },
  );

  /// The first words kept; the start of the text when null.
  final String? from;

  /// The last words kept; the end of the text when null.
  final String? to;

  /// Words the edition splits or runs together, respaced ("فر ما یا" ->
  /// "فرمایا"). Only spaces may change.
  final Map<String, String> spacing;
}

/// The dataset's number for one of ours: Bukhari's are the same; Muslim's
/// sub-narration letter becomes a two-digit fraction ("2564c" -> "2564.03").
String datasetNumber(String collection, String number) {
  final match = RegExp(r'^(\d+)([a-z]?)$').firstMatch(number);
  if (match == null) throw ArgumentError.value(number, 'number');
  final [base, letter] = [match.group(1)!, match.group(2)!];
  if (collection != 'muslim' || letter.isEmpty) return base;
  final index = letter.codeUnitAt(0) - 'a'.codeUnitAt(0) + 1;
  return '$base.${index.toString().padLeft(2, '0')}';
}

/// [text] as the card shows it: [excerpt] of it, typeset (see
/// [tidyUrdu]). Throws a [FormatException] if the excerpt's anchors are not
/// each found exactly once, or if typesetting changed a word.
String urduForDisplay(String text, Excerpt? excerpt) {
  final clean = _withoutInvisibles(text);
  final start = switch (excerpt?.from) {
    final from? => _onlyIndex(clean, from),
    null => 0,
  };
  final end = switch (excerpt?.to) {
    final to? => _onlyIndex(clean, to) + to.length,
    null => clean.length,
  };
  if (end <= start) throw const FormatException('"to" comes before "from"');
  final published = clean.substring(start, end);
  var respaced = published;
  for (final MapEntry(key: wrong, value: right)
      in (excerpt?.spacing ?? const <String, String>{}).entries) {
    _onlyIndex(respaced, wrong);
    if (wrong.replaceAll(' ', '') != right.replaceAll(' ', '')) {
      throw FormatException('"$wrong" -> "$right" changes more than spaces');
    }
    respaced = respaced.replaceFirst(wrong, right);
  }
  final display = tidyUrdu(respaced);
  if (_letters(display) != _letters(published)) {
    throw const FormatException('typesetting changed the words');
  }
  return display;
}

int _onlyIndex(String text, String anchor) {
  final first = text.indexOf(anchor);
  if (first < 0) throw FormatException('"$anchor" is not in the text');
  if (text.indexOf(anchor, first + 1) >= 0) {
    throw FormatException('"$anchor" occurs more than once');
  }
  return first;
}

const _open = '\u201D'; // ” opens an Urdu quotation
const _close = '\u201C'; // “ closes it

/// Typesets an Urdu translation without touching its words: one space
/// between words, none before punctuation or inside brackets and
/// quotation marks, quotations set as ”…“, and a quotation left open at the
/// end closed.
String tidyUrdu(String text) {
  var t = _withoutInvisibles(text)
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      // Paired single quotes as some editions write them: ’’ … ‘ ‘.
      .replaceAll('\u2018 \u2018', '\u2018\u2018')
      .replaceAll('\u2019\u2019', _open)
      .replaceAll('\u2018\u2018', _close)
      // Leading punctuation left over from the edition's layout.
      .replaceFirst(RegExp('^[\u06D4\u060C.,: ]+'), '');

  // Straight quotes alternate: open, close, open, ...
  var open = true;
  t = t.replaceAllMapped('"', (_) {
    final mark = open ? _open : _close;
    open = !open;
    return mark;
  });

  t = t
      .replaceAllMapped(
        RegExp('\\s+([\u060C\u06D4\u061F:!?.,)\\]$_close])'),
        (m) => m[1]!,
      )
      .replaceAllMapped(RegExp('([(\\[$_open])\\s+'), (m) => m[1]!);

  final opened = _open.allMatches(t).length;
  final closed = _close.allMatches(t).length;
  if (opened == closed + 1) t = '$t$_close';
  return t;
}

/// Zero-width and direction marks: invisible, so never part of a word as
/// shown, and banned from the source tree (tool/check_invisible_chars.dart).
String _withoutInvisibles(String text) => text.replaceAll(
  RegExp('[\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]'),
  '',
);

String _letters(String text) =>
    text.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

Object? _json(String path) => jsonDecode(File(path).readAsStringSync());

/// One dataset record.
class _Record {
  const _Record(this.index, this.number, this.text);

  /// Position in the edition, shared by its other-language editions.
  final num index;

  /// The book's own number ("2564.03").
  final String number;
  final String text;
}

class _Edition {
  _Edition(List<_Record> records)
    : byNumber = {for (final r in records) r.number: r},
      byIndex = {for (final r in records) r.index: r};

  final Map<String, _Record> byNumber;
  final Map<num, _Record> byIndex;
}

Future<_Edition> _edition(http.Client client, String name) async {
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
  return _Edition([
    for (final h in body['hadiths'] as List)
      _Record(
        (h as Map)['hadithnumber'] as num,
        _bookNumber(h['arabicnumber'] ?? h['hadithnumber']),
        h['text'] as String,
      ),
  ]);
}

/// The dataset writes a number as 13, 2564.03 or "11.01".
String _bookNumber(Object? value) => switch (value) {
  final int i => '$i',
  final num n when n == n.roundToDouble() => '${n.toInt()}',
  final num n => n.toStringAsFixed(2),
  _ => '$value',
};
