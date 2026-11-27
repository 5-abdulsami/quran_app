import 'package:meta/meta.dart';

/// A bookmarked verse.
@immutable
class Bookmark {
  const Bookmark({
    required this.verseKey,
    required this.createdAt,
    this.note,
    this.collection,
  });

  /// Longest collection name accepted.
  static const maxCollectionLength = 40;

  final String verseKey;
  final DateTime createdAt;
  final String? note;

  /// The collection it is filed under, or null.
  final String? collection;

  Map<String, Object?> toJson() => {
    'verseKey': verseKey,
    'createdAt': createdAt.toUtc().toIso8601String(),
    if (note != null) 'note': note,
    if (collection != null) 'collection': collection,
  };
}

/// Which way the reader is moving through the mushaf.
enum ReadingMode { surah, juz, page }

/// Where the reader stopped in one surah or juz.
@immutable
class ReadingPosition {
  const ReadingPosition({
    required this.mode,
    required this.ref,
    required this.verseKey,
    required this.updatedAt,
  });

  final ReadingMode mode;

  /// Surah, juz or mushaf page number.
  final int ref;
  final String verseKey;
  final DateTime updatedAt;
}
