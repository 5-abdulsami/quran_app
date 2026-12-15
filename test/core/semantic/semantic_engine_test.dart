import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/semantic/semantic_pack.dart';
import 'package:quran_app/core/semantic/sentence_encoder.dart';
import 'package:quran_app/core/semantic/unigram_tokenizer.dart';
import 'package:quran_app/core/semantic/vector_index.dart';
import 'package:quran_app/data/semantic/semantic_engine.dart';

import 'tiny_pack.dart';

SemanticPack _pack({void Function(TinyPackBuilder)? indexes}) {
  final builder = TinyPackBuilder(pieces: tinyPieces)..encoder();
  indexes?.call(builder);
  return SemanticPack.parse(builder.build());
}

double _dot(Float32List a, Float32List b) {
  var sum = 0.0;
  for (var i = 0; i < a.length; i++) {
    sum += a[i] * b[i];
  }
  return sum;
}

void main() {
  group('UnigramTokenizer', () {
    final tokenizer = UnigramTokenizer(_pack().tokenizer);
    int id(String piece) => tinyPieces.indexWhere((p) => p.$1 == piece);

    test('takes the most probable split, between <s> and </s>', () {
      expect(tokenizer.encode('who killed', maxTokens: 16), [
        0,
        id('▁who'),
        id('▁killed'),
        2,
      ]);
      expect(tokenizer.encode('jalut', maxTokens: 16), [
        0,
        id('▁jal'),
        id('ut'),
        2,
      ]);
    });

    test('collapses whitespace and applies NFKC', () {
      expect(
        tokenizer.encode('  who \n\t killed ', maxTokens: 16),
        tokenizer.encode('who killed', maxTokens: 16),
      );
      // Full-width letters are their ASCII selves after NFKC.
      expect(
        tokenizer.encode('ｗｈｏ', maxTokens: 16),
        tokenizer.encode('who', maxTokens: 16),
      );
    });

    test('makes one <unk> of neighbouring unknown characters', () {
      expect(tokenizer.encode('zzz', maxTokens: 16), [0, id('▁'), 3, 2]);
    });

    test('never exceeds maxTokens, and always ends with </s>', () {
      final ids = tokenizer.encode('who killed ' * 20, maxTokens: 6);
      expect(ids, hasLength(6));
      expect(ids.first, 0);
      expect(ids.last, 2);
    });
  });

  group('SemanticPack', () {
    test('rejects a file that is not a pack', () {
      expect(
        () => SemanticPack.parse(Uint8List.fromList(List.filled(32, 1))),
        throwsFormatException,
      );
    });

    test('rejects a format it does not read', () {
      final bytes = (TinyPackBuilder(
        pieces: tinyPieces,
      )..encoder()).build(format: 99);
      expect(() => SemanticPack.parse(bytes), throwsFormatException);
    });

    test('restores int8 rows with their scale', () {
      final word = _pack().tensor<QuantizedMatrix>('embeddings.word');
      final row = Float32List(word.cols);
      word.restoreRow(5, row);
      for (var i = 0; i < word.cols; i++) {
        expect(
          row[i],
          closeTo(word.values[5 * word.cols + i] * word.scales[5], 1e-7),
        );
      }
    });
  });

  group('SentenceEncoder', () {
    final pack = _pack();
    final encoder = SentenceEncoder(pack);

    test('gives a unit vector, the same every time', () {
      final ids = [0, 5, 6, 2];
      final a = encoder.encode(ids);
      expect(a, hasLength(pack.model.hidden));
      expect(_dot(a, a), closeTo(1, 1e-5));
      expect(encoder.encode(ids), a);
    });

    test('tells different sentences apart', () {
      final a = encoder.encode([0, 5, 6, 2]);
      final b = encoder.encode([0, 12, 2]);
      expect(_dot(a, b), lessThan(0.9999));
    });

    test('refuses more tokens than its positions', () {
      expect(
        () => encoder.encode(List.filled(pack.model.maxTokens + 1, 4)),
        throwsRangeError,
      );
    });
  });

  group('VectorIndex', () {
    /// [v] padded with zeros to the pack's 16 dimensions, unit length.
    Float32List unit(List<double> v) {
      final norm = math.sqrt(v.fold<double>(0, (s, x) => s + x * x));
      return Float32List.fromList([
        for (var i = 0; i < 16; i++) i < v.length ? v[i] / norm : 0,
      ]);
    }

    test('ranks by cosine, and a key scores its best row', () {
      final pack = _pack(
        indexes: (b) => b.index('quran', [
          ('1:1', unit([1, 0, 0, 0, 0, 0, 0, 0])),
          ('2:251', unit([0, 1, 0, 0, 0, 0, 0, 0])),
          ('2:251', unit([0.9, 0.1, 0, 0, 0, 0, 0, 0])),
          ('3:1', unit([0, 0, 1, 0, 0, 0, 0, 0])),
        ]),
      );
      final scores = Float32List(pack.entries.length);
      VectorIndex(
        pack.indexes.single,
      ).scoreInto(scores, unit([1, 0.05, 0, 0, 0, 0, 0, 0]));
      expect(
        [for (final (_, key) in pack.entries) key],
        ['1:1', '2:251', '3:1'],
      );
      expect(scores[0], greaterThan(scores[1]));
      expect(scores[1], greaterThan(0.9), reason: 'its better row');
      expect(scores[1], greaterThan(scores[2]));
    });
  });

  group('SemanticEngine', () {
    final probe = SemanticEngine(_pack());

    /// Every passage means the same to the model, so words decide.
    SemanticEngine engineFor(Map<String, Map<String, String>> sources) =>
        SemanticEngine(
          _pack(
            indexes: (b) {
              final vector = probe.embed('patience');
              for (final MapEntry(key: source, value: texts)
                  in sources.entries) {
                b.index(source, [
                  for (final key in texts.keys) (key, vector),
                ], texts: texts);
              }
            },
          ),
        );

    test('finds the passage closest in meaning first', () {
      final engine = SemanticEngine(
        _pack(
          indexes: (b) => b.index('quran', [
            ('2:153', probe.embed('patience')),
            ('2:251', probe.embed(probe.read('who killed jalut').text)),
          ]),
        ),
      );
      final found = engine.search(
        'who killed jalut',
        sources: {'quran'},
        limit: 2,
      );
      expect(found.hits.first.key, '2:251');
    });

    test('ranks verses and hadith in one list, best first', () {
      final engine = engineFor({
        'quran': {'1:1': 'praise and mercy', '2:60': 'twelve springs of water'},
        'bukhari': {'5921': 'shaving the head leaving a tuft of hair'},
      });
      List<String> found(String q) => [
        for (final h
            in engine.search(q, sources: engine.sources, limit: 10).hits)
          '${h.source}:${h.key}',
      ];
      expect(found('shaving hair').first, 'bukhari:5921');
      expect(found('springs of water').first, 'quran:2:60');
    });

    test('searches only the sources asked for', () {
      final engine = engineFor({
        'quran': {'1:1': 'mercy'},
        'bukhari': {'1': 'intentions'},
      });
      final found = engine.search(
        'intentions',
        sources: {'quran', 'muslim'},
        limit: 5,
      );
      expect(found.hits.map((h) => h.source), ['quran']);
      expect(
        engine.search('   ', sources: engine.sources, limit: 5).hits,
        isEmpty,
      );
    });

    test('shows one of a hadith\'s lettered narrations', () {
      final engine = engineFor({
        'muslim': {'2120a': 'forbade qaza', '2120b': 'qaza', '2121a': 'roads'},
      });
      final found = engine.search('qaza', sources: {'muslim'}, limit: 5);
      expect(found.hits, hasLength(2));
      expect(found.hits.first.key, startsWith('2120'));
    });

    test('puts the kind of text asked for first', () {
      final engine = engineFor({
        'quran': {'2:153': 'patience'},
        'bukhari': {'1469': 'patience'},
      });
      String first(String q) => engine
          .search(q, sources: engine.sources, limit: 1)
          .hits
          .single
          .source;
      expect(first('hadith about patience'), 'bukhari');
      expect(first('verse about patience'), 'quran');
    });

    test('fixes typos, and says what it searched for', () {
      final engine = engineFor({
        'quran': {'2:153': 'seek help through patience', '1:1': 'praise'},
      });
      final found = engine.search('pateince', sources: {'quran'}, limit: 2);
      expect(found.hits.first.key, '2:153');
      expect(found.corrected, 'patience');
      expect(
        engine.search('patience', sources: {'quran'}, limit: 2).corrected,
        isNull,
      );
    });
  });
}
