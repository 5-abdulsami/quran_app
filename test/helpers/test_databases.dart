import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:quran_app/core/db/content_db.dart';
import 'package:quran_app/core/db/search_text.dart';
import 'package:quran_app/core/db/user_db.dart';

/// Path of the bundled content database, relative to the package root.
const bundledContentDbPath = 'assets/db/quran.db';

/// Opens a private copy of the bundled content database, so no test can ever
/// modify the shipped asset.
Future<ContentDatabase> openBundledContentDb() async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final dir = await Directory.systemTemp.createTemp('quran_content_');
  final copy = await File(
    bundledContentDbPath,
  ).copy(p.join(dir.path, 'quran.db'));
  // As the app does on install: the bundle leaves the search text out.
  fillSearchText(copy.path);
  return _TemporaryContentDb(NativeDatabase(copy), dir);
}

/// Takes its copy of the database with it when it closes: each is 13 MB, and
/// the suite opens hundreds.
class _TemporaryContentDb extends ContentDatabase {
  _TemporaryContentDb(super.executor, this._dir);

  final Directory _dir;

  @override
  Future<void> close() async {
    await super.close();
    deleteTemporary(_dir);
  }
}

/// A temporary folder, deleted when the running test ends.
Directory temporaryDirectory(String prefix) {
  final dir = Directory.systemTemp.createTempSync(prefix);
  addTearDown(() => deleteTemporary(dir));
  return dir;
}

/// Deletes [dir]. A file Windows still holds open is left: tidying up must
/// not fail a test.
void deleteTemporary(Directory dir) {
  try {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  } on FileSystemException {
    return;
  }
}

/// A fresh, empty user database in memory.
UserDatabase inMemoryUserDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return UserDatabase(NativeDatabase.memory());
}
