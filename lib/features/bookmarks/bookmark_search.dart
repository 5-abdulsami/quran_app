// Searching the reader's bookmarks, verses and hadith alike, by their notes,
// collections and text. Pure Dart: everything is already in memory, so the
// search is a fold-and-contains over each bookmark's text.

import '../../core/text/normalize.dart';

/// A query, folded once the way bookmark text is folded.
class BookmarkQuery {
  BookmarkQuery(String raw)
    : terms = normalizeForSearch(
        raw,
      ).split(' ').where((t) => t.isNotEmpty).toList();

  /// The folded words; a bookmark matches when its text contains them all.
  final List<String> terms;

  /// True when there is nothing to search for.
  bool get isEmpty => terms.isEmpty;

  /// Whether every term appears in [folded] (text already passed through
  /// [foldBookmarkText]).
  bool matches(String folded) => terms.every(folded.contains);
}

/// The searchable form of a bookmark's text: each part folded and joined.
String foldBookmarkText(Iterable<String?> parts) => [
  for (final part in parts)
    if (part != null && part.isNotEmpty) normalizeForSearch(part),
].join(' ');

/// Remembers each bookmark's folded content text (the verse or the hadith,
/// which can be long and do not change), so typing a query does not fold it
/// again on every keystroke. Notes and collections are short and change, so
/// they are folded fresh.
class FoldedTextCache {
  final _byKey = <String, ({Object source, String folded})>{};

  /// The folded text for [key], built from [parts] unless [source] (the
  /// object the parts came from) is the same one as last time.
  String get(String key, Object source, Iterable<String?> Function() parts) {
    final cached = _byKey[key];
    if (cached != null && identical(cached.source, source)) {
      return cached.folded;
    }
    final folded = foldBookmarkText(parts());
    _byKey[key] = (source: source, folded: folded);
    return folded;
  }
}
