import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../../core/text/normalize.dart';
import '../../core/text/search_ranking.dart';
import '../../core/text/search_terms.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';

/// The hadith collections the reader has downloaded: one SQLite file per
/// collection under [directory], built on the device from the downloaded
/// pack (tool/build_hadith_packs.dart) with search-ready text alongside.
///
/// Opened read-only; queries are small and synchronous.
class HadithStore {
  HadithStore(this.directory);

  final Directory directory;
  final _open = <HadithCollection, Database>{};

  /// The pack layout this app reads.
  static const packFormat = 1;

  File _file(HadithCollection collection) =>
      File(p.join(directory.path, '${collection.id}.db'));

  bool isInstalled(HadithCollection collection) =>
      _file(collection).existsSync();

  Set<HadithCollection> get installed => {
    for (final c in HadithCollection.values)
      if (isInstalled(c)) c,
  };

  Database? _db(HadithCollection collection) {
    if (!isInstalled(collection)) return null;
    return _open[collection] ??= sqlite3.open(
      _file(collection).path,
      mode: OpenMode.readOnly,
    );
  }

  /// The collection's books, in order.
  List<HadithBook> books(HadithCollection collection) => [
    for (final r
        in _db(
              collection,
            )?.select('SELECT id, name, count FROM book ORDER BY id') ??
            const <Row>[])
      HadithBook(
        collection: collection,
        id: r['id'] as int,
        name: r['name'] as String,
        count: r['count'] as int,
      ),
  ];

  /// [book]'s chapters, in order.
  List<HadithChapter> chapters(HadithCollection collection, int book) => [
    for (final r
        in _db(collection)?.select(
              'SELECT id, book, number, ar, en FROM chapter WHERE book = ? '
              'ORDER BY id',
              [book],
            ) ??
            const <Row>[])
      HadithChapter(
        id: r['id'] as int,
        book: r['book'] as int,
        number: r['number'] as String,
        arabic: r['ar'] as String,
        english: r['en'] as String,
      ),
  ];

  static const _columns = 'seq, urn, n, book, ch, ar, en, ur, grade, grade_ar';

  /// [book]'s hadith, in order.
  List<HadithEntry> book(HadithCollection collection, int book) =>
      _entries(collection, 'WHERE book = ? ORDER BY seq', [book]);

  /// The hadith numbered [number] ("1", "8a"), if any.
  HadithEntry? byNumber(HadithCollection collection, String number) =>
      _entries(collection, 'WHERE n = ? LIMIT 1', [number]).firstOrNull;

  /// The hadith numbered [number], for Go to hadith: the first of
  /// [findAll].
  HadithEntry? find(HadithCollection collection, String number) =>
      findAll(collection, number).firstOrNull;

  /// Every hadith [number] names: the number itself, its lettered parts
  /// ("833" finds "833a" and "833b"), and joined numbers it begins
  /// ("5641" finds "5641,5642"). The exact number first, then in order.
  List<HadithEntry> findAll(HadithCollection collection, String number) {
    final n = number.trim().toLowerCase().replaceAll(' ', '');
    if (n.isEmpty || n.contains(RegExp('[^0-9a-z]'))) return const [];
    // A lettered number ("833a") names only itself and joins it begins.
    final parts = RegExp(r'\d$').hasMatch(n) ? '$n[a-z]' : n;
    return _entries(
      collection,
      'WHERE n = ? OR n GLOB ? OR n GLOB ? OR n GLOB ? '
      'ORDER BY n = ? DESC, seq',
      [n, parts, '$parts,*', '$n,*', n],
    );
  }

  /// Hadith of [collections] matching every term of [query], in any of its
  /// languages, best first (see [rankMatch]: the whole phrase, then whole
  /// words, then the words closest together), at most [limit].
  ///
  /// Runs in a background isolate, on its own read-only connections: a
  /// common word matches hundreds of long hadith, too many to read and rank
  /// without the screen stuttering.
  Future<List<HadithEntry>> search(
    String query, {
    Iterable<HadithCollection>? collections,
    int limit = 200,
  }) {
    final files = [
      for (final c in collections ?? HadithCollection.values)
        if (isInstalled(c)) (c, _file(c).path),
    ];
    if (files.isEmpty || searchTermsFor(query).isEmpty) {
      return Future.value(const []);
    }
    return Isolate.run(() => _search(files, query, limit));
  }

  static List<HadithEntry> _search(
    List<(HadithCollection, String)> files,
    String query,
    int limit,
  ) {
    final terms = searchTermsFor(query);
    final where = <String>[];
    final args = <Object?>[];
    for (final term in terms) {
      final parts = <String>[];
      for (final column in _searchColumns) {
        final (sql, termArgs) = term.sql(column);
        parts.add(sql);
        args.addAll(termArgs);
      }
      where.add('(${parts.join(' OR ')})');
    }
    final phrase = normalizeForSearch(query);
    final ranked = <({HadithEntry entry, MatchRank rank, int order})>[];
    for (final (order, (collection, path)) in files.indexed) {
      final db = sqlite3.open(path, mode: OpenMode.readOnly);
      try {
        for (final r in db.select(
          'SELECT $_columns, ${_searchColumns.join(', ')} FROM hadith '
          'WHERE ${where.join(' AND ')} ORDER BY seq LIMIT ?',
          [...args, _rankedCandidates],
        )) {
          ranked.add((
            entry: _entry(collection, r),
            rank: [
              for (final column in _searchColumns)
                if (r[column] case final String folded when folded.isNotEmpty)
                  rankMatch(folded, phrase, terms),
            ].reduce((a, b) => a.best(b)),
            order: order,
          ));
        }
      } finally {
        db.dispose();
      }
    }
    ranked.sort((a, b) {
      final byRank = a.rank.compareTo(b.rank);
      if (byRank != 0) return byRank;
      final byCollection = a.order.compareTo(b.order);
      return byCollection != 0
          ? byCollection
          : a.entry.sequence.compareTo(b.entry.sequence);
    });
    return [for (final r in ranked.take(limit)) r.entry];
  }

  /// The search-ready text of each hadith, by language.
  static const _searchColumns = ['s_ur', 's_ar', 's_en'];

  /// Matches ranked per collection: enough for any page of results, few
  /// enough to rank at once.
  static const _rankedCandidates = 800;

  /// Every word of [collections]' search text, with how often it occurs:
  /// for correcting misspelled queries. Built off the main isolate.
  Future<Map<String, int>> vocabulary(Iterable<HadithCollection> collections) {
    final paths = [
      for (final c in collections)
        if (isInstalled(c)) _file(c).path,
    ];
    return Isolate.run(() {
      final counts = <String, int>{};
      for (final path in paths) {
        final db = sqlite3.open(path, mode: OpenMode.readOnly);
        try {
          for (final r in db.select(
            'SELECT ${_searchColumns.join(', ')} FROM hadith',
          )) {
            for (final column in _searchColumns) {
              for (final word in ((r[column] as String?) ?? '').split(' ')) {
                if (word.isNotEmpty) counts[word] = (counts[word] ?? 0) + 1;
              }
            }
          }
        } finally {
          db.dispose();
        }
      }
      return counts;
    });
  }

  List<HadithEntry> _entries(
    HadithCollection collection,
    String clause,
    List<Object?> args,
  ) => [
    for (final r
        in _db(
              collection,
            )?.select('SELECT $_columns FROM hadith $clause', args) ??
            const <Row>[])
      _entry(collection, r),
  ];

  static HadithEntry _entry(HadithCollection collection, Row r) => HadithEntry(
    collection: collection,
    sequence: r['seq'] as int,
    urn: r['urn'] as int,
    number: r['n'] as String,
    book: r['book'] as int,
    chapter: r['ch'] as int,
    arabic: r['ar'] as String,
    english: r['en'] as String,
    urdu: r['ur'] as String?,
    grade: r['grade'] as String,
    gradeArabic: r['grade_ar'] as String,
  );

  /// Builds [collection]'s database from a downloaded [pack] (gzipped
  /// JSON), off the main isolate, replacing any earlier one. Throws a
  /// [FormatException] for a pack this app cannot read.
  Future<void> install(HadithCollection collection, File pack) async {
    _close(collection);
    directory.createSync(recursive: true);
    final target = _file(collection).path;
    await Isolate.run(() => _build(collection.id, pack.path, target));
  }

  /// Deletes [collection]'s database.
  void remove(HadithCollection collection) {
    _close(collection);
    final file = _file(collection);
    if (file.existsSync()) file.deleteSync();
  }

  void _close(HadithCollection collection) =>
      _open.remove(collection)?.dispose();

  void close() {
    for (final db in _open.values) {
      db.dispose();
    }
    _open.clear();
  }
}

/// Runs in a background isolate: the pack, read into a new database at
/// [target] (written beside it, then moved into place).
void _build(String collection, String packPath, String target) {
  final json =
      jsonDecode(utf8.decode(gzip.decode(File(packPath).readAsBytesSync())))
          as Map<String, dynamic>;
  if (json['format'] != HadithStore.packFormat ||
      json['collection'] != collection) {
    throw const FormatException('Not a hadith pack this app can read');
  }

  final temp = File('$target.part');
  if (temp.existsSync()) temp.deleteSync();
  final db = sqlite3.open(temp.path);
  try {
    db
      ..execute('''
        CREATE TABLE book (id INTEGER PRIMARY KEY, name TEXT NOT NULL,
          count INTEGER NOT NULL);
        CREATE TABLE chapter (id INTEGER PRIMARY KEY, book INTEGER NOT NULL,
          number TEXT NOT NULL, ar TEXT NOT NULL, en TEXT NOT NULL);
        CREATE TABLE hadith (seq INTEGER PRIMARY KEY, urn INTEGER NOT NULL,
          n TEXT NOT NULL, book INTEGER NOT NULL, ch INTEGER NOT NULL,
          ar TEXT NOT NULL, en TEXT NOT NULL, ur TEXT,
          grade TEXT NOT NULL, grade_ar TEXT NOT NULL,
          s_ar TEXT NOT NULL, s_en TEXT NOT NULL, s_ur TEXT NOT NULL);
        CREATE INDEX hadith_book ON hadith (book, seq);
        CREATE INDEX hadith_number ON hadith (n);
        CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
      ''')
      ..execute('BEGIN');

    final book = db.prepare('INSERT INTO book VALUES (?, ?, ?)');
    for (final b in (json['books'] as List).cast<Map<String, dynamic>>()) {
      book.execute([b['id'], b['name'], b['count']]);
    }
    book.dispose();

    final chapter = db.prepare('INSERT INTO chapter VALUES (?, ?, ?, ?, ?)');
    for (final c in (json['chapters'] as List).cast<Map<String, dynamic>>()) {
      chapter.execute([c['id'], c['book'], c['number'], c['ar'], c['en']]);
    }
    chapter.dispose();

    final hadith = db.prepare(
      'INSERT INTO hadith VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    var seq = 0;
    for (final h in (json['hadiths'] as List).cast<Map<String, dynamic>>()) {
      final ur = h['ur'] as String?;
      hadith.execute([
        ++seq,
        h['urn'],
        h['n'],
        h['book'],
        h['ch'],
        h['ar'],
        h['en'],
        ur,
        h['grade'],
        h['gradeAr'],
        normalizeForSearch(h['ar'] as String),
        normalizeForSearch(h['en'] as String),
        ur == null ? '' : normalizeForSearch(ur),
      ]);
    }
    hadith.dispose();

    final meta = db.prepare('INSERT INTO meta VALUES (?, ?)');
    final credits = (json['credits'] as Map?) ?? const {};
    for (final MapEntry(:key, :value) in credits.entries) {
      meta.execute(['$key', '$value']);
    }
    meta.dispose();
    db.execute('COMMIT');
  } finally {
    db.dispose();
  }
  final file = File(target);
  if (file.existsSync()) file.deleteSync();
  temp.renameSync(target);
}
