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
      final index = VectorIndex(pack.indexes.single);
      final hits = index.nearest(unit([1, 0.05, 0, 0, 0, 0, 0, 0]), 2);
      expect([for (final (key, _) in hits) key], ['1:1', '2:251']);
      expect(hits.first.$2, greaterThan(hits.last.$2));
    });
  });

  group('SemanticEngine', () {
    test('finds the passage a question was encoded from first', () {
      // The index holds the engine's own vectors for a few texts, so each
      // text must find itself.
      final probe = SemanticEngine(_pack());
      const texts = {'2:251': 'who killed jalut', '2:153': 'patience'};
      final pack = _pack(
        indexes: (b) => b
          ..index('quran', [
            for (final MapEntry(:key, :value) in texts.entries)
              (key, probe.embed(value)),
          ])
          ..index('bukhari', [('1', probe.embed('patience'))]),
      );
      final engine = SemanticEngine(pack);

      final hits = engine.search(
        'who killed jalut',
        sources: {'quran'},
        limit: 2,
      );
      expect(hits.first.key, '2:251');
      expect(hits.every((h) => h.source == 'quran'), isTrue);

      expect(
        engine.search('patience', sources: {'bukhari', 'muslim'}, limit: 5),
        [isA<Object>()],
        reason: 'only the sources asked for, and only those the pack has',
      );
      expect(engine.search('   ', sources: {'quran'}, limit: 5), isEmpty);
    });
  });
}
