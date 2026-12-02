// Comparing a hadith's Arabic wording across sources, so a translation is
// only ever paired with the narration it translates.
//
// Texts are compared word by word after diacritics and letter variants are
// folded (normalizeForSearch) and punctuation is dropped, so "الرحمن:" and
// "الرحمن" are the same word but a changed, added or missing word is not.

import 'package:quran_app/core/text/normalize.dart';

final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// [text]'s words, folded for comparison.
List<String> arabicWords(String text) => normalizeForSearch(
  text,
).split(_notWord).where((w) => w.isNotEmpty).toList();

/// The length of the longest common subsequence of words of [a] and [b].
int commonWords(List<String> a, List<String> b) {
  var previous = List.filled(b.length + 1, 0);
  for (final word in a) {
    final row = List.filled(b.length + 1, 0);
    for (var j = 0; j < b.length; j++) {
      row[j + 1] = word == b[j]
          ? previous[j] + 1
          : (row[j] > previous[j + 1] ? row[j] : previous[j + 1]);
    }
    previous = row;
  }
  return previous.last;
}

/// How alike two texts are, 0–1: their common words relative to their
/// combined length. 1 means the same words in the same order.
double wordSimilarity(String a, String b) {
  final x = arabicWords(a);
  final y = arabicWords(b);
  if (x.isEmpty || y.isEmpty) return 0;
  return 2 * commonWords(x, y) / (x.length + y.length);
}

/// True when every word of [matn] appears, in order, in [fullText] (which
/// may also carry the chain of narrators around it).
bool containsMatn(String fullText, String matn) {
  final words = arabicWords(matn);
  return words.isNotEmpty &&
      commonWords(words, arabicWords(fullText)) == words.length;
}
