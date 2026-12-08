// "Did you mean": fixes a misspelled search ("pateince", "sabar") with the
// words the texts themselves use.

import 'normalize.dart';
import 'roman_urdu.dart';
import 'search_terms.dart';

/// Corrects query words to the closest word of a vocabulary: the words of
/// the texts being searched, with how often each occurs.
class SpellingCorrector {
  factory SpellingCorrector(Map<String, int> frequencies) {
    final words = {
      ...frequencies,
      // Roman Urdu spellings are corrected to as well ("sabar" → "sabr"),
      // as if common: they are what readers type.
      for (final (romans, _) in romanUrduConcepts)
        for (final roman in romans) roman: _romanWeight,
    };
    return SpellingCorrector._(_index(words), words.keys.toList()..sort());
  }

  SpellingCorrector._(this._byLength, this._sorted);

  static const _romanWeight = 1000;

  /// Words by length, for looking only at plausible candidates.
  final Map<int, List<(String, int)>> _byLength;

  /// Every word, sorted: a word, or a word starting with a prefix, is found
  /// by binary search instead of a scan of the whole vocabulary.
  final List<String> _sorted;

  static Map<int, List<(String, int)>> _index(Map<String, int> words) {
    final byLength = <int, List<(String, int)>>{};
    for (final MapEntry(key: word, value: count) in words.entries) {
      (byLength[word.length] ??= []).add((word, count));
    }
    return byLength;
  }

  /// [query] with each misspelled word replaced, folded as search folds
  /// text; null when every word is known or none can be fixed.
  String? correct(String query) {
    var changed = false;
    final corrected = <String>[];
    for (final word in normalizeForSearch(query).split(' ')) {
      if (word.isEmpty) continue;
      final fix = _known(word) ? null : _closest(word);
      if (fix != null) changed = true;
      corrected.add(fix ?? word);
    }
    return changed ? corrected.join(' ') : null;
  }

  /// A word search would find as it is: a vocabulary word, or (as Latin
  /// words match at the start of a word) the start of one.
  bool _known(String word) {
    if (word.length < 4) return true; // Too short to correct reliably.
    final at = _lowerBound(word);
    if (at < _sorted.length && _sorted[at] == word) return true;
    if (hasArabicScript(word)) return false;
    // The first word not before the stem starts with it, if any does.
    final stem = latinStem(word);
    final first = _lowerBound(stem);
    return first < _sorted.length && _sorted[first].startsWith(stem);
  }

  /// The index of the first word not before [key].
  int _lowerBound(String key) {
    var low = 0;
    var high = _sorted.length;
    while (low < high) {
      final mid = (low + high) >> 1;
      if (_sorted[mid].compareTo(key) < 0) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  /// The most common word within reach of [word]: one edit for a short
  /// word, two for a long one; never a different first letter.
  String? _closest(String word) {
    final reach = word.length >= 7 ? 2 : 1;
    String? best;
    var bestDistance = reach + 1;
    var bestCount = 0;
    for (
      var length = word.length - reach;
      length <= word.length + reach;
      length++
    ) {
      for (final (candidate, count)
          in _byLength[length] ?? const <(String, int)>[]) {
        if (candidate[0] != word[0]) continue;
        final distance = editDistance(word, candidate, limit: reach);
        if (distance > reach) continue;
        if (distance < bestDistance ||
            (distance == bestDistance && count > bestCount)) {
          best = candidate;
          bestDistance = distance;
          bestCount = count;
        }
      }
    }
    return best;
  }
}

/// Edits (insert, delete, substitute, or swap two neighbours) from [a] to
/// [b]; anything over [limit] is reported as limit + 1.
int editDistance(String a, String b, {int limit = 1 << 20}) {
  if ((a.length - b.length).abs() > limit) return limit + 1;
  var before = List<int>.filled(b.length + 1, 0);
  var previous = List<int>.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    var rowBest = current[0];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var d = previous[j] + 1;
      if (current[j - 1] + 1 < d) d = current[j - 1] + 1;
      if (previous[j - 1] + cost < d) d = previous[j - 1] + cost;
      // "pateince": two letters swapped is one slip, not two.
      if (i > 1 &&
          j > 1 &&
          a[i - 1] == b[j - 2] &&
          a[i - 2] == b[j - 1] &&
          before[j - 2] + 1 < d) {
        d = before[j - 2] + 1;
      }
      current[j] = d;
      if (d < rowBest) rowBest = d;
    }
    if (rowBest > limit) return limit + 1;
    before = previous;
    previous = current;
  }
  return previous[b.length] > limit ? limit + 1 : previous[b.length];
}
