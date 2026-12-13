import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:quran_app/core/db/user_db.dart';
import 'package:quran_app/data/hadith/hadith_bookmark_repository.dart';
import 'package:quran_app/domain/models/hadith.dart';
import 'package:quran_app/features/bookmarks/bookmark_search.dart';
import 'package:sqlite3/sqlite3.dart';

import '../helpers/test_databases.dart';

void main() {
  late UserDatabase db;
  late HadithBookmarkRepository hadith;
  final bukhari = HadithCollection.byId('bukhari')!;

  setUp(() {
    db = inMemoryUserDb();
    hadith = HadithBookmarkRepository(db);
  });
  tearDown(() => db.close());

  test('a hadith bookmark takes a note and a collection', () async {
    await hadith.toggle(bukhari, '1');
    await hadith.toggle(bukhari, '2');
    await hadith.setNote(bukhari, '1', '  intentions  ');
    await hadith.setCollection(bukhari, '1', '  Memorise ');
    await hadith.setCollection(bukhari, '2', 'Friday');

    final all = {for (final b in await hadith.watchAll().first) b.number: b};
    expect(all['1']!.note, 'intentions');
    expect(all['1']!.savedCollection, 'Memorise');
    expect(all['2']!.note, isNull);
    expect(await hadith.watchCollections().first, ['Friday', 'Memorise']);

    await hadith.setNote(bukhari, '1', '   ');
    await hadith.setCollection(bukhari, '2', null);
    final after = {for (final b in await hadith.watchAll().first) b.number: b};
    expect(after['1']!.note, isNull);
    expect(after['2']!.savedCollection, isNull);
    expect(await hadith.watchCollections().first, ['Memorise']);
  });

  test('undoing a removal brings back the note and collection', () async {
    await hadith.toggle(bukhari, '1');
    await hadith.setNote(bukhari, '1', 'keep me');
    await hadith.setCollection(bukhari, '1', 'Daily');
    final removed = (await hadith.watchAll().first).single;

    expect(await hadith.remove(bukhari, '1'), isTrue);
    expect(await hadith.watchAll().first, isEmpty);

    await hadith.add(removed);
    final back = (await hadith.watchAll().first).single;
    expect(back.note, 'keep me');
    expect(back.savedCollection, 'Daily');
    expect(back.createdAt, removed.createdAt);
  });

  test('a version 3 database upgrades without losing a hadith', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final dir = await Directory.systemTemp.createTemp('user_db_v3_');
    final file = File(p.join(dir.path, 'user.db'));
    // The schema as version 3 shipped it.
    sqlite3.open(file.path)
      ..execute(
        'CREATE TABLE bookmark (id INTEGER NOT NULL PRIMARY KEY '
        'AUTOINCREMENT, verse_key TEXT NOT NULL UNIQUE, created_at INTEGER '
        'NOT NULL, note TEXT NULL, collection TEXT NULL)',
      )
      ..execute(
        'CREATE TABLE reading_position (mode TEXT NOT NULL, ref TEXT NOT '
        'NULL, verse_key TEXT NOT NULL, updated_at INTEGER NOT NULL, '
        'PRIMARY KEY (mode, ref))',
      )
      ..execute(
        'CREATE TABLE hadith_bookmark (collection TEXT NOT NULL, number TEXT '
        'NOT NULL, created_at INTEGER NOT NULL, '
        'PRIMARY KEY (collection, number))',
      )
      ..execute(
        'INSERT INTO hadith_bookmark (collection, number, created_at) '
        "VALUES ('bukhari', '1', 1767225600)",
      )
      ..execute('PRAGMA user_version = 3')
      ..dispose();

    final upgraded = UserDatabase(NativeDatabase(file));
    final repo = HadithBookmarkRepository(upgraded);
    final kept = (await repo.watchAll().first).single;
    expect(kept.key, 'bukhari:1');
    expect(kept.note, isNull);

    await repo.setNote(bukhari, '1', 'niyyah');
    await repo.setCollection(bukhari, '1', 'Daily');
    final updated = (await repo.watchAll().first).single;
    expect(updated.note, 'niyyah');
    expect(updated.savedCollection, 'Daily');
    await upgraded.close();
  });

  group('bookmark search', () {
    test('every word must appear, in any field, folded', () {
      final text = foldBookmarkText([
        'Al-Kahf',
        '18:10',
        'رَبَّنَآ ءَاتِنَا مِن لَّدُنكَ رَحْمَةً',
        'Read on Friday',
      ]);
      expect(BookmarkQuery('friday').matches(text), isTrue);
      expect(BookmarkQuery('KAHF  friday').matches(text), isTrue);
      expect(BookmarkQuery('18:10').matches(text), isTrue);
      // Typed without harakat.
      expect(BookmarkQuery('رحمه').matches(text), isTrue);
      expect(BookmarkQuery('friday monday').matches(text), isFalse);
      expect(BookmarkQuery('  ').isEmpty, isTrue);
    });

    test('the cache folds content once per source', () {
      final cache = FoldedTextCache();
      var calls = 0;
      final source = Object();
      Iterable<String?> parts() {
        calls++;
        return ['Hello'];
      }

      expect(cache.get('k', source, parts), 'hello');
      expect(cache.get('k', source, parts), 'hello');
      expect(calls, 1);
      cache.get('k', Object(), parts);
      expect(calls, 2);
    });
  });
}
