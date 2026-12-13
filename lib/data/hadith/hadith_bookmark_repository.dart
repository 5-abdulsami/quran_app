import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../../core/db/user_db.dart';
import '../../domain/models/hadith.dart';
import '../bookmark_repository.dart';

/// A bookmarked hadith: which one, when, and the reader's note and
/// collection for it.
@immutable
class HadithBookmark {
  const HadithBookmark({
    required this.collection,
    required this.number,
    required this.createdAt,
    this.note,
    this.savedCollection,
  });

  /// The hadith book it comes from (Bukhari, Muslim, ...).
  final HadithCollection collection;
  final String number;
  final DateTime createdAt;
  final String? note;

  /// The reader's own collection it is filed under, or null.
  final String? savedCollection;

  /// "bukhari:1".
  String get key => '${collection.id}:$number';
}

/// The reader's hadith bookmarks, in the user database.
class HadithBookmarkRepository {
  HadithBookmarkRepository(this._db);

  final UserDatabase _db;

  Expression<bool> _is(
    $HadithBookmarkTableTable t,
    HadithCollection collection,
    String number,
  ) => t.collection.equals(collection.id) & t.number.equals(number);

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
                note: r.note,
                savedCollection: r.savedCollection,
              ),
        ],
      );

  /// "bukhari:1" for each bookmark, kept live.
  Stream<Set<String>> watchKeys() =>
      watchAll().map((all) => {for (final b in all) b.key});

  /// Adds the bookmark, or removes it; true when it is now bookmarked.
  Future<bool> toggle(HadithCollection collection, String number) =>
      _db.transaction(() async {
        final removed = await remove(collection, number);
        if (removed) return false;
        await add(
          HadithBookmark(
            collection: collection,
            number: number,
            createdAt: DateTime.now(),
          ),
        );
        return true;
      });

  /// Inserts [bookmark] with its note and collection, keeping an existing
  /// one for the same hadith (e.g. to undo a removal).
  Future<void> add(HadithBookmark bookmark) => _db
      .into(_db.hadithBookmarkTable)
      .insert(
        HadithBookmarkTableCompanion.insert(
          collection: bookmark.collection.id,
          number: bookmark.number,
          createdAt: bookmark.createdAt,
          note: Value(_normalizeNote(bookmark.note)),
          savedCollection: Value(
            BookmarkRepository.normalizeCollection(bookmark.savedCollection),
          ),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// Removes the bookmark; true when there was one.
  Future<bool> remove(HadithCollection collection, String number) async =>
      await (_db.delete(
        _db.hadithBookmarkTable,
      )..where((t) => _is(t, collection, number))).go() >
      0;

  /// Sets or clears (empty / null) the note on a bookmark.
  Future<void> setNote(
    HadithCollection collection,
    String number,
    String? note,
  ) =>
      (_db.update(
        _db.hadithBookmarkTable,
      )..where((t) => _is(t, collection, number))).write(
        HadithBookmarkTableCompanion(note: Value(_normalizeNote(note))),
      );

  /// Files a bookmark under [name]; null or blank removes it from any.
  Future<void> setCollection(
    HadithCollection collection,
    String number,
    String? name,
  ) =>
      (_db.update(
        _db.hadithBookmarkTable,
      )..where((t) => _is(t, collection, number))).write(
        HadithBookmarkTableCompanion(
          savedCollection: Value(BookmarkRepository.normalizeCollection(name)),
        ),
      );

  /// The reader's collection names in use, alphabetically, kept live.
  Stream<List<String>> watchCollections() {
    final name = _db.hadithBookmarkTable.savedCollection;
    final query = _db.selectOnly(_db.hadithBookmarkTable, distinct: true)
      ..addColumns([name])
      ..where(name.isNotNull())
      ..orderBy([OrderingTerm.asc(name)]);
    return query.watch().map(
      (rows) => [for (final row in rows) ?row.read(name)],
    );
  }

  static String? _normalizeNote(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
