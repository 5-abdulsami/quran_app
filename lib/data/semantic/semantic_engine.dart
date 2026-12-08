import 'dart:typed_data';

import '../../core/semantic/query_expansion.dart';
import '../../core/semantic/semantic_pack.dart';
import '../../core/semantic/sentence_encoder.dart';
import '../../core/semantic/unigram_tokenizer.dart';
import '../../core/semantic/vector_index.dart';
import '../../domain/semantic/semantic_search.dart';

/// Answers a question from a loaded pack, synchronously: tokenize, encode,
/// then scan each source's vectors. Runs in the search isolate.
class SemanticEngine {
  SemanticEngine(SemanticPack pack)
    : _config = pack.model,
      _tokenizer = UnigramTokenizer(pack.tokenizer),
      _encoder = SentenceEncoder(pack),
      _indexes = {for (final i in pack.indexes) i.source: VectorIndex(i)};

  final EncoderConfig _config;
  final UnigramTokenizer _tokenizer;
  final SentenceEncoder _encoder;
  final Map<String, VectorIndex> _indexes;

  /// The sources the pack covers.
  Set<String> get sources => _indexes.keys.toSet();

  /// The query's vector, as the passages were encoded to be compared with:
  /// names and Roman Urdu words expanded first (see [expandQuery]).
  Float32List embed(String query) => _encoder.encode(
    _tokenizer.encode(
      '${_config.queryPrefix}${expandQuery(query)}',
      maxTokens: _config.maxTokens,
    ),
  );

  List<SemanticHit> search(
    String query, {
    required Set<String> sources,
    required int limit,
  }) {
    if (query.trim().isEmpty) return const [];
    final vector = embed(query);
    return [
      for (final source in sources)
        if (_indexes[source] case final index?)
          for (final (key, score) in index.nearest(vector, limit))
            SemanticHit(source: source, key: key, score: score),
    ];
  }
}
