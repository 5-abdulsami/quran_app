import 'package:meta/meta.dart';

/// Where a smart search result comes from: the Quran or a hadith collection.
/// The ids match HadithCollection.id; "quran" is the Quran.
abstract final class SemanticSources {
  static const quran = 'quran';
}

/// One passage that answers a question: a verse ("2:251") or a hadith
/// ("bukhari", "2559"), with how well it answers (comparable within one
/// answer only).
@immutable
class SemanticHit {
  const SemanticHit({
    required this.source,
    required this.key,
    required this.score,
  });

  final String source;
  final String key;
  final double score;

  @override
  bool operator ==(Object other) =>
      other is SemanticHit &&
      other.source == source &&
      other.key == key &&
      other.score == score;

  @override
  int get hashCode => Object.hash(source, key, score);

  @override
  String toString() => 'SemanticHit($source:$key, $score)';
}

/// What a question found, best first, from every source together.
@immutable
class SemanticAnswer {
  const SemanticAnswer(this.hits, {this.corrected});

  final List<SemanticHit> hits;

  /// The question with its typos fixed, when that is what was searched for.
  final String? corrected;
}

/// Finds the verses and hadith whose meaning is closest to a question in
/// plain language, in any of the app's languages.
abstract interface class SemanticSearch {
  /// The [limit] best matches across all of [sources].
  Future<SemanticAnswer> search(
    String query, {
    required Set<String> sources,
    int limit,
  });

  /// Loads the model ahead of a search (as the reader starts typing), so
  /// the first answer does not wait for it. Safe to call repeatedly.
  Future<void> warmUp();

  /// Frees the model. Searching again loads it again.
  Future<void> close();
}
