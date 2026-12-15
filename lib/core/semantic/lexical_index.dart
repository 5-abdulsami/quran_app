import 'dart:typed_data';

/// The pack's word index: for each term, the entries (verses and hadith,
/// numbered across all sources) that use it and how well it describes them.
/// Scores are worked out when the pack is built (BM25), so looking a term up
/// is one pass over its entries.
class LexicalIndex {
  LexicalIndex({
    required this.terms,
    required this.starts,
    required this.numbers,
    required this.impacts,
    required this.words,
    required this.realWords,
  }) {
    if (starts.length != terms.length + 1 ||
        numbers.length != impacts.length ||
        starts.last != numbers.length) {
      throw const FormatException('The word index is incomplete');
    }
  }

  /// Sorted by code unit.
  final List<String> terms;

  /// Where each term's run starts in [numbers] and [impacts]; one more
  /// entry marks the end.
  final Uint32List starts;
  final Uint16List numbers;

  /// BM25 scores, scaled so the pack's highest is 255.
  final Uint8List impacts;

  /// The texts' English words and how often each occurs, to fix typos with.
  final Map<String, int> words;

  /// Words that are not typos, whether or not the texts use them.
  final Set<String> realWords;

  /// How well each of [count] entries covers [query] (term → weight): 0 for
  /// none of it, about 1 for an entry that is all about every term. Rare
  /// terms count for more.
  Float32List score(Map<String, double> query, int count) {
    final scores = Float32List(count);
    var possible = 0.0;
    for (final MapEntry(key: term, value: weight) in query.entries) {
      final at = _find(term);
      if (at < 0) {
        // A word the texts never use: nothing covers it.
        possible += weight * _unknownImpact;
        continue;
      }
      var best = 0;
      for (var i = starts[at]; i < starts[at + 1]; i++) {
        if (impacts[i] > best) best = impacts[i];
        scores[numbers[i]] += weight * impacts[i];
      }
      possible += weight * best;
    }
    if (possible > 0) {
      for (var i = 0; i < count; i++) {
        scores[i] /= possible;
      }
    }
    return scores;
  }

  static const _unknownImpact = 60;

  int _find(String term) {
    var low = 0;
    var high = terms.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      final order = terms[mid].compareTo(term);
      if (order == 0) return mid;
      if (order < 0) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return -1;
  }
}
