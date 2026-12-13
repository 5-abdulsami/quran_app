// The user's own data: bookmarks (of verses and of hadith) and reading
// positions.
//
// Deliberately a separate SQLite file from the Quran content, so replacing the
// content database on a data upgrade can never touch anything the user made.
//
// Pure Dart (no Flutter imports).

import 'package:drift/drift.dart';

part 'user_db.g.dart';

@DataClassName('BookmarkRow')
class BookmarkTable extends Table {
  @override
  String get tableName => 'bookmark';

  IntColumn get id => integer().autoIncrement()();

  /// One bookmark per verse.
  TextColumn get verseKey => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get note => text().nullable()();

  /// The collection the reader filed it under (e.g. "Memorise"), or null.
  /// Added in schema version 2.
  TextColumn get collection => text().nullable()();
}

@DataClassName('ReadingPositionRow')
class ReadingPositionTable extends Table {
  @override
  String get tableName => 'reading_position';

  /// 'surah' | 'juz'
  TextColumn get mode => text()();

  /// The surah or juz number, as text so other modes (e.g. page) fit later.
  TextColumn get ref => text()();

  TextColumn get verseKey => text()();

  /// Milliseconds since the epoch. Millisecond precision matters: switching
  /// between surah and juz mode saves two positions within the same second,
  /// and the most recent one must win.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {mode, ref};
}

/// A bookmarked hadith. Added in schema version 3.
@DataClassName('HadithBookmarkRow')
class HadithBookmarkTable extends Table {
  @override
  String get tableName => 'hadith_bookmark';

  /// sunnah.com's id for the collection ("bukhari").
  TextColumn get collection => text()();

  /// The hadith's number in it ("1", "8a").
  TextColumn get number => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// The reader's note on it. Added in schema version 4.
  TextColumn get note => text().nullable()();

  /// The reader's own collection it is filed under (e.g. "Memorise"), or
  /// null. Not to be confused with [collection], the hadith book it comes
  /// from. Added in schema version 4.
  TextColumn get savedCollection => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {collection, number};
}

@DriftDatabase(
  tables: [BookmarkTable, ReadingPositionTable, HadithBookmarkTable],
)
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Each step only adds: nothing the user made is ever dropped.
      if (from < 2) await m.addColumn(bookmarkTable, bookmarkTable.collection);
      if (from < 3) await m.createTable(hadithBookmarkTable);
      if (from >= 3 && from < 4) {
        await m.addColumn(hadithBookmarkTable, hadithBookmarkTable.note);
        await m.addColumn(
          hadithBookmarkTable,
          hadithBookmarkTable.savedCollection,
        );
      }
    },
  );
}
