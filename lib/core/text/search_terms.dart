// Query-side term handling for offline search. Not a port: the web app
// delegated this to PostgreSQL full-text search, which the mobile app does not
// have. Both sides of every comparison are produced by normalizeForSearch, so
// matching stays consistent with the indexed `text_search` columns.

import 'normalize.dart';
import 'roman_urdu.dart';

/// How one search term is matched against folded text.
enum TermMatch {
  /// Arabic script: anywhere in a word, because Arabic attaches prefixes
  /// (و ف ب ل ال) to words — "رحمن" must find "الرحمن".
  substring,

  /// Latin script: at the start of a word — "pray" finds "prayer".
  wordPrefix,
}

/// One normalised query term and how to match it.
class SearchTerm {
  const SearchTerm(this.text, this.match, {this.alternatives = const []});

  final String text;
  final TermMatch match;

  /// Other spellings that count as this term: a Roman Urdu word's Urdu and
  /// Arabic forms ("sabr": صبر). Each is matched as Arabic script is.
  final List<String> alternatives;

  /// True when [folded] (a `text_search` value) contains this term.
  bool matches(String folded) => indexIn(folded) >= 0;

  /// True when [word] (one folded word) is this term itself, not a longer
  /// word that only starts with it: "pray" for "pray", not "prayer". A
  /// stemmed English term allows its ending back ("merc" for "mercy"); an
  /// Arabic-script term allows the prefixes Arabic attaches ("الرحمن").
  bool isWholeWord(String word) {
    if (alternatives.contains(word)) return true;
    return switch (match) {
      TermMatch.substring => word.endsWith(text),
      TermMatch.wordPrefix =>
        word.startsWith(text) && word.length - text.length <= 2,
    };
  }

  /// Position of the first match in [folded], or -1.
  int indexIn(String folded) {
    var best = _ownIndexIn(folded);
    for (final alternative in alternatives) {
      final at = folded.indexOf(alternative);
      if (at >= 0 && (best < 0 || at < best)) best = at;
    }
    return best;
  }

  int _ownIndexIn(String folded) {
    if (match == TermMatch.substring) return folded.indexOf(text);
    if (folded.startsWith(text)) return 0;
    final at = folded.indexOf(' $text');
    return at < 0 ? -1 : at + 1;
  }

  /// SQL fragment and its arguments for a `text_search` column.
  (String, List<String>) sql(String column) {
    final (own, arg) = match == TermMatch.substring
        ? ('instr($column, ?) > 0', text)
        : ("instr(' ' || $column, ?) > 0", ' $text');
    if (alternatives.isEmpty) return (own, [arg]);
    return (
      '($own${' OR instr($column, ?) > 0' * alternatives.length})',
      [arg, ...alternatives],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SearchTerm && other.text == text && other.match == match;

  @override
  int get hashCode => Object.hash(text, match);

  @override
  String toString() => 'SearchTerm($text, ${match.name})';
}

/// Splits a raw query into distinct search terms.
///
/// A Roman Urdu word ("sabr") also matches its Urdu and Arabic spellings
/// (see roman_urdu.dart); and once a query names one, its Roman Urdu filler
/// words ("ki", "aur") are left out, so "allah ki rehmat" finds verses on
/// Allah's mercy.
List<SearchTerm> searchTermsFor(String query) {
  final words = [
    for (final w in normalizeForSearch(query).replaceAll(':', ' ').split(' '))
      if (w.isNotEmpty) w,
  ];
  final romanUrdu = words.any(
    (w) => !hasArabicScript(w) && romanUrduForms(w) != null,
  );
  final seen = <SearchTerm>{};
  for (final word in words) {
    if (hasArabicScript(word)) {
      seen.add(SearchTerm(word, TermMatch.substring));
    } else if (!(romanUrdu && romanUrduFillers.contains(word))) {
      seen.add(
        SearchTerm(
          latinStem(word),
          TermMatch.wordPrefix,
          alternatives: romanUrduForms(word) ?? const [],
        ),
      );
    }
  }
  return seen.toList();
}

/// A deliberately light English stem for prefix matching: drops a plural or
/// final "y" so that "mercy" also finds "merciful" and "mercies", and
/// "believers" finds "believer". Short words are left alone.
String latinStem(String word) {
  if (word.length < 4) return word;
  if (word.endsWith('ies')) return word.substring(0, word.length - 3);
  if (word.endsWith('ss')) return word;
  if (word.endsWith('s') || word.endsWith('y')) {
    return word.substring(0, word.length - 1);
  }
  return word;
}
