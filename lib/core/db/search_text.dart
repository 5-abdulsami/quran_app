// The bundled Quran database ships without its search text: it is derived
// (normalizeForSearch of the text beside it), and leaving it out makes the
// app about 3 MB smaller. It is filled in once, when the database is
// installed on the device.

import 'package:sqlite3/sqlite3.dart';

import '../text/normalize.dart';

/// Fills every empty `text_search` of the content database at [path], in
/// one transaction: each ayah's from its Uthmani text, each translation's
/// from its text, exactly as tool/build_quran_db.dart once stored them.
///
/// Synchronous (some 19,000 texts, a second or so on a phone): run it off
/// the main isolate.
void fillSearchText(String path) {
  final db = sqlite3.open(path);
  try {
    db.execute('BEGIN');
    try {
      _fill(
        db,
        select: "SELECT id, text_uthmani AS t FROM ayah WHERE text_search = ''",
        update: 'UPDATE ayah SET text_search = ? WHERE id = ?',
        keys: const ['id'],
      );
      _fill(
        db,
        select:
            'SELECT edition_id, ayah_id, text AS t FROM translation '
            "WHERE text_search = ''",
        update:
            'UPDATE translation SET text_search = ? '
            'WHERE edition_id = ? AND ayah_id = ?',
        keys: const ['edition_id', 'ayah_id'],
      );
      db.execute('COMMIT');
    } on Object {
      db.execute('ROLLBACK');
      rethrow;
    }
  } finally {
    db.dispose();
  }
}

void _fill(
  Database db, {
  required String select,
  required String update,
  required List<String> keys,
}) {
  final statement = db.prepare(update);
  try {
    for (final row in db.select(select)) {
      statement.execute([
        normalizeForSearch(row['t'] as String),
        for (final key in keys) row[key],
      ]);
    }
  } finally {
    statement.dispose();
  }
}
