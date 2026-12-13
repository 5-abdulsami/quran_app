// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_db.dart';

// ignore_for_file: type=lint
class $BookmarkTableTable extends BookmarkTable
    with TableInfo<$BookmarkTableTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarkTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseKey,
    createdAt,
    note,
    collection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmark';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      ),
    );
  }

  @override
  $BookmarkTableTable createAlias(String alias) {
    return $BookmarkTableTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final int id;

  /// One bookmark per verse.
  final String verseKey;
  final DateTime createdAt;
  final String? note;

  /// The collection the reader filed it under (e.g. "Memorise"), or null.
  /// Added in schema version 2.
  final String? collection;
  const BookmarkRow({
    required this.id,
    required this.verseKey,
    required this.createdAt,
    this.note,
    this.collection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_key'] = Variable<String>(verseKey);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || collection != null) {
      map['collection'] = Variable<String>(collection);
    }
    return map;
  }

  BookmarkTableCompanion toCompanion(bool nullToAbsent) {
    return BookmarkTableCompanion(
      id: Value(id),
      verseKey: Value(verseKey),
      createdAt: Value(createdAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      collection: collection == null && nullToAbsent
          ? const Value.absent()
          : Value(collection),
    );
  }

  factory BookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      id: serializer.fromJson<int>(json['id']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      note: serializer.fromJson<String?>(json['note']),
      collection: serializer.fromJson<String?>(json['collection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseKey': serializer.toJson<String>(verseKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'note': serializer.toJson<String?>(note),
      'collection': serializer.toJson<String?>(collection),
    };
  }

  BookmarkRow copyWith({
    int? id,
    String? verseKey,
    DateTime? createdAt,
    Value<String?> note = const Value.absent(),
    Value<String?> collection = const Value.absent(),
  }) => BookmarkRow(
    id: id ?? this.id,
    verseKey: verseKey ?? this.verseKey,
    createdAt: createdAt ?? this.createdAt,
    note: note.present ? note.value : this.note,
    collection: collection.present ? collection.value : this.collection,
  );
  BookmarkRow copyWithCompanion(BookmarkTableCompanion data) {
    return BookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      note: data.note.present ? data.note.value : this.note,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('collection: $collection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, verseKey, createdAt, note, collection);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.id == this.id &&
          other.verseKey == this.verseKey &&
          other.createdAt == this.createdAt &&
          other.note == this.note &&
          other.collection == this.collection);
}

class BookmarkTableCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<int> id;
  final Value<String> verseKey;
  final Value<DateTime> createdAt;
  final Value<String?> note;
  final Value<String?> collection;
  const BookmarkTableCompanion({
    this.id = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.note = const Value.absent(),
    this.collection = const Value.absent(),
  });
  BookmarkTableCompanion.insert({
    this.id = const Value.absent(),
    required String verseKey,
    required DateTime createdAt,
    this.note = const Value.absent(),
    this.collection = const Value.absent(),
  }) : verseKey = Value(verseKey),
       createdAt = Value(createdAt);
  static Insertable<BookmarkRow> custom({
    Expression<int>? id,
    Expression<String>? verseKey,
    Expression<DateTime>? createdAt,
    Expression<String>? note,
    Expression<String>? collection,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseKey != null) 'verse_key': verseKey,
      if (createdAt != null) 'created_at': createdAt,
      if (note != null) 'note': note,
      if (collection != null) 'collection': collection,
    });
  }

  BookmarkTableCompanion copyWith({
    Value<int>? id,
    Value<String>? verseKey,
    Value<DateTime>? createdAt,
    Value<String?>? note,
    Value<String?>? collection,
  }) {
    return BookmarkTableCompanion(
      id: id ?? this.id,
      verseKey: verseKey ?? this.verseKey,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
      collection: collection ?? this.collection,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkTableCompanion(')
          ..write('id: $id, ')
          ..write('verseKey: $verseKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('collection: $collection')
          ..write(')'))
        .toString();
  }
}

class $ReadingPositionTableTable extends ReadingPositionTable
    with TableInfo<$ReadingPositionTableTable, ReadingPositionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingPositionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseKeyMeta = const VerificationMeta(
    'verseKey',
  );
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
    'verse_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [mode, ref, verseKey, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_position';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingPositionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
    }
    if (data.containsKey('verse_key')) {
      context.handle(
        _verseKeyMeta,
        verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mode, ref};
  @override
  ReadingPositionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingPositionRow(
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      verseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_key'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingPositionTableTable createAlias(String alias) {
    return $ReadingPositionTableTable(attachedDatabase, alias);
  }
}

class ReadingPositionRow extends DataClass
    implements Insertable<ReadingPositionRow> {
  /// 'surah' | 'juz'
  final String mode;

  /// The surah or juz number, as text so other modes (e.g. page) fit later.
  final String ref;
  final String verseKey;

  /// Milliseconds since the epoch. Millisecond precision matters: switching
  /// between surah and juz mode saves two positions within the same second,
  /// and the most recent one must win.
  final int updatedAt;
  const ReadingPositionRow({
    required this.mode,
    required this.ref,
    required this.verseKey,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mode'] = Variable<String>(mode);
    map['ref'] = Variable<String>(ref);
    map['verse_key'] = Variable<String>(verseKey);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ReadingPositionTableCompanion toCompanion(bool nullToAbsent) {
    return ReadingPositionTableCompanion(
      mode: Value(mode),
      ref: Value(ref),
      verseKey: Value(verseKey),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingPositionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingPositionRow(
      mode: serializer.fromJson<String>(json['mode']),
      ref: serializer.fromJson<String>(json['ref']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mode': serializer.toJson<String>(mode),
      'ref': serializer.toJson<String>(ref),
      'verseKey': serializer.toJson<String>(verseKey),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ReadingPositionRow copyWith({
    String? mode,
    String? ref,
    String? verseKey,
    int? updatedAt,
  }) => ReadingPositionRow(
    mode: mode ?? this.mode,
    ref: ref ?? this.ref,
    verseKey: verseKey ?? this.verseKey,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingPositionRow copyWithCompanion(ReadingPositionTableCompanion data) {
    return ReadingPositionRow(
      mode: data.mode.present ? data.mode.value : this.mode,
      ref: data.ref.present ? data.ref.value : this.ref,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPositionRow(')
          ..write('mode: $mode, ')
          ..write('ref: $ref, ')
          ..write('verseKey: $verseKey, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mode, ref, verseKey, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingPositionRow &&
          other.mode == this.mode &&
          other.ref == this.ref &&
          other.verseKey == this.verseKey &&
          other.updatedAt == this.updatedAt);
}

class ReadingPositionTableCompanion
    extends UpdateCompanion<ReadingPositionRow> {
  final Value<String> mode;
  final Value<String> ref;
  final Value<String> verseKey;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ReadingPositionTableCompanion({
    this.mode = const Value.absent(),
    this.ref = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingPositionTableCompanion.insert({
    required String mode,
    required String ref,
    required String verseKey,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : mode = Value(mode),
       ref = Value(ref),
       verseKey = Value(verseKey),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingPositionRow> custom({
    Expression<String>? mode,
    Expression<String>? ref,
    Expression<String>? verseKey,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mode != null) 'mode': mode,
      if (ref != null) 'ref': ref,
      if (verseKey != null) 'verse_key': verseKey,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingPositionTableCompanion copyWith({
    Value<String>? mode,
    Value<String>? ref,
    Value<String>? verseKey,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReadingPositionTableCompanion(
      mode: mode ?? this.mode,
      ref: ref ?? this.ref,
      verseKey: verseKey ?? this.verseKey,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPositionTableCompanion(')
          ..write('mode: $mode, ')
          ..write('ref: $ref, ')
          ..write('verseKey: $verseKey, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HadithBookmarkTableTable extends HadithBookmarkTable
    with TableInfo<$HadithBookmarkTableTable, HadithBookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HadithBookmarkTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedCollectionMeta = const VerificationMeta(
    'savedCollection',
  );
  @override
  late final GeneratedColumn<String> savedCollection = GeneratedColumn<String>(
    'saved_collection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    collection,
    number,
    createdAt,
    note,
    savedCollection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadith_bookmark';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadithBookmarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('saved_collection')) {
      context.handle(
        _savedCollectionMeta,
        savedCollection.isAcceptableOrUnknown(
          data['saved_collection']!,
          _savedCollectionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, number};
  @override
  HadithBookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadithBookmarkRow(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      savedCollection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_collection'],
      ),
    );
  }

  @override
  $HadithBookmarkTableTable createAlias(String alias) {
    return $HadithBookmarkTableTable(attachedDatabase, alias);
  }
}

class HadithBookmarkRow extends DataClass
    implements Insertable<HadithBookmarkRow> {
  /// sunnah.com's id for the collection ("bukhari").
  final String collection;

  /// The hadith's number in it ("1", "8a").
  final String number;
  final DateTime createdAt;

  /// The reader's note on it. Added in schema version 4.
  final String? note;

  /// The reader's own collection it is filed under (e.g. "Memorise"), or
  /// null. Not to be confused with [collection], the hadith book it comes
  /// from. Added in schema version 4.
  final String? savedCollection;
  const HadithBookmarkRow({
    required this.collection,
    required this.number,
    required this.createdAt,
    this.note,
    this.savedCollection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['number'] = Variable<String>(number);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || savedCollection != null) {
      map['saved_collection'] = Variable<String>(savedCollection);
    }
    return map;
  }

  HadithBookmarkTableCompanion toCompanion(bool nullToAbsent) {
    return HadithBookmarkTableCompanion(
      collection: Value(collection),
      number: Value(number),
      createdAt: Value(createdAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      savedCollection: savedCollection == null && nullToAbsent
          ? const Value.absent()
          : Value(savedCollection),
    );
  }

  factory HadithBookmarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadithBookmarkRow(
      collection: serializer.fromJson<String>(json['collection']),
      number: serializer.fromJson<String>(json['number']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      note: serializer.fromJson<String?>(json['note']),
      savedCollection: serializer.fromJson<String?>(json['savedCollection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'number': serializer.toJson<String>(number),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'note': serializer.toJson<String?>(note),
      'savedCollection': serializer.toJson<String?>(savedCollection),
    };
  }

  HadithBookmarkRow copyWith({
    String? collection,
    String? number,
    DateTime? createdAt,
    Value<String?> note = const Value.absent(),
    Value<String?> savedCollection = const Value.absent(),
  }) => HadithBookmarkRow(
    collection: collection ?? this.collection,
    number: number ?? this.number,
    createdAt: createdAt ?? this.createdAt,
    note: note.present ? note.value : this.note,
    savedCollection: savedCollection.present
        ? savedCollection.value
        : this.savedCollection,
  );
  HadithBookmarkRow copyWithCompanion(HadithBookmarkTableCompanion data) {
    return HadithBookmarkRow(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      number: data.number.present ? data.number.value : this.number,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      note: data.note.present ? data.note.value : this.note,
      savedCollection: data.savedCollection.present
          ? data.savedCollection.value
          : this.savedCollection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadithBookmarkRow(')
          ..write('collection: $collection, ')
          ..write('number: $number, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('savedCollection: $savedCollection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(collection, number, createdAt, note, savedCollection);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadithBookmarkRow &&
          other.collection == this.collection &&
          other.number == this.number &&
          other.createdAt == this.createdAt &&
          other.note == this.note &&
          other.savedCollection == this.savedCollection);
}

class HadithBookmarkTableCompanion extends UpdateCompanion<HadithBookmarkRow> {
  final Value<String> collection;
  final Value<String> number;
  final Value<DateTime> createdAt;
  final Value<String?> note;
  final Value<String?> savedCollection;
  final Value<int> rowid;
  const HadithBookmarkTableCompanion({
    this.collection = const Value.absent(),
    this.number = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.note = const Value.absent(),
    this.savedCollection = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HadithBookmarkTableCompanion.insert({
    required String collection,
    required String number,
    required DateTime createdAt,
    this.note = const Value.absent(),
    this.savedCollection = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       number = Value(number),
       createdAt = Value(createdAt);
  static Insertable<HadithBookmarkRow> custom({
    Expression<String>? collection,
    Expression<String>? number,
    Expression<DateTime>? createdAt,
    Expression<String>? note,
    Expression<String>? savedCollection,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (number != null) 'number': number,
      if (createdAt != null) 'created_at': createdAt,
      if (note != null) 'note': note,
      if (savedCollection != null) 'saved_collection': savedCollection,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HadithBookmarkTableCompanion copyWith({
    Value<String>? collection,
    Value<String>? number,
    Value<DateTime>? createdAt,
    Value<String?>? note,
    Value<String?>? savedCollection,
    Value<int>? rowid,
  }) {
    return HadithBookmarkTableCompanion(
      collection: collection ?? this.collection,
      number: number ?? this.number,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
      savedCollection: savedCollection ?? this.savedCollection,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (savedCollection.present) {
      map['saved_collection'] = Variable<String>(savedCollection.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadithBookmarkTableCompanion(')
          ..write('collection: $collection, ')
          ..write('number: $number, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('savedCollection: $savedCollection, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDatabase extends GeneratedDatabase {
  _$UserDatabase(QueryExecutor e) : super(e);
  $UserDatabaseManager get managers => $UserDatabaseManager(this);
  late final $BookmarkTableTable bookmarkTable = $BookmarkTableTable(this);
  late final $ReadingPositionTableTable readingPositionTable =
      $ReadingPositionTableTable(this);
  late final $HadithBookmarkTableTable hadithBookmarkTable =
      $HadithBookmarkTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bookmarkTable,
    readingPositionTable,
    hadithBookmarkTable,
  ];
}

typedef $$BookmarkTableTableCreateCompanionBuilder =
    BookmarkTableCompanion Function({
      Value<int> id,
      required String verseKey,
      required DateTime createdAt,
      Value<String?> note,
      Value<String?> collection,
    });
typedef $$BookmarkTableTableUpdateCompanionBuilder =
    BookmarkTableCompanion Function({
      Value<int> id,
      Value<String> verseKey,
      Value<DateTime> createdAt,
      Value<String?> note,
      Value<String?> collection,
    });

class $$BookmarkTableTableFilterComposer
    extends Composer<_$UserDatabase, $BookmarkTableTable> {
  $$BookmarkTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarkTableTableOrderingComposer
    extends Composer<_$UserDatabase, $BookmarkTableTable> {
  $$BookmarkTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarkTableTableAnnotationComposer
    extends Composer<_$UserDatabase, $BookmarkTableTable> {
  $$BookmarkTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );
}

class $$BookmarkTableTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $BookmarkTableTable,
          BookmarkRow,
          $$BookmarkTableTableFilterComposer,
          $$BookmarkTableTableOrderingComposer,
          $$BookmarkTableTableAnnotationComposer,
          $$BookmarkTableTableCreateCompanionBuilder,
          $$BookmarkTableTableUpdateCompanionBuilder,
          (
            BookmarkRow,
            BaseReferences<_$UserDatabase, $BookmarkTableTable, BookmarkRow>,
          ),
          BookmarkRow,
          PrefetchHooks Function()
        > {
  $$BookmarkTableTableTableManager(_$UserDatabase db, $BookmarkTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarkTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarkTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarkTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> collection = const Value.absent(),
              }) => BookmarkTableCompanion(
                id: id,
                verseKey: verseKey,
                createdAt: createdAt,
                note: note,
                collection: collection,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseKey,
                required DateTime createdAt,
                Value<String?> note = const Value.absent(),
                Value<String?> collection = const Value.absent(),
              }) => BookmarkTableCompanion.insert(
                id: id,
                verseKey: verseKey,
                createdAt: createdAt,
                note: note,
                collection: collection,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarkTableTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $BookmarkTableTable,
      BookmarkRow,
      $$BookmarkTableTableFilterComposer,
      $$BookmarkTableTableOrderingComposer,
      $$BookmarkTableTableAnnotationComposer,
      $$BookmarkTableTableCreateCompanionBuilder,
      $$BookmarkTableTableUpdateCompanionBuilder,
      (
        BookmarkRow,
        BaseReferences<_$UserDatabase, $BookmarkTableTable, BookmarkRow>,
      ),
      BookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$ReadingPositionTableTableCreateCompanionBuilder =
    ReadingPositionTableCompanion Function({
      required String mode,
      required String ref,
      required String verseKey,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ReadingPositionTableTableUpdateCompanionBuilder =
    ReadingPositionTableCompanion Function({
      Value<String> mode,
      Value<String> ref,
      Value<String> verseKey,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ReadingPositionTableTableFilterComposer
    extends Composer<_$UserDatabase, $ReadingPositionTableTable> {
  $$ReadingPositionTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingPositionTableTableOrderingComposer
    extends Composer<_$UserDatabase, $ReadingPositionTableTable> {
  $$ReadingPositionTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseKey => $composableBuilder(
    column: $table.verseKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingPositionTableTableAnnotationComposer
    extends Composer<_$UserDatabase, $ReadingPositionTableTable> {
  $$ReadingPositionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReadingPositionTableTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ReadingPositionTableTable,
          ReadingPositionRow,
          $$ReadingPositionTableTableFilterComposer,
          $$ReadingPositionTableTableOrderingComposer,
          $$ReadingPositionTableTableAnnotationComposer,
          $$ReadingPositionTableTableCreateCompanionBuilder,
          $$ReadingPositionTableTableUpdateCompanionBuilder,
          (
            ReadingPositionRow,
            BaseReferences<
              _$UserDatabase,
              $ReadingPositionTableTable,
              ReadingPositionRow
            >,
          ),
          ReadingPositionRow,
          PrefetchHooks Function()
        > {
  $$ReadingPositionTableTableTableManager(
    _$UserDatabase db,
    $ReadingPositionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingPositionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingPositionTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReadingPositionTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> mode = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<String> verseKey = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingPositionTableCompanion(
                mode: mode,
                ref: ref,
                verseKey: verseKey,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mode,
                required String ref,
                required String verseKey,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadingPositionTableCompanion.insert(
                mode: mode,
                ref: ref,
                verseKey: verseKey,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingPositionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ReadingPositionTableTable,
      ReadingPositionRow,
      $$ReadingPositionTableTableFilterComposer,
      $$ReadingPositionTableTableOrderingComposer,
      $$ReadingPositionTableTableAnnotationComposer,
      $$ReadingPositionTableTableCreateCompanionBuilder,
      $$ReadingPositionTableTableUpdateCompanionBuilder,
      (
        ReadingPositionRow,
        BaseReferences<
          _$UserDatabase,
          $ReadingPositionTableTable,
          ReadingPositionRow
        >,
      ),
      ReadingPositionRow,
      PrefetchHooks Function()
    >;
typedef $$HadithBookmarkTableTableCreateCompanionBuilder =
    HadithBookmarkTableCompanion Function({
      required String collection,
      required String number,
      required DateTime createdAt,
      Value<String?> note,
      Value<String?> savedCollection,
      Value<int> rowid,
    });
typedef $$HadithBookmarkTableTableUpdateCompanionBuilder =
    HadithBookmarkTableCompanion Function({
      Value<String> collection,
      Value<String> number,
      Value<DateTime> createdAt,
      Value<String?> note,
      Value<String?> savedCollection,
      Value<int> rowid,
    });

class $$HadithBookmarkTableTableFilterComposer
    extends Composer<_$UserDatabase, $HadithBookmarkTableTable> {
  $$HadithBookmarkTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedCollection => $composableBuilder(
    column: $table.savedCollection,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HadithBookmarkTableTableOrderingComposer
    extends Composer<_$UserDatabase, $HadithBookmarkTableTable> {
  $$HadithBookmarkTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedCollection => $composableBuilder(
    column: $table.savedCollection,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HadithBookmarkTableTableAnnotationComposer
    extends Composer<_$UserDatabase, $HadithBookmarkTableTable> {
  $$HadithBookmarkTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get savedCollection => $composableBuilder(
    column: $table.savedCollection,
    builder: (column) => column,
  );
}

class $$HadithBookmarkTableTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $HadithBookmarkTableTable,
          HadithBookmarkRow,
          $$HadithBookmarkTableTableFilterComposer,
          $$HadithBookmarkTableTableOrderingComposer,
          $$HadithBookmarkTableTableAnnotationComposer,
          $$HadithBookmarkTableTableCreateCompanionBuilder,
          $$HadithBookmarkTableTableUpdateCompanionBuilder,
          (
            HadithBookmarkRow,
            BaseReferences<
              _$UserDatabase,
              $HadithBookmarkTableTable,
              HadithBookmarkRow
            >,
          ),
          HadithBookmarkRow,
          PrefetchHooks Function()
        > {
  $$HadithBookmarkTableTableTableManager(
    _$UserDatabase db,
    $HadithBookmarkTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HadithBookmarkTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HadithBookmarkTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HadithBookmarkTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> savedCollection = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithBookmarkTableCompanion(
                collection: collection,
                number: number,
                createdAt: createdAt,
                note: note,
                savedCollection: savedCollection,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String number,
                required DateTime createdAt,
                Value<String?> note = const Value.absent(),
                Value<String?> savedCollection = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithBookmarkTableCompanion.insert(
                collection: collection,
                number: number,
                createdAt: createdAt,
                note: note,
                savedCollection: savedCollection,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HadithBookmarkTableTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $HadithBookmarkTableTable,
      HadithBookmarkRow,
      $$HadithBookmarkTableTableFilterComposer,
      $$HadithBookmarkTableTableOrderingComposer,
      $$HadithBookmarkTableTableAnnotationComposer,
      $$HadithBookmarkTableTableCreateCompanionBuilder,
      $$HadithBookmarkTableTableUpdateCompanionBuilder,
      (
        HadithBookmarkRow,
        BaseReferences<
          _$UserDatabase,
          $HadithBookmarkTableTable,
          HadithBookmarkRow
        >,
      ),
      HadithBookmarkRow,
      PrefetchHooks Function()
    >;

class $UserDatabaseManager {
  final _$UserDatabase _db;
  $UserDatabaseManager(this._db);
  $$BookmarkTableTableTableManager get bookmarkTable =>
      $$BookmarkTableTableTableManager(_db, _db.bookmarkTable);
  $$ReadingPositionTableTableTableManager get readingPositionTable =>
      $$ReadingPositionTableTableTableManager(_db, _db.readingPositionTable);
  $$HadithBookmarkTableTableTableManager get hadithBookmarkTable =>
      $$HadithBookmarkTableTableTableManager(_db, _db.hadithBookmarkTable);
}
