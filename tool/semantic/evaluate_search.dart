// Measures smart search on real questions (eval_questions.json):
//
//   dart run tool/semantic/evaluate_search.dart [--misses]
//
// For each set, how often the first result, one of the first three, or one
// of the first ten answers the question, and the mean reciprocal rank.
// Needs build/semantic_pack/semantic-v2.bin and the files it was built from.

import 'dart:convert';
import 'dart:io';

import 'package:quran_app/core/semantic/semantic_pack.dart';
import 'package:quran_app/data/semantic/semantic_engine.dart';
import 'package:sqlite3/sqlite3.dart';

void main(List<String> args) {
  final pack = SemanticPack.parse(
    File('build/semantic_pack/semantic-v2.bin').readAsBytesSync(),
  );
  final texts = _texts();
  final sets =
      jsonDecode(File('tool/semantic/eval_questions.json').readAsStringSync())
          as Map<String, dynamic>;

  if (args.contains('--sweep')) {
    for (final meaning in [0.05, 0.1, 0.15, 0.2, 0.25, 0.3]) {
      final engine = SemanticEngine(
        pack,
        ranking: RankingWeights(meaning: meaning),
      );
      stdout.writeln(
        'meaning $meaning  '
        '${_run(engine, texts, sets['tune'] as List, misses: false)}',
      );
    }
    return;
  }
  final engine = SemanticEngine(pack);
  for (final name in ['tune', 'heldOut']) {
    final result = _run(
      engine,
      texts,
      sets[name] as List,
      misses: args.contains('--misses'),
    );
    stdout.writeln('$name: $result');
  }
}

String _run(
  SemanticEngine engine,
  Map<String, String> texts,
  List<dynamic> questions, {
  required bool misses,
}) {
  var first = 0, three = 0, ten = 0;
  var reciprocal = 0.0;
  final watch = Stopwatch()..start();
  for (final q in questions.cast<Map<String, dynamic>>()) {
    final answer = RegExp(q['answer'] as String, caseSensitive: false);
    final keys = ((q['keys'] as List?) ?? const []).cast<String>();
    final found = engine.search(
      q['q'] as String,
      sources: engine.sources,
      limit: 10,
    );
    final rank = found.hits.indexWhere(
      (h) =>
          (h.source == 'quran' && keys.contains(h.key)) ||
          answer.hasMatch(texts['${h.source}:${h.key}']!),
    );
    if (rank == 0) first++;
    if (rank >= 0 && rank < 3) three++;
    if (rank >= 0) {
      ten++;
      reciprocal += 1 / (rank + 1);
    }
    if (misses && rank != 0) {
      stdout.writeln(
        '  [${rank < 0 ? '-' : rank + 1}] ${q['q']}  '
        '→ ${engine.read(q['q'] as String).text}\n      '
        '${found.hits.take(4).map((h) => '${h.source}:${h.key}').join(', ')}',
      );
    }
  }
  final n = questions.length;
  String share(int count) => '${(100 * count / n).round()}%';
  return 'first ${share(first)}, top 3 ${share(three)}, top 10 ${share(ten)}, '
      'MRR ${(reciprocal / n).toStringAsFixed(3)} '
      '($n questions, ${watch.elapsedMilliseconds ~/ n} ms each)';
}

/// Every verse and hadith in English, a hadith with its chapter.
Map<String, String> _texts() {
  final texts = <String, String>{};
  final db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);
  for (final r in db.select(
    'SELECT a.verse_key, t.text FROM translation t JOIN ayah a '
    "ON a.id = t.ayah_id WHERE t.edition_id = 'en.sahih'",
  )) {
    texts['quran:${r['verse_key']}'] = r['text'] as String;
  }
  db.dispose();
  for (final collection in ['bukhari', 'muslim']) {
    final file = File('build/hadith_packs/$collection.json.gz');
    final pack =
        jsonDecode(utf8.decode(gzip.decode(file.readAsBytesSync())))
            as Map<String, dynamic>;
    final chapters = {
      for (final c in (pack['chapters'] as List).cast<Map<String, dynamic>>())
        c['id']: c['en'],
    };
    for (final h in (pack['hadiths'] as List).cast<Map<String, dynamic>>()) {
      texts['$collection:${h['n']}'] = '${chapters[h['ch']] ?? ''}. ${h['en']}';
    }
  }
  return texts;
}
