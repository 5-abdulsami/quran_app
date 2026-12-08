// How well a text matches a search: the same ranking for verses and hadith.

import 'search_terms.dart';

/// A match's rank: lower is better. Compare with [compareTo].
///
/// [tier] 0: the whole query as a phrase (several words, in order);
/// 1: every term as a whole word ("pray" in "pray", not only "prayer");
/// 2: every term, some only as part of a word.
/// [span]: the fewest words of text that hold every term (closer is better).
typedef MatchRank = ({int tier, int span});

extension MatchRankOrder on MatchRank {
  int compareTo(MatchRank other) => tier != other.tier
      ? tier.compareTo(other.tier)
      : span.compareTo(other.span);

  /// The better of this and [other].
  MatchRank best(MatchRank other) => compareTo(other) <= 0 ? this : other;
}

/// The rank of [folded] (a `text_search` value) for [terms], whose folded
/// query is [phrase].
MatchRank rankMatch(String folded, String phrase, List<SearchTerm> terms) {
  final words = folded.split(' ');
  final positions = [
    for (final term in terms)
      [
        for (final (i, word) in words.indexed)
          if (term.matches(word)) i,
      ],
  ];
  final int tier;
  if (terms.length > 1 && ' $folded '.contains(' $phrase ')) {
    tier = 0;
  } else if (terms.every((t) => words.any(t.isWholeWord))) {
    tier = 1;
  } else {
    tier = 2;
  }
  return (tier: tier, span: _minimalSpan(positions));
}

/// Smallest window (in words) containing one position from every list.
int _minimalSpan(List<List<int>> positions) {
  if (positions.any((p) => p.isEmpty)) return 1 << 20;
  if (positions.length == 1) return 1;
  final events = [
    for (final (term, list) in positions.indexed)
      for (final p in list) (pos: p, term: term),
  ]..sort((a, b) => a.pos.compareTo(b.pos));
  final counts = List.filled(positions.length, 0);
  var covered = 0;
  var best = 1 << 20;
  var left = 0;
  for (final event in events) {
    if (counts[event.term]++ == 0) covered++;
    while (covered == positions.length) {
      final start = events[left];
      final width = event.pos - start.pos + 1;
      if (width < best) best = width;
      if (--counts[start.term] == 0) covered--;
      left++;
    }
  }
  return best;
}
