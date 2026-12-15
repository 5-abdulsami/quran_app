// Step 1 of building the smart search pack: what is searched, as text.
//
//   dart run tool/semantic/prepare_passages.dart
//
// Reads assets/db/quran.db and the hadith packs (build/hadith_packs) and
// writes to build/semantic_pack:
//   passages.json  the texts to embed: {source: [[key, text], ...]}
//   corpus.json    each verse or hadith once, for the word index:
//                  {source: {keys, terms, words}}
//   arabic.json    the Arabic texts, whose letters the tokenizer must know
//
// build_semantic_pack.py turns them into the pack.

import 'dart:convert';
import 'dart:io';

import 'package:quran_app/core/semantic/lexical_terms.dart';
import 'package:quran_app/core/text/normalize.dart';
import 'package:sqlite3/sqlite3.dart';

import 'passage_text.dart';

const _out = 'build/semantic_pack';

void main() {
  final passages = <String, List<List<String>>>{};
  final corpus = <String, _Corpus>{};
  final arabic = <String>[];

  _quran(passages, corpus, arabic);
  for (final collection in ['bukhari', 'muslim']) {
    _hadith(collection, passages, corpus, arabic);
  }

  Directory(_out).createSync(recursive: true);
  void write(String name, Object json) =>
      File('$_out/$name').writeAsStringSync(jsonEncode(json));
  write('passages.json', passages);
  write('corpus.json', corpus);
  write('arabic.json', arabic);
  for (final MapEntry(:key, :value) in passages.entries) {
    stdout.writeln(
      '$key: ${corpus[key]!.keys.length} entries, ${value.length} passages',
    );
  }
}

/// One source's entries for the word index: [terms] holds each entry's
/// stems (a chapter heading's twice, as it names the subject); [words] how
/// often each English word occurs, for fixing typos.
class _Corpus {
  final keys = <String>[];
  final terms = <List<String>>[];
  final words = <String, int>{};

  void add(String key, {required String text, String heading = ''}) {
    keys.add(key);
    final headingTerms = lexicalTerms(heading);
    terms.add([...headingTerms, ...headingTerms, ...lexicalTerms(text)]);
    for (final word in lexicalWords('$heading $text')) {
      if (!hasArabicScript(word)) {
        words.update(word, (n) => n + 1, ifAbsent: () => 1);
      }
    }
  }

  Map<String, Object> toJson() => {
    'keys': keys,
    'terms': terms,
    'words': words,
  };
}

void _quran(
  Map<String, List<List<String>>> passages,
  Map<String, _Corpus> corpus,
  List<String> arabic,
) {
  final db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);
  final out = passages['quran'] = [];
  final entries = corpus['quran'] = _Corpus();
  final byEdition = {
    for (final edition in ['en.sahih', 'ur.jalandhry'])
      edition: db.select(
        'SELECT a.verse_key, a.surah_number, t.text FROM translation t '
        'JOIN ayah a ON a.id = t.ayah_id WHERE t.edition_id = ? ORDER BY a.id',
        [edition],
      ),
  };
  for (final rows in byEdition.values) {
    final verses = [
      for (final r in rows)
        (
          key: r['verse_key'] as String,
          surah: r['surah_number'] as int,
          text: (r['text'] as String).trim(),
        ),
    ];
    for (var i = 0; i < verses.length; i++) {
      if (verses[i].text.isEmpty) continue;
      out.add([verses[i].key, verseWithContext(verses, i)]);
    }
  }
  final [english, urdu] = byEdition.values.toList();
  for (var i = 0; i < english.length; i++) {
    entries.add(
      english[i]['verse_key'] as String,
      text: '${english[i]['text']} ${urdu[i]['text']}',
    );
  }
  arabic.addAll([
    for (final r in db.select('SELECT text_uthmani FROM ayah'))
      normalizeForSearch(r['text_uthmani'] as String),
  ]);
  db.dispose();
}

void _hadith(
  String collection,
  Map<String, List<List<String>>> passages,
  Map<String, _Corpus> corpus,
  List<String> arabic,
) {
  final pack =
      jsonDecode(
            utf8.decode(
              gzip.decode(
                File(
                  'build/hadith_packs/$collection.json.gz',
                ).readAsBytesSync(),
              ),
            ),
          )
          as Map<String, dynamic>;
  final chapters = {
    for (final c in (pack['chapters'] as List).cast<Map<String, dynamic>>())
      c['id']: ((c['en'] as String?) ?? '').trim(),
  };
  final out = passages[collection] = [];
  final entries = corpus[collection] = _Corpus();
  for (final h in (pack['hadiths'] as List).cast<Map<String, dynamic>>()) {
    final key = h['n'] as String;
    final heading = chapters[h['ch']] ?? '';
    final english = withoutEnglishChain((h['en'] as String?) ?? '');
    final urdu = withoutUrduChain((h['ur'] as String?) ?? '');
    arabic.add((h['ar'] as String?) ?? '');
    // "The same hadith through another chain" says nothing to search for.
    final empty = isChainOnly(english);
    entries.add(
      key,
      heading: empty ? '' : heading,
      text: empty ? '' : '$english $urdu',
    );
    if (empty) continue;
    for (final part in chunks(english)) {
      out.add([key, heading.isEmpty ? part : '$heading. $part']);
    }
    for (final part in chunks(urdu)) {
      out.add([key, part]);
    }
  }
}
