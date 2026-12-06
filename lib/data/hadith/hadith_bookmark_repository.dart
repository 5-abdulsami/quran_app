import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../../core/db/user_db.dart';
import '../../domain/models/hadith.dart';

/// A bookmarked hadith: which one, and when.
@immutable
class HadithBookmark {
  const HadithBookmark({
    required this.collection,
    required this.number,
    required this.createdAt,
  });

  final HadithCollection collection;
  final String number;
  final DateTime createdAt;

  /// "bukhari:1".
  String get key => '${collection.id}:$number';
}

/// The reader's hadith bookmarks, in the user database.
class HadithBookmarkRepository {
  HadithBookmarkRepository(this._db);

  final UserDatabase _db;

  /// Newest first, kept live.
  Stream<List<HadithBookmark>> watchAll() =>
      (_db.select(
        _db.hadithBookmarkTable,
      )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch().map(
        (rows) => [
          for (final r in rows)
            if (HadithCollection.byId(r.collection) case final c?)
              HadithBookmark(
                collection: c,
                number: r.number,
                createdAt: r.createdAt,
              ),
        ],
      );

  /// "bukhari:1" for each bookmark, kept live.
  Stream<Set<String>> watchKeys() =>
      watchAll().map((all) => {for (final b in all) b.key});

  /// Adds the bookmark, or removes it; true when it is now bookmarked.
  Future<bool> toggle(HadithCollection collection, String number) =>
      _db.transaction(() async {
        final existing =
            _db.hadithBookmarkTable.collection.equals(collection.id) &
            _db.hadithBookmarkTable.number.equals(number);
        final removed = await (_db.delete(
          _db.hadithBookmarkTable,
        )..where((_) => existing)).go();
        if (removed > 0) return false;
        await _db
            .into(_db.hadithBookmarkTable)
            .insert(
              HadithBookmarkTableCompanion.insert(
                collection: collection.id,
                number: number,
                createdAt: DateTime.now(),
              ),
            );
        return true;
      });
}
