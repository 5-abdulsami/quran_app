import 'package:unorm_dart/unorm_dart.dart' as unorm;

import 'semantic_pack.dart';

/// SentencePiece's unigram tokenizer, as the encoder was trained with it
/// (XLM-RoBERTa's): NFKC, whitespace collapsed, each word marked with "▁",
/// then the most probable split of each word into known pieces (Viterbi).
class UnigramTokenizer {
  UnigramTokenizer(TokenizerSpec spec)
    : _unkId = spec.unkId,
      _bosId = spec.bosId,
      _eosId = spec.eosId {
    var minScore = 0.0;
    for (var id = 0; id < spec.pieces.length; id++) {
      final (piece, score) = spec.pieces[id];
      // Special tokens (`<s>`, `<unk>`, …) are never matched in text.
      if (id == _unkId || id == _bosId || id == _eosId || piece.isEmpty) {
        continue;
      }
      if (piece.startsWith('<') && piece.endsWith('>')) continue;
      _pieces[piece] = (id, score);
      if (piece.length > _maxPieceLength) _maxPieceLength = piece.length;
      if (score < minScore) minScore = score;
    }
    _unkScore = minScore - _unkPenalty;
  }

  static const _wordMark = '▁';

  /// As SentencePiece: an unknown character costs this much more than the
  /// least likely piece.
  static const _unkPenalty = 10.0;

  final int _unkId;
  final int _bosId;
  final int _eosId;
  final _pieces = <String, (int, double)>{};
  var _maxPieceLength = 1;
  late final double _unkScore;

  /// `<s>`, the pieces of [text], `</s>`: at most [maxTokens] in all.
  List<int> encode(String text, {required int maxTokens}) {
    final ids = <int>[_bosId];
    for (final word in normalize(text).split(' ')) {
      if (word.isEmpty) continue;
      ids.addAll(_split('$_wordMark$word'));
      if (ids.length >= maxTokens - 1) break;
    }
    if (ids.length > maxTokens - 1) ids.length = maxTokens - 1;
    return ids..add(_eosId);
  }

  /// NFKC with runs of whitespace (and control characters) made one space.
  /// As SentencePiece's own table, the ligature ﷲ followed by the
  /// honorific sign ؐ is the word الله alone.
  static String normalize(String text) => unorm
      .nfkc(text.replaceAll('\ufdf2\u0610', '\ufdf2'))
      .replaceAll(RegExp(r'[\s\u0000-\u001f\u007f\u200b\ufeff]+'), ' ')
      .trim();

  /// The most probable split of [word] into pieces.
  List<int> _split(String word) {
    final n = word.length;
    final best = List<double>.filled(n + 1, double.negativeInfinity);
    final from = List<int>.filled(n + 1, -1);
    final piece = List<int>.filled(n + 1, -1);
    best[0] = 0;
    for (var start = 0; start < n; start++) {
      final base = best[start];
      if (base == double.negativeInfinity) continue;
      final longest = (start + _maxPieceLength).clamp(0, n);
      var matched = false;
      for (var end = start + 1; end <= longest; end++) {
        final known = _pieces[word.substring(start, end)];
        if (known == null) continue;
        if (end == start + 1) matched = true;
        final score = base + known.$2;
        if (score > best[end]) {
          best[end] = score;
          from[end] = start;
          piece[end] = known.$1;
        }
      }
      // No piece covers this character on its own: it becomes `<unk>`.
      if (!matched && base + _unkScore > best[start + 1]) {
        best[start + 1] = base + _unkScore;
        from[start + 1] = start;
        piece[start + 1] = _unkId;
      }
    }
    final ids = <int>[];
    for (var end = n; end > 0; end = from[end]) {
      // Neighbouring unknown characters make one `<unk>`.
      if (piece[end] == _unkId && ids.isNotEmpty && ids.last == _unkId) {
        continue;
      }
      ids.add(piece[end]);
    }
    return ids.reversed.toList();
  }
}
