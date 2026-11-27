import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:quran_app/core/db/user_db.dart';
import 'package:quran_app/data/bookmark_repository.dart';
import 'package:quran_app/domain/models/bookmark.dart';
import 'package:sqlite3/sqlite3.dart';

import '../helpers/test_databases.dart';

void main() {
  late UserDatabase db;
  late BookmarkRepository bookmarks;

  setUp(() {
    db = inMemoryUserDb();
    bookmarks = BookmarkRepository(db);
  });
  tearDown(() => db.close());

  test('a bookmark is filed, moved and taken out of a collection', () async {
    await bookmarks.toggle('2:255');
    await bookmarks.toggle('36:1');
    await bookmarks.setCollection('2:255', '  Memorise  ');
    await bookmarks.setCollection('36:1', 'Memorise');
    expect(await bookmarks.watchCollections().first, ['Memorise']);

    await bookmarks.setCollection('36:1', 'Friday');
    expect(await bookmarks.watchCollections().first, ['Friday', 'Memorise']);
    final all = await bookmarks.watchAll().first;
    expect(
      {for (final b in all) b.verseKey: b.collection},
      {'2:255': 'Memorise', '36:1': 'Friday'},
    );

    await bookmarks.setCollection('36:1', '   ');
    expect(await bookmarks.watchCollections().first, ['Memorise']);
  });

  test('collection names are trimmed and capped', () {
    expect(BookmarkRepository.normalizeCollection(null), isNull);
    expect(BookmarkRepository.normalizeCollection(' '), isNull);
    expect(
      BookmarkRepository.normalizeCollection('x' * 100),
      hasLength(Bookmark.maxCollectionLength),
    );
  });

  test('export and import keep the collection', () async {
    await bookmarks.add(
      Bookmark(
        verseKey: '18:10',
        createdAt: DateTime(2026),
        collection: 'Kahf',
      ),
    );
    final json = await bookmarks.exportJson();
    expect(json, contains('"collection": "Kahf"'));

    final other = BookmarkRepository(inMemoryUserDb());
    expect(await other.importJson(json), 1);
    expect((await other.watchAll().first).single.collection, 'Kahf');
  });

  test('a version 1 database upgrades without losing a bookmark', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('user_db_v1_');
    final file = File(p.join(dir.path, 'user.db'));
    // The schema as version 1 shipped it.
    sqlite3.open(file.path)
      ..execute(
        'CREATE TABLE bookmark (id INTEGER NOT NULL PRIMARY KEY '
        'AUTOINCREMENT, verse_key TEXT NOT NULL UNIQUE, created_at INTEGER '
        'NOT NULL, note TEXT NULL)',
      )
      ..execute(
        'CREATE TABLE reading_position (mode TEXT NOT NULL, ref TEXT NOT '
        'NULL, verse_key TEXT NOT NULL, updated_at INTEGER NOT NULL, '
        'PRIMARY KEY (mode, ref))',
      )
      ..execute(
        'INSERT INTO bookmark (verse_key, created_at, note) '
        "VALUES ('2:255', 1767225600, 'kursi')",
      )
      ..execute('PRAGMA user_version = 1')
      ..dispose();

    final upgraded = UserDatabase(NativeDatabase(file));
    final repo = BookmarkRepository(upgraded);
    final kept = (await repo.watchAll().first).single;
    expect(kept.verseKey, '2:255');
    expect(kept.note, 'kursi');
    expect(kept.collection, isNull);

    await repo.setCollection('2:255', 'Daily');
    expect((await repo.watchAll().first).single.collection, 'Daily');
    await upgraded.close();
  });
}
