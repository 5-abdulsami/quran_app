import 'dart:math' as math;
import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../../core/semantic/lexical_terms.dart';
import '../../core/semantic/question.dart';
import '../../core/semantic/semantic_pack.dart';
import '../../core/semantic/sentence_encoder.dart';
import '../../core/semantic/unigram_tokenizer.dart';
import '../../core/semantic/vector_index.dart';
import '../../core/text/spelling.dart';
import '../../domain/semantic/semantic_search.dart';

/// How much each signal counts in an entry's score, next to the share of
/// the question's words it covers (0..1). Set by measuring
/// (tool/semantic/evaluate_search.dart).
@immutable
class RankingWeights {
  const RankingWeights({this.meaning = 0.12, this.askedFor = 10});

  /// For each standard deviation an entry's meaning is closer to the
  /// question than the average entry's.
  final double meaning;

  /// For being of the kind the question asks for ("hadith about…"): enough
  /// to come before everything that is not.
  final double askedFor;
}

/// Answers a question from a loaded pack, synchronously. Every verse and
/// hadith gets one score, from how close its meaning is (the encoder) and
/// how many of the question's words it uses (the word index), so the best
/// answer comes first wherever it is from. Runs in the search isolate.
class SemanticEngine {
  SemanticEngine(SemanticPack pack, {this.ranking = const RankingWeights()})
    : _pack = pack,
      _tokenizer = UnigramTokenizer(pack.tokenizer),
      _encoder = SentenceEncoder(pack),
      _indexes = [for (final i in pack.indexes) VectorIndex(i)];

  final RankingWeights ranking;
  final SemanticPack _pack;
  final UnigramTokenizer _tokenizer;
  final SentenceEncoder _encoder;
  final List<VectorIndex> _indexes;

  late final _spelling = SpellingCorrector(_pack.lexical.words);

  /// The stems of every real word, so a form of one ("trimming") is not
  /// taken for a typo either.
  late final Set<String> _realStems = {
    for (final word in _pack.lexical.realWords) lexicalStem(word),
    for (final word in _pack.lexical.words.keys) lexicalStem(word),
  };

  bool _isRealWord(String word) =>
      _pack.lexical.realWords.contains(word) ||
      _realStems.contains(lexicalStem(word));

  /// The sources the pack covers.
  Set<String> get sources => {for (final i in _indexes) i.source};

  /// [query] as the search understands it.
  Question read(String query) =>
      Question.read(query, spelling: _spelling, isRealWord: _isRealWord);

  /// [text]'s vector, as the passages were encoded to be compared with.
  Float32List embed(String text) => _encoder.encode(
    _tokenizer.encode(
      '${_pack.model.queryPrefix}$text',
      maxTokens: _pack.model.maxTokens,
    ),
  );

  SemanticAnswer search(
    String query, {
    required Set<String> sources,
    required int limit,
  }) {
    if (query.trim().isEmpty) return const SemanticAnswer([]);
    final question = read(query);
    final entries = _pack.entries;

    final meaning = Float32List(entries.length);
    final vector = embed(question.text);
    for (final index in _indexes) {
      if (sources.contains(index.source)) index.scoreInto(meaning, vector);
    }
    final words = _pack.lexical.score(question.terms, entries.length);

    // The model's scores sit in a narrow band that moves with the question:
    // what tells is how far above the rest an entry stands.
    final (mean, deviation) = _spread(meaning);
    final ranked = <(int, double)>[];
    for (var i = 0; i < entries.length; i++) {
      if (meaning[i] <= 0) continue;
      final above = deviation == 0 ? 0.0 : (meaning[i] - mean) / deviation;
      final isVerse = entries[i].$1 == SemanticSources.quran;
      final asked = switch (question.askedFor) {
        AskedFor.anything => false,
        AskedFor.verses => isVerse,
        AskedFor.hadith => !isVerse,
      };
      ranked.add((
        i,
        words[i] + above * ranking.meaning + (asked ? ranking.askedFor : 0),
      ));
    }
    ranked.sort((a, b) => b.$2.compareTo(a.$2));

    // Narrations of one hadith ("2120a", "2120b") stand together in the
    // book; the best speaks for them here.
    final seen = <(String, String)>{};
    final hits = <SemanticHit>[];
    for (final (i, score) in ranked) {
      if (hits.length == limit) break;
      final (source, key) = entries[i];
      if (source != SemanticSources.quran &&
          !seen.add((source, key.replaceFirst(_narration, '')))) {
        continue;
      }
      hits.add(SemanticHit(source: source, key: key, score: score));
    }
    return SemanticAnswer(hits, corrected: question.corrected);
  }

  static final _narration = RegExp(r'(?<=\d)[a-z](?:\s*,.*)?$');

  /// The mean and standard deviation of the positive [scores].
  static (double, double) _spread(Float32List scores) {
    var n = 0;
    var sum = 0.0, squares = 0.0;
    for (final s in scores) {
      if (s <= 0) continue;
      n++;
      sum += s;
      squares += s * s;
    }
    if (n == 0) return (0, 0);
    final mean = sum / n;
    return (mean, math.sqrt(math.max(0, squares / n - mean * mean)));
  }
}
