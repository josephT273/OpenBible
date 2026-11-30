// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database_native.dart';

// ignore_for_file: type=lint
class $NotesTable extends Notes with TableInfo<$NotesTable, note_model.Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseMeta = const VerificationMeta('verse');
  @override
  late final GeneratedColumn<String> verse = GeneratedColumn<String>(
    'verse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verseReferenceMeta = const VerificationMeta(
    'verseReference',
  );
  @override
  late final GeneratedColumn<String> verseReference = GeneratedColumn<String>(
    'verse_reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verseNumberMeta = const VerificationMeta(
    'verseNumber',
  );
  @override
  late final GeneratedColumn<String> verseNumber = GeneratedColumn<String>(
    'verse_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<DateTime> lastModified = GeneratedColumn<DateTime>(
    'last_modified',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBookmarkMeta = const VerificationMeta(
    'isBookmark',
  );
  @override
  late final GeneratedColumn<bool> isBookmark = GeneratedColumn<bool>(
    'is_bookmark',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bookmark" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLocalOnlyMeta = const VerificationMeta(
    'isLocalOnly',
  );
  @override
  late final GeneratedColumn<bool> isLocalOnly = GeneratedColumn<bool>(
    'is_local_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_local_only" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    id,
    title,
    content,
    verse,
    verseReference,
    book,
    chapter,
    verseNumber,
    userId,
    date,
    lastModified,
    isBookmark,
    isLocalOnly,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<note_model.Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('verse')) {
      context.handle(
        _verseMeta,
        verse.isAcceptableOrUnknown(data['verse']!, _verseMeta),
      );
    }
    if (data.containsKey('verse_reference')) {
      context.handle(
        _verseReferenceMeta,
        verseReference.isAcceptableOrUnknown(
          data['verse_reference']!,
          _verseReferenceMeta,
        ),
      );
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    }
    if (data.containsKey('verse_number')) {
      context.handle(
        _verseNumberMeta,
        verseNumber.isAcceptableOrUnknown(
          data['verse_number']!,
          _verseNumberMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastModifiedMeta);
    }
    if (data.containsKey('is_bookmark')) {
      context.handle(
        _isBookmarkMeta,
        isBookmark.isAcceptableOrUnknown(data['is_bookmark']!, _isBookmarkMeta),
      );
    }
    if (data.containsKey('is_local_only')) {
      context.handle(
        _isLocalOnlyMeta,
        isLocalOnly.isAcceptableOrUnknown(
          data['is_local_only']!,
          _isLocalOnlyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  note_model.Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return note_model.Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      ),
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      verse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse'],
      ),
      verseReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_reference'],
      ),
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      ),
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      ),
      verseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_number'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_modified'],
      )!,
      isLocalOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_local_only'],
      )!,
      isBookmark: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bookmark'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class NotesCompanion extends UpdateCompanion<note_model.Note> {
  final Value<int> localId;
  final Value<int?> id;
  final Value<String> title;
  final Value<String> content;
  final Value<String?> verse;
  final Value<String?> verseReference;
  final Value<String?> book;
  final Value<int?> chapter;
  final Value<String?> verseNumber;
  final Value<String?> userId;
  final Value<DateTime> date;
  final Value<DateTime> lastModified;
  final Value<bool> isBookmark;
  final Value<bool> isLocalOnly;
  const NotesCompanion({
    this.localId = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.verse = const Value.absent(),
    this.verseReference = const Value.absent(),
    this.book = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.userId = const Value.absent(),
    this.date = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.isBookmark = const Value.absent(),
    this.isLocalOnly = const Value.absent(),
  });
  NotesCompanion.insert({
    this.localId = const Value.absent(),
    this.id = const Value.absent(),
    required String title,
    required String content,
    this.verse = const Value.absent(),
    this.verseReference = const Value.absent(),
    this.book = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.userId = const Value.absent(),
    required DateTime date,
    required DateTime lastModified,
    this.isBookmark = const Value.absent(),
    this.isLocalOnly = const Value.absent(),
  }) : title = Value(title),
       content = Value(content),
       date = Value(date),
       lastModified = Value(lastModified);
  static Insertable<note_model.Note> custom({
    Expression<int>? localId,
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? verse,
    Expression<String>? verseReference,
    Expression<String>? book,
    Expression<int>? chapter,
    Expression<String>? verseNumber,
    Expression<String>? userId,
    Expression<DateTime>? date,
    Expression<DateTime>? lastModified,
    Expression<bool>? isBookmark,
    Expression<bool>? isLocalOnly,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (verse != null) 'verse': verse,
      if (verseReference != null) 'verse_reference': verseReference,
      if (book != null) 'book': book,
      if (chapter != null) 'chapter': chapter,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (userId != null) 'user_id': userId,
      if (date != null) 'date': date,
      if (lastModified != null) 'last_modified': lastModified,
      if (isBookmark != null) 'is_bookmark': isBookmark,
      if (isLocalOnly != null) 'is_local_only': isLocalOnly,
    });
  }

  NotesCompanion copyWith({
    Value<int>? localId,
    Value<int?>? id,
    Value<String>? title,
    Value<String>? content,
    Value<String?>? verse,
    Value<String?>? verseReference,
    Value<String?>? book,
    Value<int?>? chapter,
    Value<String?>? verseNumber,
    Value<String?>? userId,
    Value<DateTime>? date,
    Value<DateTime>? lastModified,
    Value<bool>? isBookmark,
    Value<bool>? isLocalOnly,
  }) {
    return NotesCompanion(
      localId: localId ?? this.localId,
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      verse: verse ?? this.verse,
      verseReference: verseReference ?? this.verseReference,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      verseNumber: verseNumber ?? this.verseNumber,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      lastModified: lastModified ?? this.lastModified,
      isBookmark: isBookmark ?? this.isBookmark,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (verse.present) {
      map['verse'] = Variable<String>(verse.value);
    }
    if (verseReference.present) {
      map['verse_reference'] = Variable<String>(verseReference.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<String>(verseNumber.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<DateTime>(lastModified.value);
    }
    if (isBookmark.present) {
      map['is_bookmark'] = Variable<bool>(isBookmark.value);
    }
    if (isLocalOnly.present) {
      map['is_local_only'] = Variable<bool>(isLocalOnly.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('localId: $localId, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('verse: $verse, ')
          ..write('verseReference: $verseReference, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('userId: $userId, ')
          ..write('date: $date, ')
          ..write('lastModified: $lastModified, ')
          ..write('isBookmark: $isBookmark, ')
          ..write('isLocalOnly: $isLocalOnly')
          ..write(')'))
        .toString();
  }
}

class $VerseBookmarksTable extends VerseBookmarks
    with TableInfo<$VerseBookmarksTable, bookmark_model.VerseBookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VerseBookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<int> remoteId = GeneratedColumn<int>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verseTextMeta = const VerificationMeta(
    'verseText',
  );
  @override
  late final GeneratedColumn<String> verseText = GeneratedColumn<String>(
    'verse_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseReferenceMeta = const VerificationMeta(
    'verseReference',
  );
  @override
  late final GeneratedColumn<String> verseReference = GeneratedColumn<String>(
    'verse_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseMeta = const VerificationMeta('verse');
  @override
  late final GeneratedColumn<int> verse = GeneratedColumn<int>(
    'verse',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateAddedMeta = const VerificationMeta(
    'dateAdded',
  );
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
    'date_added',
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
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    verseText,
    verseReference,
    book,
    chapter,
    verse,
    dateAdded,
    note,
    isFavorite,
    color,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'verse_bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<bookmark_model.VerseBookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('verse_text')) {
      context.handle(
        _verseTextMeta,
        verseText.isAcceptableOrUnknown(data['verse_text']!, _verseTextMeta),
      );
    } else if (isInserting) {
      context.missing(_verseTextMeta);
    }
    if (data.containsKey('verse_reference')) {
      context.handle(
        _verseReferenceMeta,
        verseReference.isAcceptableOrUnknown(
          data['verse_reference']!,
          _verseReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verseReferenceMeta);
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('verse')) {
      context.handle(
        _verseMeta,
        verse.isAcceptableOrUnknown(data['verse']!, _verseMeta),
      );
    } else if (isInserting) {
      context.missing(_verseMeta);
    }
    if (data.containsKey('date_added')) {
      context.handle(
        _dateAddedMeta,
        dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta),
      );
    } else if (isInserting) {
      context.missing(_dateAddedMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  bookmark_model.VerseBookmark map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return bookmark_model.VerseBookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_id'],
      ),
      verseText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_text'],
      )!,
      verseReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_reference'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      verse: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verse'],
      )!,
      dateAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_added'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
    );
  }

  @override
  $VerseBookmarksTable createAlias(String alias) {
    return $VerseBookmarksTable(attachedDatabase, alias);
  }
}

class VerseBookmarksCompanion
    extends UpdateCompanion<bookmark_model.VerseBookmark> {
  final Value<int> id;
  final Value<int?> remoteId;
  final Value<String> verseText;
  final Value<String> verseReference;
  final Value<String> book;
  final Value<int> chapter;
  final Value<int> verse;
  final Value<DateTime> dateAdded;
  final Value<String?> note;
  final Value<bool> isFavorite;
  final Value<int?> color;
  const VerseBookmarksCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.verseText = const Value.absent(),
    this.verseReference = const Value.absent(),
    this.book = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verse = const Value.absent(),
    this.dateAdded = const Value.absent(),
    this.note = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.color = const Value.absent(),
  });
  VerseBookmarksCompanion.insert({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    required String verseText,
    required String verseReference,
    required String book,
    required int chapter,
    required int verse,
    required DateTime dateAdded,
    this.note = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.color = const Value.absent(),
  }) : verseText = Value(verseText),
       verseReference = Value(verseReference),
       book = Value(book),
       chapter = Value(chapter),
       verse = Value(verse),
       dateAdded = Value(dateAdded);
  static Insertable<bookmark_model.VerseBookmark> custom({
    Expression<int>? id,
    Expression<int>? remoteId,
    Expression<String>? verseText,
    Expression<String>? verseReference,
    Expression<String>? book,
    Expression<int>? chapter,
    Expression<int>? verse,
    Expression<DateTime>? dateAdded,
    Expression<String>? note,
    Expression<bool>? isFavorite,
    Expression<int>? color,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (verseText != null) 'verse_text': verseText,
      if (verseReference != null) 'verse_reference': verseReference,
      if (book != null) 'book': book,
      if (chapter != null) 'chapter': chapter,
      if (verse != null) 'verse': verse,
      if (dateAdded != null) 'date_added': dateAdded,
      if (note != null) 'note': note,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (color != null) 'color': color,
    });
  }

  VerseBookmarksCompanion copyWith({
    Value<int>? id,
    Value<int?>? remoteId,
    Value<String>? verseText,
    Value<String>? verseReference,
    Value<String>? book,
    Value<int>? chapter,
    Value<int>? verse,
    Value<DateTime>? dateAdded,
    Value<String?>? note,
    Value<bool>? isFavorite,
    Value<int?>? color,
  }) {
    return VerseBookmarksCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      verseText: verseText ?? this.verseText,
      verseReference: verseReference ?? this.verseReference,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      verse: verse ?? this.verse,
      dateAdded: dateAdded ?? this.dateAdded,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
      color: color ?? this.color,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<int>(remoteId.value);
    }
    if (verseText.present) {
      map['verse_text'] = Variable<String>(verseText.value);
    }
    if (verseReference.present) {
      map['verse_reference'] = Variable<String>(verseReference.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verse.present) {
      map['verse'] = Variable<int>(verse.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VerseBookmarksCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('verseText: $verseText, ')
          ..write('verseReference: $verseReference, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('verse: $verse, ')
          ..write('dateAdded: $dateAdded, ')
          ..write('note: $note, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }
}

class $DeletedNotesTable extends DeletedNotes
    with TableInfo<$DeletedNotesTable, DeletedNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeletedNotesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, noteId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeletedNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeletedNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeletedNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
    );
  }

  @override
  $DeletedNotesTable createAlias(String alias) {
    return $DeletedNotesTable(attachedDatabase, alias);
  }
}

class DeletedNote extends DataClass implements Insertable<DeletedNote> {
  final int id;
  final int noteId;
  const DeletedNote({required this.id, required this.noteId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['note_id'] = Variable<int>(noteId);
    return map;
  }

  DeletedNotesCompanion toCompanion(bool nullToAbsent) {
    return DeletedNotesCompanion(id: Value(id), noteId: Value(noteId));
  }

  factory DeletedNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeletedNote(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
    };
  }

  DeletedNote copyWith({int? id, int? noteId}) =>
      DeletedNote(id: id ?? this.id, noteId: noteId ?? this.noteId);
  DeletedNote copyWithCompanion(DeletedNotesCompanion data) {
    return DeletedNote(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeletedNote(')
          ..write('id: $id, ')
          ..write('noteId: $noteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, noteId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeletedNote &&
          other.id == this.id &&
          other.noteId == this.noteId);
}

class DeletedNotesCompanion extends UpdateCompanion<DeletedNote> {
  final Value<int> id;
  final Value<int> noteId;
  const DeletedNotesCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
  });
  DeletedNotesCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
  }) : noteId = Value(noteId);
  static Insertable<DeletedNote> custom({
    Expression<int>? id,
    Expression<int>? noteId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
    });
  }

  DeletedNotesCompanion copyWith({Value<int>? id, Value<int>? noteId}) {
    return DeletedNotesCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedNotesCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId')
          ..write(')'))
        .toString();
  }
}

class $HighlightsTable extends Highlights
    with TableInfo<$HighlightsTable, Highlight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HighlightsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _verseReferenceMeta = const VerificationMeta(
    'verseReference',
  );
  @override
  late final GeneratedColumn<String> verseReference = GeneratedColumn<String>(
    'verse_reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseNumberMeta = const VerificationMeta(
    'verseNumber',
  );
  @override
  late final GeneratedColumn<int> verseNumber = GeneratedColumn<int>(
    'verse_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseTextMeta = const VerificationMeta(
    'verseText',
  );
  @override
  late final GeneratedColumn<String> verseText = GeneratedColumn<String>(
    'verse_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionIdMeta = const VerificationMeta(
    'versionId',
  );
  @override
  late final GeneratedColumn<String> versionId = GeneratedColumn<String>(
    'version_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateCreatedMeta = const VerificationMeta(
    'dateCreated',
  );
  @override
  late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>(
    'date_created',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    verseReference,
    book,
    chapter,
    verseNumber,
    verseText,
    color,
    versionId,
    dateCreated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'highlights';
  @override
  VerificationContext validateIntegrity(
    Insertable<Highlight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('verse_reference')) {
      context.handle(
        _verseReferenceMeta,
        verseReference.isAcceptableOrUnknown(
          data['verse_reference']!,
          _verseReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verseReferenceMeta);
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('verse_number')) {
      context.handle(
        _verseNumberMeta,
        verseNumber.isAcceptableOrUnknown(
          data['verse_number']!,
          _verseNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verseNumberMeta);
    }
    if (data.containsKey('verse_text')) {
      context.handle(
        _verseTextMeta,
        verseText.isAcceptableOrUnknown(data['verse_text']!, _verseTextMeta),
      );
    } else if (isInserting) {
      context.missing(_verseTextMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('version_id')) {
      context.handle(
        _versionIdMeta,
        versionId.isAcceptableOrUnknown(data['version_id']!, _versionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_versionIdMeta);
    }
    if (data.containsKey('date_created')) {
      context.handle(
        _dateCreatedMeta,
        dateCreated.isAcceptableOrUnknown(
          data['date_created']!,
          _dateCreatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateCreatedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Highlight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Highlight(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      verseReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_reference'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      verseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verse_number'],
      )!,
      verseText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_text'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      versionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_id'],
      )!,
      dateCreated: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_created'],
      )!,
    );
  }

  @override
  $HighlightsTable createAlias(String alias) {
    return $HighlightsTable(attachedDatabase, alias);
  }
}

class Highlight extends DataClass implements Insertable<Highlight> {
  final int id;
  final String verseReference;
  final String book;
  final int chapter;
  final int verseNumber;
  final String verseText;
  final String color;
  final String versionId;
  final DateTime dateCreated;
  const Highlight({
    required this.id,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verseNumber,
    required this.verseText,
    required this.color,
    required this.versionId,
    required this.dateCreated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['verse_reference'] = Variable<String>(verseReference);
    map['book'] = Variable<String>(book);
    map['chapter'] = Variable<int>(chapter);
    map['verse_number'] = Variable<int>(verseNumber);
    map['verse_text'] = Variable<String>(verseText);
    map['color'] = Variable<String>(color);
    map['version_id'] = Variable<String>(versionId);
    map['date_created'] = Variable<DateTime>(dateCreated);
    return map;
  }

  HighlightsCompanion toCompanion(bool nullToAbsent) {
    return HighlightsCompanion(
      id: Value(id),
      verseReference: Value(verseReference),
      book: Value(book),
      chapter: Value(chapter),
      verseNumber: Value(verseNumber),
      verseText: Value(verseText),
      color: Value(color),
      versionId: Value(versionId),
      dateCreated: Value(dateCreated),
    );
  }

  factory Highlight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Highlight(
      id: serializer.fromJson<int>(json['id']),
      verseReference: serializer.fromJson<String>(json['verseReference']),
      book: serializer.fromJson<String>(json['book']),
      chapter: serializer.fromJson<int>(json['chapter']),
      verseNumber: serializer.fromJson<int>(json['verseNumber']),
      verseText: serializer.fromJson<String>(json['verseText']),
      color: serializer.fromJson<String>(json['color']),
      versionId: serializer.fromJson<String>(json['versionId']),
      dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'verseReference': serializer.toJson<String>(verseReference),
      'book': serializer.toJson<String>(book),
      'chapter': serializer.toJson<int>(chapter),
      'verseNumber': serializer.toJson<int>(verseNumber),
      'verseText': serializer.toJson<String>(verseText),
      'color': serializer.toJson<String>(color),
      'versionId': serializer.toJson<String>(versionId),
      'dateCreated': serializer.toJson<DateTime>(dateCreated),
    };
  }

  Highlight copyWith({
    int? id,
    String? verseReference,
    String? book,
    int? chapter,
    int? verseNumber,
    String? verseText,
    String? color,
    String? versionId,
    DateTime? dateCreated,
  }) => Highlight(
    id: id ?? this.id,
    verseReference: verseReference ?? this.verseReference,
    book: book ?? this.book,
    chapter: chapter ?? this.chapter,
    verseNumber: verseNumber ?? this.verseNumber,
    verseText: verseText ?? this.verseText,
    color: color ?? this.color,
    versionId: versionId ?? this.versionId,
    dateCreated: dateCreated ?? this.dateCreated,
  );
  Highlight copyWithCompanion(HighlightsCompanion data) {
    return Highlight(
      id: data.id.present ? data.id.value : this.id,
      verseReference: data.verseReference.present
          ? data.verseReference.value
          : this.verseReference,
      book: data.book.present ? data.book.value : this.book,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      verseNumber: data.verseNumber.present
          ? data.verseNumber.value
          : this.verseNumber,
      verseText: data.verseText.present ? data.verseText.value : this.verseText,
      color: data.color.present ? data.color.value : this.color,
      versionId: data.versionId.present ? data.versionId.value : this.versionId,
      dateCreated: data.dateCreated.present
          ? data.dateCreated.value
          : this.dateCreated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Highlight(')
          ..write('id: $id, ')
          ..write('verseReference: $verseReference, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('verseText: $verseText, ')
          ..write('color: $color, ')
          ..write('versionId: $versionId, ')
          ..write('dateCreated: $dateCreated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    verseReference,
    book,
    chapter,
    verseNumber,
    verseText,
    color,
    versionId,
    dateCreated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Highlight &&
          other.id == this.id &&
          other.verseReference == this.verseReference &&
          other.book == this.book &&
          other.chapter == this.chapter &&
          other.verseNumber == this.verseNumber &&
          other.verseText == this.verseText &&
          other.color == this.color &&
          other.versionId == this.versionId &&
          other.dateCreated == this.dateCreated);
}

class HighlightsCompanion extends UpdateCompanion<Highlight> {
  final Value<int> id;
  final Value<String> verseReference;
  final Value<String> book;
  final Value<int> chapter;
  final Value<int> verseNumber;
  final Value<String> verseText;
  final Value<String> color;
  final Value<String> versionId;
  final Value<DateTime> dateCreated;
  const HighlightsCompanion({
    this.id = const Value.absent(),
    this.verseReference = const Value.absent(),
    this.book = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.verseText = const Value.absent(),
    this.color = const Value.absent(),
    this.versionId = const Value.absent(),
    this.dateCreated = const Value.absent(),
  });
  HighlightsCompanion.insert({
    this.id = const Value.absent(),
    required String verseReference,
    required String book,
    required int chapter,
    required int verseNumber,
    required String verseText,
    required String color,
    required String versionId,
    required DateTime dateCreated,
  }) : verseReference = Value(verseReference),
       book = Value(book),
       chapter = Value(chapter),
       verseNumber = Value(verseNumber),
       verseText = Value(verseText),
       color = Value(color),
       versionId = Value(versionId),
       dateCreated = Value(dateCreated);
  static Insertable<Highlight> custom({
    Expression<int>? id,
    Expression<String>? verseReference,
    Expression<String>? book,
    Expression<int>? chapter,
    Expression<int>? verseNumber,
    Expression<String>? verseText,
    Expression<String>? color,
    Expression<String>? versionId,
    Expression<DateTime>? dateCreated,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (verseReference != null) 'verse_reference': verseReference,
      if (book != null) 'book': book,
      if (chapter != null) 'chapter': chapter,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (verseText != null) 'verse_text': verseText,
      if (color != null) 'color': color,
      if (versionId != null) 'version_id': versionId,
      if (dateCreated != null) 'date_created': dateCreated,
    });
  }

  HighlightsCompanion copyWith({
    Value<int>? id,
    Value<String>? verseReference,
    Value<String>? book,
    Value<int>? chapter,
    Value<int>? verseNumber,
    Value<String>? verseText,
    Value<String>? color,
    Value<String>? versionId,
    Value<DateTime>? dateCreated,
  }) {
    return HighlightsCompanion(
      id: id ?? this.id,
      verseReference: verseReference ?? this.verseReference,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      verseNumber: verseNumber ?? this.verseNumber,
      verseText: verseText ?? this.verseText,
      color: color ?? this.color,
      versionId: versionId ?? this.versionId,
      dateCreated: dateCreated ?? this.dateCreated,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (verseReference.present) {
      map['verse_reference'] = Variable<String>(verseReference.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<int>(verseNumber.value);
    }
    if (verseText.present) {
      map['verse_text'] = Variable<String>(verseText.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (versionId.present) {
      map['version_id'] = Variable<String>(versionId.value);
    }
    if (dateCreated.present) {
      map['date_created'] = Variable<DateTime>(dateCreated.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HighlightsCompanion(')
          ..write('id: $id, ')
          ..write('verseReference: $verseReference, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('verseText: $verseText, ')
          ..write('color: $color, ')
          ..write('versionId: $versionId, ')
          ..write('dateCreated: $dateCreated')
          ..write(')'))
        .toString();
  }
}

class $ReadingHistoryTable extends ReadingHistory
    with TableInfo<$ReadingHistoryTable, ReadingHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionIdMeta = const VerificationMeta(
    'versionId',
  );
  @override
  late final GeneratedColumn<String> versionId = GeneratedColumn<String>(
    'version_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReadMeta = const VerificationMeta(
    'lastRead',
  );
  @override
  late final GeneratedColumn<DateTime> lastRead = GeneratedColumn<DateTime>(
    'last_read',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versesReadMeta = const VerificationMeta(
    'versesRead',
  );
  @override
  late final GeneratedColumn<int> versesRead = GeneratedColumn<int>(
    'verses_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    book,
    chapter,
    versionId,
    lastRead,
    versesRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('version_id')) {
      context.handle(
        _versionIdMeta,
        versionId.isAcceptableOrUnknown(data['version_id']!, _versionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_versionIdMeta);
    }
    if (data.containsKey('last_read')) {
      context.handle(
        _lastReadMeta,
        lastRead.isAcceptableOrUnknown(data['last_read']!, _lastReadMeta),
      );
    } else if (isInserting) {
      context.missing(_lastReadMeta);
    }
    if (data.containsKey('verses_read')) {
      context.handle(
        _versesReadMeta,
        versesRead.isAcceptableOrUnknown(data['verses_read']!, _versesReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      versionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_id'],
      )!,
      lastRead: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read'],
      )!,
      versesRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verses_read'],
      )!,
    );
  }

  @override
  $ReadingHistoryTable createAlias(String alias) {
    return $ReadingHistoryTable(attachedDatabase, alias);
  }
}

class ReadingHistoryData extends DataClass
    implements Insertable<ReadingHistoryData> {
  final int id;
  final String book;
  final int chapter;
  final String versionId;
  final DateTime lastRead;
  final int versesRead;
  const ReadingHistoryData({
    required this.id,
    required this.book,
    required this.chapter,
    required this.versionId,
    required this.lastRead,
    required this.versesRead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book'] = Variable<String>(book);
    map['chapter'] = Variable<int>(chapter);
    map['version_id'] = Variable<String>(versionId);
    map['last_read'] = Variable<DateTime>(lastRead);
    map['verses_read'] = Variable<int>(versesRead);
    return map;
  }

  ReadingHistoryCompanion toCompanion(bool nullToAbsent) {
    return ReadingHistoryCompanion(
      id: Value(id),
      book: Value(book),
      chapter: Value(chapter),
      versionId: Value(versionId),
      lastRead: Value(lastRead),
      versesRead: Value(versesRead),
    );
  }

  factory ReadingHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingHistoryData(
      id: serializer.fromJson<int>(json['id']),
      book: serializer.fromJson<String>(json['book']),
      chapter: serializer.fromJson<int>(json['chapter']),
      versionId: serializer.fromJson<String>(json['versionId']),
      lastRead: serializer.fromJson<DateTime>(json['lastRead']),
      versesRead: serializer.fromJson<int>(json['versesRead']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book': serializer.toJson<String>(book),
      'chapter': serializer.toJson<int>(chapter),
      'versionId': serializer.toJson<String>(versionId),
      'lastRead': serializer.toJson<DateTime>(lastRead),
      'versesRead': serializer.toJson<int>(versesRead),
    };
  }

  ReadingHistoryData copyWith({
    int? id,
    String? book,
    int? chapter,
    String? versionId,
    DateTime? lastRead,
    int? versesRead,
  }) => ReadingHistoryData(
    id: id ?? this.id,
    book: book ?? this.book,
    chapter: chapter ?? this.chapter,
    versionId: versionId ?? this.versionId,
    lastRead: lastRead ?? this.lastRead,
    versesRead: versesRead ?? this.versesRead,
  );
  ReadingHistoryData copyWithCompanion(ReadingHistoryCompanion data) {
    return ReadingHistoryData(
      id: data.id.present ? data.id.value : this.id,
      book: data.book.present ? data.book.value : this.book,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      versionId: data.versionId.present ? data.versionId.value : this.versionId,
      lastRead: data.lastRead.present ? data.lastRead.value : this.lastRead,
      versesRead: data.versesRead.present
          ? data.versesRead.value
          : this.versesRead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryData(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('versionId: $versionId, ')
          ..write('lastRead: $lastRead, ')
          ..write('versesRead: $versesRead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, book, chapter, versionId, lastRead, versesRead);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingHistoryData &&
          other.id == this.id &&
          other.book == this.book &&
          other.chapter == this.chapter &&
          other.versionId == this.versionId &&
          other.lastRead == this.lastRead &&
          other.versesRead == this.versesRead);
}

class ReadingHistoryCompanion extends UpdateCompanion<ReadingHistoryData> {
  final Value<int> id;
  final Value<String> book;
  final Value<int> chapter;
  final Value<String> versionId;
  final Value<DateTime> lastRead;
  final Value<int> versesRead;
  const ReadingHistoryCompanion({
    this.id = const Value.absent(),
    this.book = const Value.absent(),
    this.chapter = const Value.absent(),
    this.versionId = const Value.absent(),
    this.lastRead = const Value.absent(),
    this.versesRead = const Value.absent(),
  });
  ReadingHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String book,
    required int chapter,
    required String versionId,
    required DateTime lastRead,
    this.versesRead = const Value.absent(),
  }) : book = Value(book),
       chapter = Value(chapter),
       versionId = Value(versionId),
       lastRead = Value(lastRead);
  static Insertable<ReadingHistoryData> custom({
    Expression<int>? id,
    Expression<String>? book,
    Expression<int>? chapter,
    Expression<String>? versionId,
    Expression<DateTime>? lastRead,
    Expression<int>? versesRead,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (book != null) 'book': book,
      if (chapter != null) 'chapter': chapter,
      if (versionId != null) 'version_id': versionId,
      if (lastRead != null) 'last_read': lastRead,
      if (versesRead != null) 'verses_read': versesRead,
    });
  }

  ReadingHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? book,
    Value<int>? chapter,
    Value<String>? versionId,
    Value<DateTime>? lastRead,
    Value<int>? versesRead,
  }) {
    return ReadingHistoryCompanion(
      id: id ?? this.id,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      versionId: versionId ?? this.versionId,
      lastRead: lastRead ?? this.lastRead,
      versesRead: versesRead ?? this.versesRead,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (versionId.present) {
      map['version_id'] = Variable<String>(versionId.value);
    }
    if (lastRead.present) {
      map['last_read'] = Variable<DateTime>(lastRead.value);
    }
    if (versesRead.present) {
      map['verses_read'] = Variable<int>(versesRead.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingHistoryCompanion(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('versionId: $versionId, ')
          ..write('lastRead: $lastRead, ')
          ..write('versesRead: $versesRead')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastModifiedMeta = const VerificationMeta(
    'lastModified',
  );
  @override
  late final GeneratedColumn<DateTime> lastModified = GeneratedColumn<DateTime>(
    'last_modified',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, value, lastModified];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('last_modified')) {
      context.handle(
        _lastModifiedMeta,
        lastModified.isAcceptableOrUnknown(
          data['last_modified']!,
          _lastModifiedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastModifiedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      lastModified: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_modified'],
      )!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final int id;
  final String key;
  final String value;
  final DateTime lastModified;
  const UserSetting({
    required this.id,
    required this.key,
    required this.value,
    required this.lastModified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['last_modified'] = Variable<DateTime>(lastModified);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      id: Value(id),
      key: Value(key),
      value: Value(value),
      lastModified: Value(lastModified),
    );
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      lastModified: serializer.fromJson<DateTime>(json['lastModified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'lastModified': serializer.toJson<DateTime>(lastModified),
    };
  }

  UserSetting copyWith({
    int? id,
    String? key,
    String? value,
    DateTime? lastModified,
  }) => UserSetting(
    id: id ?? this.id,
    key: key ?? this.key,
    value: value ?? this.value,
    lastModified: lastModified ?? this.lastModified,
  );
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      lastModified: data.lastModified.present
          ? data.lastModified.value
          : this.lastModified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('lastModified: $lastModified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, value, lastModified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.id == this.id &&
          other.key == this.key &&
          other.value == this.value &&
          other.lastModified == this.lastModified);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> lastModified;
  const UserSettingsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.lastModified = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String value,
    required DateTime lastModified,
  }) : key = Value(key),
       value = Value(value),
       lastModified = Value(lastModified);
  static Insertable<UserSetting> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? lastModified,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (lastModified != null) 'last_modified': lastModified,
    });
  }

  UserSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? lastModified,
  }) {
    return UserSettingsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<DateTime>(lastModified.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('lastModified: $lastModified')
          ..write(')'))
        .toString();
  }
}

class $InstalledDatabasesTable extends InstalledDatabases
    with TableInfo<$InstalledDatabasesTable, DbInstalledDatabase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledDatabasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, installedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_databases';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbInstalledDatabase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  DbInstalledDatabase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbInstalledDatabase(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $InstalledDatabasesTable createAlias(String alias) {
    return $InstalledDatabasesTable(attachedDatabase, alias);
  }
}

class DbInstalledDatabase extends DataClass
    implements Insertable<DbInstalledDatabase> {
  final String name;
  final DateTime installedAt;
  const DbInstalledDatabase({required this.name, required this.installedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  InstalledDatabasesCompanion toCompanion(bool nullToAbsent) {
    return InstalledDatabasesCompanion(
      name: Value(name),
      installedAt: Value(installedAt),
    );
  }

  factory DbInstalledDatabase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbInstalledDatabase(
      name: serializer.fromJson<String>(json['name']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  DbInstalledDatabase copyWith({String? name, DateTime? installedAt}) =>
      DbInstalledDatabase(
        name: name ?? this.name,
        installedAt: installedAt ?? this.installedAt,
      );
  DbInstalledDatabase copyWithCompanion(InstalledDatabasesCompanion data) {
    return DbInstalledDatabase(
      name: data.name.present ? data.name.value : this.name,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbInstalledDatabase(')
          ..write('name: $name, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, installedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbInstalledDatabase &&
          other.name == this.name &&
          other.installedAt == this.installedAt);
}

class InstalledDatabasesCompanion extends UpdateCompanion<DbInstalledDatabase> {
  final Value<String> name;
  final Value<DateTime> installedAt;
  final Value<int> rowid;
  const InstalledDatabasesCompanion({
    this.name = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledDatabasesCompanion.insert({
    required String name,
    required DateTime installedAt,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       installedAt = Value(installedAt);
  static Insertable<DbInstalledDatabase> custom({
    Expression<String>? name,
    Expression<DateTime>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledDatabasesCompanion copyWith({
    Value<String>? name,
    Value<DateTime>? installedAt,
    Value<int>? rowid,
  }) {
    return InstalledDatabasesCompanion(
      name: name ?? this.name,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledDatabasesCompanion(')
          ..write('name: $name, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingPlansTable extends ReadingPlans
    with TableInfo<$ReadingPlansTable, DbReadingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _booksMeta = const VerificationMeta('books');
  @override
  late final GeneratedColumn<String> books = GeneratedColumn<String>(
    'books',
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
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    startDate,
    endDate,
    books,
    createdAt,
    reminderEnabled,
    reminderHour,
    reminderMinute,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbReadingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('books')) {
      context.handle(
        _booksMeta,
        books.isAcceptableOrUnknown(data['books']!, _booksMeta),
      );
    } else if (isInserting) {
      context.missing(_booksMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbReadingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbReadingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      books: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}books'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
    );
  }

  @override
  $ReadingPlansTable createAlias(String alias) {
    return $ReadingPlansTable(attachedDatabase, alias);
  }
}

class DbReadingPlan extends DataClass implements Insertable<DbReadingPlan> {
  final String id;
  final String name;
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final String books;
  final DateTime createdAt;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  const DbReadingPlan({
    required this.id,
    required this.name,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.books,
    required this.createdAt,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['books'] = Variable<String>(books);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    return map;
  }

  ReadingPlansCompanion toCompanion(bool nullToAbsent) {
    return ReadingPlansCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      startDate: Value(startDate),
      endDate: Value(endDate),
      books: Value(books),
      createdAt: Value(createdAt),
      reminderEnabled: Value(reminderEnabled),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
    );
  }

  factory DbReadingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbReadingPlan(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      books: serializer.fromJson<String>(json['books']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'books': serializer.toJson<String>(books),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
    };
  }

  DbReadingPlan copyWith({
    String? id,
    String? name,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
    String? books,
    DateTime? createdAt,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) => DbReadingPlan(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    books: books ?? this.books,
    createdAt: createdAt ?? this.createdAt,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
  );
  DbReadingPlan copyWithCompanion(ReadingPlansCompanion data) {
    return DbReadingPlan(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      books: data.books.present ? data.books.value : this.books,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbReadingPlan(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('books: $books, ')
          ..write('createdAt: $createdAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    startDate,
    endDate,
    books,
    createdAt,
    reminderEnabled,
    reminderHour,
    reminderMinute,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbReadingPlan &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.books == this.books &&
          other.createdAt == this.createdAt &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute);
}

class ReadingPlansCompanion extends UpdateCompanion<DbReadingPlan> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<String> books;
  final Value<DateTime> createdAt;
  final Value<bool> reminderEnabled;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<int> rowid;
  const ReadingPlansCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.books = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingPlansCompanion.insert({
    required String id,
    required String name,
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String books,
    required DateTime createdAt,
    this.reminderEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       startDate = Value(startDate),
       endDate = Value(endDate),
       books = Value(books),
       createdAt = Value(createdAt);
  static Insertable<DbReadingPlan> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? books,
    Expression<DateTime>? createdAt,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (books != null) 'books': books,
      if (createdAt != null) 'created_at': createdAt,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<String>? books,
    Value<DateTime>? createdAt,
    Value<bool>? reminderEnabled,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<int>? rowid,
  }) {
    return ReadingPlansCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      books: books ?? this.books,
      createdAt: createdAt ?? this.createdAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (books.present) {
      map['books'] = Variable<String>(books.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPlansCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('books: $books, ')
          ..write('createdAt: $createdAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingPlanAssignmentsTable extends ReadingPlanAssignments
    with TableInfo<$ReadingPlanAssignmentsTable, DbReadingPlanAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingPlanAssignmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reading_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    date,
    book,
    chapter,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_plan_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbReadingPlanAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {planId, date, book, chapter},
  ];
  @override
  DbReadingPlanAssignment map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbReadingPlanAssignment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $ReadingPlanAssignmentsTable createAlias(String alias) {
    return $ReadingPlanAssignmentsTable(attachedDatabase, alias);
  }
}

class DbReadingPlanAssignment extends DataClass
    implements Insertable<DbReadingPlanAssignment> {
  final int id;
  final String planId;
  final DateTime date;
  final String book;
  final int chapter;
  final String status;
  const DbReadingPlanAssignment({
    required this.id,
    required this.planId,
    required this.date,
    required this.book,
    required this.chapter,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plan_id'] = Variable<String>(planId);
    map['date'] = Variable<DateTime>(date);
    map['book'] = Variable<String>(book);
    map['chapter'] = Variable<int>(chapter);
    map['status'] = Variable<String>(status);
    return map;
  }

  ReadingPlanAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return ReadingPlanAssignmentsCompanion(
      id: Value(id),
      planId: Value(planId),
      date: Value(date),
      book: Value(book),
      chapter: Value(chapter),
      status: Value(status),
    );
  }

  factory DbReadingPlanAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbReadingPlanAssignment(
      id: serializer.fromJson<int>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      date: serializer.fromJson<DateTime>(json['date']),
      book: serializer.fromJson<String>(json['book']),
      chapter: serializer.fromJson<int>(json['chapter']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'planId': serializer.toJson<String>(planId),
      'date': serializer.toJson<DateTime>(date),
      'book': serializer.toJson<String>(book),
      'chapter': serializer.toJson<int>(chapter),
      'status': serializer.toJson<String>(status),
    };
  }

  DbReadingPlanAssignment copyWith({
    int? id,
    String? planId,
    DateTime? date,
    String? book,
    int? chapter,
    String? status,
  }) => DbReadingPlanAssignment(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    date: date ?? this.date,
    book: book ?? this.book,
    chapter: chapter ?? this.chapter,
    status: status ?? this.status,
  );
  DbReadingPlanAssignment copyWithCompanion(
    ReadingPlanAssignmentsCompanion data,
  ) {
    return DbReadingPlanAssignment(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      date: data.date.present ? data.date.value : this.date,
      book: data.book.present ? data.book.value : this.book,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbReadingPlanAssignment(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('date: $date, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, planId, date, book, chapter, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbReadingPlanAssignment &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.date == this.date &&
          other.book == this.book &&
          other.chapter == this.chapter &&
          other.status == this.status);
}

class ReadingPlanAssignmentsCompanion
    extends UpdateCompanion<DbReadingPlanAssignment> {
  final Value<int> id;
  final Value<String> planId;
  final Value<DateTime> date;
  final Value<String> book;
  final Value<int> chapter;
  final Value<String> status;
  const ReadingPlanAssignmentsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.date = const Value.absent(),
    this.book = const Value.absent(),
    this.chapter = const Value.absent(),
    this.status = const Value.absent(),
  });
  ReadingPlanAssignmentsCompanion.insert({
    this.id = const Value.absent(),
    required String planId,
    required DateTime date,
    required String book,
    required int chapter,
    this.status = const Value.absent(),
  }) : planId = Value(planId),
       date = Value(date),
       book = Value(book),
       chapter = Value(chapter);
  static Insertable<DbReadingPlanAssignment> custom({
    Expression<int>? id,
    Expression<String>? planId,
    Expression<DateTime>? date,
    Expression<String>? book,
    Expression<int>? chapter,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (date != null) 'date': date,
      if (book != null) 'book': book,
      if (chapter != null) 'chapter': chapter,
      if (status != null) 'status': status,
    });
  }

  ReadingPlanAssignmentsCompanion copyWith({
    Value<int>? id,
    Value<String>? planId,
    Value<DateTime>? date,
    Value<String>? book,
    Value<int>? chapter,
    Value<String>? status,
  }) {
    return ReadingPlanAssignmentsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      date: date ?? this.date,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPlanAssignmentsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('date: $date, ')
          ..write('book: $book, ')
          ..write('chapter: $chapter, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $ReadingPlanRecordsTable extends ReadingPlanRecords
    with TableInfo<$ReadingPlanRecordsTable, DbReadingPlanRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingPlanRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chaptersReadMeta = const VerificationMeta(
    'chaptersRead',
  );
  @override
  late final GeneratedColumn<int> chaptersRead = GeneratedColumn<int>(
    'chapters_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _planChaptersCompletedMeta =
      const VerificationMeta('planChaptersCompleted');
  @override
  late final GeneratedColumn<int> planChaptersCompleted = GeneratedColumn<int>(
    'plan_chapters_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    chaptersRead,
    planChaptersCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_plan_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbReadingPlanRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('chapters_read')) {
      context.handle(
        _chaptersReadMeta,
        chaptersRead.isAcceptableOrUnknown(
          data['chapters_read']!,
          _chaptersReadMeta,
        ),
      );
    }
    if (data.containsKey('plan_chapters_completed')) {
      context.handle(
        _planChaptersCompletedMeta,
        planChaptersCompleted.isAcceptableOrUnknown(
          data['plan_chapters_completed']!,
          _planChaptersCompletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DbReadingPlanRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbReadingPlanRecord(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      chaptersRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapters_read'],
      )!,
      planChaptersCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_chapters_completed'],
      )!,
    );
  }

  @override
  $ReadingPlanRecordsTable createAlias(String alias) {
    return $ReadingPlanRecordsTable(attachedDatabase, alias);
  }
}

class DbReadingPlanRecord extends DataClass
    implements Insertable<DbReadingPlanRecord> {
  final DateTime date;
  final int chaptersRead;
  final int planChaptersCompleted;
  const DbReadingPlanRecord({
    required this.date,
    required this.chaptersRead,
    required this.planChaptersCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<DateTime>(date);
    map['chapters_read'] = Variable<int>(chaptersRead);
    map['plan_chapters_completed'] = Variable<int>(planChaptersCompleted);
    return map;
  }

  ReadingPlanRecordsCompanion toCompanion(bool nullToAbsent) {
    return ReadingPlanRecordsCompanion(
      date: Value(date),
      chaptersRead: Value(chaptersRead),
      planChaptersCompleted: Value(planChaptersCompleted),
    );
  }

  factory DbReadingPlanRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbReadingPlanRecord(
      date: serializer.fromJson<DateTime>(json['date']),
      chaptersRead: serializer.fromJson<int>(json['chaptersRead']),
      planChaptersCompleted: serializer.fromJson<int>(
        json['planChaptersCompleted'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<DateTime>(date),
      'chaptersRead': serializer.toJson<int>(chaptersRead),
      'planChaptersCompleted': serializer.toJson<int>(planChaptersCompleted),
    };
  }

  DbReadingPlanRecord copyWith({
    DateTime? date,
    int? chaptersRead,
    int? planChaptersCompleted,
  }) => DbReadingPlanRecord(
    date: date ?? this.date,
    chaptersRead: chaptersRead ?? this.chaptersRead,
    planChaptersCompleted: planChaptersCompleted ?? this.planChaptersCompleted,
  );
  DbReadingPlanRecord copyWithCompanion(ReadingPlanRecordsCompanion data) {
    return DbReadingPlanRecord(
      date: data.date.present ? data.date.value : this.date,
      chaptersRead: data.chaptersRead.present
          ? data.chaptersRead.value
          : this.chaptersRead,
      planChaptersCompleted: data.planChaptersCompleted.present
          ? data.planChaptersCompleted.value
          : this.planChaptersCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbReadingPlanRecord(')
          ..write('date: $date, ')
          ..write('chaptersRead: $chaptersRead, ')
          ..write('planChaptersCompleted: $planChaptersCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, chaptersRead, planChaptersCompleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbReadingPlanRecord &&
          other.date == this.date &&
          other.chaptersRead == this.chaptersRead &&
          other.planChaptersCompleted == this.planChaptersCompleted);
}

class ReadingPlanRecordsCompanion extends UpdateCompanion<DbReadingPlanRecord> {
  final Value<DateTime> date;
  final Value<int> chaptersRead;
  final Value<int> planChaptersCompleted;
  final Value<int> rowid;
  const ReadingPlanRecordsCompanion({
    this.date = const Value.absent(),
    this.chaptersRead = const Value.absent(),
    this.planChaptersCompleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingPlanRecordsCompanion.insert({
    required DateTime date,
    this.chaptersRead = const Value.absent(),
    this.planChaptersCompleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DbReadingPlanRecord> custom({
    Expression<DateTime>? date,
    Expression<int>? chaptersRead,
    Expression<int>? planChaptersCompleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (chaptersRead != null) 'chapters_read': chaptersRead,
      if (planChaptersCompleted != null)
        'plan_chapters_completed': planChaptersCompleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingPlanRecordsCompanion copyWith({
    Value<DateTime>? date,
    Value<int>? chaptersRead,
    Value<int>? planChaptersCompleted,
    Value<int>? rowid,
  }) {
    return ReadingPlanRecordsCompanion(
      date: date ?? this.date,
      chaptersRead: chaptersRead ?? this.chaptersRead,
      planChaptersCompleted:
          planChaptersCompleted ?? this.planChaptersCompleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (chaptersRead.present) {
      map['chapters_read'] = Variable<int>(chaptersRead.value);
    }
    if (planChaptersCompleted.present) {
      map['plan_chapters_completed'] = Variable<int>(
        planChaptersCompleted.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPlanRecordsCompanion(')
          ..write('date: $date, ')
          ..write('chaptersRead: $chaptersRead, ')
          ..write('planChaptersCompleted: $planChaptersCompleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppStreaksTable extends AppStreaks
    with TableInfo<$AppStreaksTable, DbAppStreak> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStreaksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _longestStreakMeta = const VerificationMeta(
    'longestStreak',
  );
  @override
  late final GeneratedColumn<int> longestStreak = GeneratedColumn<int>(
    'longest_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastActiveDateMeta = const VerificationMeta(
    'lastActiveDate',
  );
  @override
  late final GeneratedColumn<String> lastActiveDate = GeneratedColumn<String>(
    'last_active_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentStreak,
    longestStreak,
    lastActiveDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_streaks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbAppStreak> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('longest_streak')) {
      context.handle(
        _longestStreakMeta,
        longestStreak.isAcceptableOrUnknown(
          data['longest_streak']!,
          _longestStreakMeta,
        ),
      );
    }
    if (data.containsKey('last_active_date')) {
      context.handle(
        _lastActiveDateMeta,
        lastActiveDate.isAcceptableOrUnknown(
          data['last_active_date']!,
          _lastActiveDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbAppStreak map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbAppStreak(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      )!,
      longestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}longest_streak'],
      )!,
      lastActiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_active_date'],
      ),
    );
  }

  @override
  $AppStreaksTable createAlias(String alias) {
    return $AppStreaksTable(attachedDatabase, alias);
  }
}

class DbAppStreak extends DataClass implements Insertable<DbAppStreak> {
  final String id;
  final int currentStreak;
  final int longestStreak;
  final String? lastActiveDate;
  const DbAppStreak({
    required this.id,
    required this.currentStreak,
    required this.longestStreak,
    this.lastActiveDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['current_streak'] = Variable<int>(currentStreak);
    map['longest_streak'] = Variable<int>(longestStreak);
    if (!nullToAbsent || lastActiveDate != null) {
      map['last_active_date'] = Variable<String>(lastActiveDate);
    }
    return map;
  }

  AppStreaksCompanion toCompanion(bool nullToAbsent) {
    return AppStreaksCompanion(
      id: Value(id),
      currentStreak: Value(currentStreak),
      longestStreak: Value(longestStreak),
      lastActiveDate: lastActiveDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActiveDate),
    );
  }

  factory DbAppStreak.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbAppStreak(
      id: serializer.fromJson<String>(json['id']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      longestStreak: serializer.fromJson<int>(json['longestStreak']),
      lastActiveDate: serializer.fromJson<String?>(json['lastActiveDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'longestStreak': serializer.toJson<int>(longestStreak),
      'lastActiveDate': serializer.toJson<String?>(lastActiveDate),
    };
  }

  DbAppStreak copyWith({
    String? id,
    int? currentStreak,
    int? longestStreak,
    Value<String?> lastActiveDate = const Value.absent(),
  }) => DbAppStreak(
    id: id ?? this.id,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    lastActiveDate: lastActiveDate.present
        ? lastActiveDate.value
        : this.lastActiveDate,
  );
  DbAppStreak copyWithCompanion(AppStreaksCompanion data) {
    return DbAppStreak(
      id: data.id.present ? data.id.value : this.id,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      longestStreak: data.longestStreak.present
          ? data.longestStreak.value
          : this.longestStreak,
      lastActiveDate: data.lastActiveDate.present
          ? data.lastActiveDate.value
          : this.lastActiveDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbAppStreak(')
          ..write('id: $id, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('lastActiveDate: $lastActiveDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, currentStreak, longestStreak, lastActiveDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbAppStreak &&
          other.id == this.id &&
          other.currentStreak == this.currentStreak &&
          other.longestStreak == this.longestStreak &&
          other.lastActiveDate == this.lastActiveDate);
}

class AppStreaksCompanion extends UpdateCompanion<DbAppStreak> {
  final Value<String> id;
  final Value<int> currentStreak;
  final Value<int> longestStreak;
  final Value<String?> lastActiveDate;
  final Value<int> rowid;
  const AppStreaksCompanion({
    this.id = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppStreaksCompanion.insert({
    required String id,
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<DbAppStreak> custom({
    Expression<String>? id,
    Expression<int>? currentStreak,
    Expression<int>? longestStreak,
    Expression<String>? lastActiveDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (longestStreak != null) 'longest_streak': longestStreak,
      if (lastActiveDate != null) 'last_active_date': lastActiveDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppStreaksCompanion copyWith({
    Value<String>? id,
    Value<int>? currentStreak,
    Value<int>? longestStreak,
    Value<String?>? lastActiveDate,
    Value<int>? rowid,
  }) {
    return AppStreaksCompanion(
      id: id ?? this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (longestStreak.present) {
      map['longest_streak'] = Variable<int>(longestStreak.value);
    }
    if (lastActiveDate.present) {
      map['last_active_date'] = Variable<String>(lastActiveDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStreaksCompanion(')
          ..write('id: $id, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('lastActiveDate: $lastActiveDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MigrationJournalTable extends MigrationJournal
    with TableInfo<$MigrationJournalTable, DbMigrationJournal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MigrationJournalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dataGroupMeta = const VerificationMeta(
    'dataGroup',
  );
  @override
  late final GeneratedColumn<String> dataGroup = GeneratedColumn<String>(
    'data_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordsMigratedMeta = const VerificationMeta(
    'recordsMigrated',
  );
  @override
  late final GeneratedColumn<int> recordsMigrated = GeneratedColumn<int>(
    'records_migrated',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _migratedAtMeta = const VerificationMeta(
    'migratedAt',
  );
  @override
  late final GeneratedColumn<DateTime> migratedAt = GeneratedColumn<DateTime>(
    'migrated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dataGroup,
    recordsMigrated,
    migratedAt,
    status,
    errorMessage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'migration_journal';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMigrationJournal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('data_group')) {
      context.handle(
        _dataGroupMeta,
        dataGroup.isAcceptableOrUnknown(data['data_group']!, _dataGroupMeta),
      );
    } else if (isInserting) {
      context.missing(_dataGroupMeta);
    }
    if (data.containsKey('records_migrated')) {
      context.handle(
        _recordsMigratedMeta,
        recordsMigrated.isAcceptableOrUnknown(
          data['records_migrated']!,
          _recordsMigratedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordsMigratedMeta);
    }
    if (data.containsKey('migrated_at')) {
      context.handle(
        _migratedAtMeta,
        migratedAt.isAcceptableOrUnknown(data['migrated_at']!, _migratedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_migratedAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dataGroup};
  @override
  DbMigrationJournal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMigrationJournal(
      dataGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_group'],
      )!,
      recordsMigrated: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}records_migrated'],
      )!,
      migratedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}migrated_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
    );
  }

  @override
  $MigrationJournalTable createAlias(String alias) {
    return $MigrationJournalTable(attachedDatabase, alias);
  }
}

class DbMigrationJournal extends DataClass
    implements Insertable<DbMigrationJournal> {
  final String dataGroup;
  final int recordsMigrated;
  final DateTime migratedAt;
  final String status;
  final String? errorMessage;
  const DbMigrationJournal({
    required this.dataGroup,
    required this.recordsMigrated,
    required this.migratedAt,
    required this.status,
    this.errorMessage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['data_group'] = Variable<String>(dataGroup);
    map['records_migrated'] = Variable<int>(recordsMigrated);
    map['migrated_at'] = Variable<DateTime>(migratedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    return map;
  }

  MigrationJournalCompanion toCompanion(bool nullToAbsent) {
    return MigrationJournalCompanion(
      dataGroup: Value(dataGroup),
      recordsMigrated: Value(recordsMigrated),
      migratedAt: Value(migratedAt),
      status: Value(status),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
    );
  }

  factory DbMigrationJournal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMigrationJournal(
      dataGroup: serializer.fromJson<String>(json['dataGroup']),
      recordsMigrated: serializer.fromJson<int>(json['recordsMigrated']),
      migratedAt: serializer.fromJson<DateTime>(json['migratedAt']),
      status: serializer.fromJson<String>(json['status']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dataGroup': serializer.toJson<String>(dataGroup),
      'recordsMigrated': serializer.toJson<int>(recordsMigrated),
      'migratedAt': serializer.toJson<DateTime>(migratedAt),
      'status': serializer.toJson<String>(status),
      'errorMessage': serializer.toJson<String?>(errorMessage),
    };
  }

  DbMigrationJournal copyWith({
    String? dataGroup,
    int? recordsMigrated,
    DateTime? migratedAt,
    String? status,
    Value<String?> errorMessage = const Value.absent(),
  }) => DbMigrationJournal(
    dataGroup: dataGroup ?? this.dataGroup,
    recordsMigrated: recordsMigrated ?? this.recordsMigrated,
    migratedAt: migratedAt ?? this.migratedAt,
    status: status ?? this.status,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
  );
  DbMigrationJournal copyWithCompanion(MigrationJournalCompanion data) {
    return DbMigrationJournal(
      dataGroup: data.dataGroup.present ? data.dataGroup.value : this.dataGroup,
      recordsMigrated: data.recordsMigrated.present
          ? data.recordsMigrated.value
          : this.recordsMigrated,
      migratedAt: data.migratedAt.present
          ? data.migratedAt.value
          : this.migratedAt,
      status: data.status.present ? data.status.value : this.status,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMigrationJournal(')
          ..write('dataGroup: $dataGroup, ')
          ..write('recordsMigrated: $recordsMigrated, ')
          ..write('migratedAt: $migratedAt, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dataGroup, recordsMigrated, migratedAt, status, errorMessage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMigrationJournal &&
          other.dataGroup == this.dataGroup &&
          other.recordsMigrated == this.recordsMigrated &&
          other.migratedAt == this.migratedAt &&
          other.status == this.status &&
          other.errorMessage == this.errorMessage);
}

class MigrationJournalCompanion extends UpdateCompanion<DbMigrationJournal> {
  final Value<String> dataGroup;
  final Value<int> recordsMigrated;
  final Value<DateTime> migratedAt;
  final Value<String> status;
  final Value<String?> errorMessage;
  final Value<int> rowid;
  const MigrationJournalCompanion({
    this.dataGroup = const Value.absent(),
    this.recordsMigrated = const Value.absent(),
    this.migratedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MigrationJournalCompanion.insert({
    required String dataGroup,
    required int recordsMigrated,
    required DateTime migratedAt,
    required String status,
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dataGroup = Value(dataGroup),
       recordsMigrated = Value(recordsMigrated),
       migratedAt = Value(migratedAt),
       status = Value(status);
  static Insertable<DbMigrationJournal> custom({
    Expression<String>? dataGroup,
    Expression<int>? recordsMigrated,
    Expression<DateTime>? migratedAt,
    Expression<String>? status,
    Expression<String>? errorMessage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dataGroup != null) 'data_group': dataGroup,
      if (recordsMigrated != null) 'records_migrated': recordsMigrated,
      if (migratedAt != null) 'migrated_at': migratedAt,
      if (status != null) 'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MigrationJournalCompanion copyWith({
    Value<String>? dataGroup,
    Value<int>? recordsMigrated,
    Value<DateTime>? migratedAt,
    Value<String>? status,
    Value<String?>? errorMessage,
    Value<int>? rowid,
  }) {
    return MigrationJournalCompanion(
      dataGroup: dataGroup ?? this.dataGroup,
      recordsMigrated: recordsMigrated ?? this.recordsMigrated,
      migratedAt: migratedAt ?? this.migratedAt,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dataGroup.present) {
      map['data_group'] = Variable<String>(dataGroup.value);
    }
    if (recordsMigrated.present) {
      map['records_migrated'] = Variable<int>(recordsMigrated.value);
    }
    if (migratedAt.present) {
      map['migrated_at'] = Variable<DateTime>(migratedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MigrationJournalCompanion(')
          ..write('dataGroup: $dataGroup, ')
          ..write('recordsMigrated: $recordsMigrated, ')
          ..write('migratedAt: $migratedAt, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $VerseBookmarksTable verseBookmarks = $VerseBookmarksTable(this);
  late final $DeletedNotesTable deletedNotes = $DeletedNotesTable(this);
  late final $HighlightsTable highlights = $HighlightsTable(this);
  late final $ReadingHistoryTable readingHistory = $ReadingHistoryTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $InstalledDatabasesTable installedDatabases =
      $InstalledDatabasesTable(this);
  late final $ReadingPlansTable readingPlans = $ReadingPlansTable(this);
  late final $ReadingPlanAssignmentsTable readingPlanAssignments =
      $ReadingPlanAssignmentsTable(this);
  late final $ReadingPlanRecordsTable readingPlanRecords =
      $ReadingPlanRecordsTable(this);
  late final $AppStreaksTable appStreaks = $AppStreaksTable(this);
  late final $MigrationJournalTable migrationJournal = $MigrationJournalTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notes,
    verseBookmarks,
    deletedNotes,
    highlights,
    readingHistory,
    userSettings,
    installedDatabases,
    readingPlans,
    readingPlanAssignments,
    readingPlanRecords,
    appStreaks,
    migrationJournal,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reading_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('reading_plan_assignments', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      Value<int> localId,
      Value<int?> id,
      required String title,
      required String content,
      Value<String?> verse,
      Value<String?> verseReference,
      Value<String?> book,
      Value<int?> chapter,
      Value<String?> verseNumber,
      Value<String?> userId,
      required DateTime date,
      required DateTime lastModified,
      Value<bool> isBookmark,
      Value<bool> isLocalOnly,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<int> localId,
      Value<int?> id,
      Value<String> title,
      Value<String> content,
      Value<String?> verse,
      Value<String?> verseReference,
      Value<String?> book,
      Value<int?> chapter,
      Value<String?> verseNumber,
      Value<String?> userId,
      Value<DateTime> date,
      Value<DateTime> lastModified,
      Value<bool> isBookmark,
      Value<bool> isLocalOnly,
    });

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBookmark => $composableBuilder(
    column: $table.isBookmark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocalOnly => $composableBuilder(
    column: $table.isLocalOnly,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBookmark => $composableBuilder(
    column: $table.isBookmark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocalOnly => $composableBuilder(
    column: $table.isLocalOnly,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get verse =>
      $composableBuilder(column: $table.verse, builder: (column) => column);

  GeneratedColumn<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get book =>
      $composableBuilder(column: $table.book, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBookmark => $composableBuilder(
    column: $table.isBookmark,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLocalOnly => $composableBuilder(
    column: $table.isLocalOnly,
    builder: (column) => column,
  );
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          note_model.Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (
            note_model.Note,
            BaseReferences<_$AppDatabase, $NotesTable, note_model.Note>,
          ),
          note_model.Note,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> verse = const Value.absent(),
                Value<String?> verseReference = const Value.absent(),
                Value<String?> book = const Value.absent(),
                Value<int?> chapter = const Value.absent(),
                Value<String?> verseNumber = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime> lastModified = const Value.absent(),
                Value<bool> isBookmark = const Value.absent(),
                Value<bool> isLocalOnly = const Value.absent(),
              }) => NotesCompanion(
                localId: localId,
                id: id,
                title: title,
                content: content,
                verse: verse,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verseNumber: verseNumber,
                userId: userId,
                date: date,
                lastModified: lastModified,
                isBookmark: isBookmark,
                isLocalOnly: isLocalOnly,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<int?> id = const Value.absent(),
                required String title,
                required String content,
                Value<String?> verse = const Value.absent(),
                Value<String?> verseReference = const Value.absent(),
                Value<String?> book = const Value.absent(),
                Value<int?> chapter = const Value.absent(),
                Value<String?> verseNumber = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                required DateTime date,
                required DateTime lastModified,
                Value<bool> isBookmark = const Value.absent(),
                Value<bool> isLocalOnly = const Value.absent(),
              }) => NotesCompanion.insert(
                localId: localId,
                id: id,
                title: title,
                content: content,
                verse: verse,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verseNumber: verseNumber,
                userId: userId,
                date: date,
                lastModified: lastModified,
                isBookmark: isBookmark,
                isLocalOnly: isLocalOnly,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, note_model.Note>(table),
                  BaseReferences<_$AppDatabase, $NotesTable, note_model.Note>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      note_model.Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (
        note_model.Note,
        BaseReferences<_$AppDatabase, $NotesTable, note_model.Note>,
      ),
      note_model.Note,
      PrefetchHooks Function()
    >;
typedef $$VerseBookmarksTableCreateCompanionBuilder =
    VerseBookmarksCompanion Function({
      Value<int> id,
      Value<int?> remoteId,
      required String verseText,
      required String verseReference,
      required String book,
      required int chapter,
      required int verse,
      required DateTime dateAdded,
      Value<String?> note,
      Value<bool> isFavorite,
      Value<int?> color,
    });
typedef $$VerseBookmarksTableUpdateCompanionBuilder =
    VerseBookmarksCompanion Function({
      Value<int> id,
      Value<int?> remoteId,
      Value<String> verseText,
      Value<String> verseReference,
      Value<String> book,
      Value<int> chapter,
      Value<int> verse,
      Value<DateTime> dateAdded,
      Value<String?> note,
      Value<bool> isFavorite,
      Value<int?> color,
    });

class $$VerseBookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $VerseBookmarksTable> {
  $$VerseBookmarksTableFilterComposer({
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

  ColumnFilters<int> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseText => $composableBuilder(
    column: $table.verseText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VerseBookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $VerseBookmarksTable> {
  $$VerseBookmarksTableOrderingComposer({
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

  ColumnOrderings<int> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseText => $composableBuilder(
    column: $table.verseText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verse => $composableBuilder(
    column: $table.verse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VerseBookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $VerseBookmarksTable> {
  $$VerseBookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get verseText =>
      $composableBuilder(column: $table.verseText, builder: (column) => column);

  GeneratedColumn<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get book =>
      $composableBuilder(column: $table.book, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get verse =>
      $composableBuilder(column: $table.verse, builder: (column) => column);

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$VerseBookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VerseBookmarksTable,
          bookmark_model.VerseBookmark,
          $$VerseBookmarksTableFilterComposer,
          $$VerseBookmarksTableOrderingComposer,
          $$VerseBookmarksTableAnnotationComposer,
          $$VerseBookmarksTableCreateCompanionBuilder,
          $$VerseBookmarksTableUpdateCompanionBuilder,
          (
            bookmark_model.VerseBookmark,
            BaseReferences<
              _$AppDatabase,
              $VerseBookmarksTable,
              bookmark_model.VerseBookmark
            >,
          ),
          bookmark_model.VerseBookmark,
          PrefetchHooks Function()
        > {
  $$VerseBookmarksTableTableManager(
    _$AppDatabase db,
    $VerseBookmarksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VerseBookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VerseBookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VerseBookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> remoteId = const Value.absent(),
                Value<String> verseText = const Value.absent(),
                Value<String> verseReference = const Value.absent(),
                Value<String> book = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<int> verse = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int?> color = const Value.absent(),
              }) => VerseBookmarksCompanion(
                id: id,
                remoteId: remoteId,
                verseText: verseText,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verse: verse,
                dateAdded: dateAdded,
                note: note,
                isFavorite: isFavorite,
                color: color,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> remoteId = const Value.absent(),
                required String verseText,
                required String verseReference,
                required String book,
                required int chapter,
                required int verse,
                required DateTime dateAdded,
                Value<String?> note = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int?> color = const Value.absent(),
              }) => VerseBookmarksCompanion.insert(
                id: id,
                remoteId: remoteId,
                verseText: verseText,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verse: verse,
                dateAdded: dateAdded,
                note: note,
                isFavorite: isFavorite,
                color: color,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VerseBookmarksTable,
                    bookmark_model.VerseBookmark
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VerseBookmarksTable,
                    bookmark_model.VerseBookmark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VerseBookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VerseBookmarksTable,
      bookmark_model.VerseBookmark,
      $$VerseBookmarksTableFilterComposer,
      $$VerseBookmarksTableOrderingComposer,
      $$VerseBookmarksTableAnnotationComposer,
      $$VerseBookmarksTableCreateCompanionBuilder,
      $$VerseBookmarksTableUpdateCompanionBuilder,
      (
        bookmark_model.VerseBookmark,
        BaseReferences<
          _$AppDatabase,
          $VerseBookmarksTable,
          bookmark_model.VerseBookmark
        >,
      ),
      bookmark_model.VerseBookmark,
      PrefetchHooks Function()
    >;
typedef $$DeletedNotesTableCreateCompanionBuilder =
    DeletedNotesCompanion Function({Value<int> id, required int noteId});
typedef $$DeletedNotesTableUpdateCompanionBuilder =
    DeletedNotesCompanion Function({Value<int> id, Value<int> noteId});

class $$DeletedNotesTableFilterComposer
    extends Composer<_$AppDatabase, $DeletedNotesTable> {
  $$DeletedNotesTableFilterComposer({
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

  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeletedNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $DeletedNotesTable> {
  $$DeletedNotesTableOrderingComposer({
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

  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeletedNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeletedNotesTable> {
  $$DeletedNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);
}

class $$DeletedNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeletedNotesTable,
          DeletedNote,
          $$DeletedNotesTableFilterComposer,
          $$DeletedNotesTableOrderingComposer,
          $$DeletedNotesTableAnnotationComposer,
          $$DeletedNotesTableCreateCompanionBuilder,
          $$DeletedNotesTableUpdateCompanionBuilder,
          (
            DeletedNote,
            BaseReferences<_$AppDatabase, $DeletedNotesTable, DeletedNote>,
          ),
          DeletedNote,
          PrefetchHooks Function()
        > {
  $$DeletedNotesTableTableManager(_$AppDatabase db, $DeletedNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeletedNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeletedNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeletedNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> noteId = const Value.absent(),
              }) => DeletedNotesCompanion(id: id, noteId: noteId),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required int noteId}) =>
                  DeletedNotesCompanion.insert(id: id, noteId: noteId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeletedNotesTable, DeletedNote>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DeletedNotesTable,
                    DeletedNote
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeletedNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeletedNotesTable,
      DeletedNote,
      $$DeletedNotesTableFilterComposer,
      $$DeletedNotesTableOrderingComposer,
      $$DeletedNotesTableAnnotationComposer,
      $$DeletedNotesTableCreateCompanionBuilder,
      $$DeletedNotesTableUpdateCompanionBuilder,
      (
        DeletedNote,
        BaseReferences<_$AppDatabase, $DeletedNotesTable, DeletedNote>,
      ),
      DeletedNote,
      PrefetchHooks Function()
    >;
typedef $$HighlightsTableCreateCompanionBuilder =
    HighlightsCompanion Function({
      Value<int> id,
      required String verseReference,
      required String book,
      required int chapter,
      required int verseNumber,
      required String verseText,
      required String color,
      required String versionId,
      required DateTime dateCreated,
    });
typedef $$HighlightsTableUpdateCompanionBuilder =
    HighlightsCompanion Function({
      Value<int> id,
      Value<String> verseReference,
      Value<String> book,
      Value<int> chapter,
      Value<int> verseNumber,
      Value<String> verseText,
      Value<String> color,
      Value<String> versionId,
      Value<DateTime> dateCreated,
    });

class $$HighlightsTableFilterComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableFilterComposer({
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

  ColumnFilters<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseText => $composableBuilder(
    column: $table.verseText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionId => $composableBuilder(
    column: $table.versionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateCreated => $composableBuilder(
    column: $table.dateCreated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HighlightsTableOrderingComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableOrderingComposer({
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

  ColumnOrderings<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseText => $composableBuilder(
    column: $table.verseText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionId => $composableBuilder(
    column: $table.versionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
    column: $table.dateCreated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HighlightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get verseReference => $composableBuilder(
    column: $table.verseReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get book =>
      $composableBuilder(column: $table.book, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<int> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verseText =>
      $composableBuilder(column: $table.verseText, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get versionId =>
      $composableBuilder(column: $table.versionId, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
    column: $table.dateCreated,
    builder: (column) => column,
  );
}

class $$HighlightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HighlightsTable,
          Highlight,
          $$HighlightsTableFilterComposer,
          $$HighlightsTableOrderingComposer,
          $$HighlightsTableAnnotationComposer,
          $$HighlightsTableCreateCompanionBuilder,
          $$HighlightsTableUpdateCompanionBuilder,
          (
            Highlight,
            BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>,
          ),
          Highlight,
          PrefetchHooks Function()
        > {
  $$HighlightsTableTableManager(_$AppDatabase db, $HighlightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HighlightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HighlightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HighlightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> verseReference = const Value.absent(),
                Value<String> book = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<int> verseNumber = const Value.absent(),
                Value<String> verseText = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> versionId = const Value.absent(),
                Value<DateTime> dateCreated = const Value.absent(),
              }) => HighlightsCompanion(
                id: id,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verseNumber: verseNumber,
                verseText: verseText,
                color: color,
                versionId: versionId,
                dateCreated: dateCreated,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String verseReference,
                required String book,
                required int chapter,
                required int verseNumber,
                required String verseText,
                required String color,
                required String versionId,
                required DateTime dateCreated,
              }) => HighlightsCompanion.insert(
                id: id,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verseNumber: verseNumber,
                verseText: verseText,
                color: color,
                versionId: versionId,
                dateCreated: dateCreated,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HighlightsTable, Highlight>(table),
                  BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HighlightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HighlightsTable,
      Highlight,
      $$HighlightsTableFilterComposer,
      $$HighlightsTableOrderingComposer,
      $$HighlightsTableAnnotationComposer,
      $$HighlightsTableCreateCompanionBuilder,
      $$HighlightsTableUpdateCompanionBuilder,
      (Highlight, BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>),
      Highlight,
      PrefetchHooks Function()
    >;
typedef $$ReadingHistoryTableCreateCompanionBuilder =
    ReadingHistoryCompanion Function({
      Value<int> id,
      required String book,
      required int chapter,
      required String versionId,
      required DateTime lastRead,
      Value<int> versesRead,
    });
typedef $$ReadingHistoryTableUpdateCompanionBuilder =
    ReadingHistoryCompanion Function({
      Value<int> id,
      Value<String> book,
      Value<int> chapter,
      Value<String> versionId,
      Value<DateTime> lastRead,
      Value<int> versesRead,
    });

class $$ReadingHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableFilterComposer({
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

  ColumnFilters<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionId => $composableBuilder(
    column: $table.versionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastRead => $composableBuilder(
    column: $table.lastRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versesRead => $composableBuilder(
    column: $table.versesRead,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionId => $composableBuilder(
    column: $table.versionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastRead => $composableBuilder(
    column: $table.lastRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versesRead => $composableBuilder(
    column: $table.versesRead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingHistoryTable> {
  $$ReadingHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get book =>
      $composableBuilder(column: $table.book, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get versionId =>
      $composableBuilder(column: $table.versionId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastRead =>
      $composableBuilder(column: $table.lastRead, builder: (column) => column);

  GeneratedColumn<int> get versesRead => $composableBuilder(
    column: $table.versesRead,
    builder: (column) => column,
  );
}

class $$ReadingHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingHistoryTable,
          ReadingHistoryData,
          $$ReadingHistoryTableFilterComposer,
          $$ReadingHistoryTableOrderingComposer,
          $$ReadingHistoryTableAnnotationComposer,
          $$ReadingHistoryTableCreateCompanionBuilder,
          $$ReadingHistoryTableUpdateCompanionBuilder,
          (
            ReadingHistoryData,
            BaseReferences<
              _$AppDatabase,
              $ReadingHistoryTable,
              ReadingHistoryData
            >,
          ),
          ReadingHistoryData,
          PrefetchHooks Function()
        > {
  $$ReadingHistoryTableTableManager(
    _$AppDatabase db,
    $ReadingHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> book = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<String> versionId = const Value.absent(),
                Value<DateTime> lastRead = const Value.absent(),
                Value<int> versesRead = const Value.absent(),
              }) => ReadingHistoryCompanion(
                id: id,
                book: book,
                chapter: chapter,
                versionId: versionId,
                lastRead: lastRead,
                versesRead: versesRead,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String book,
                required int chapter,
                required String versionId,
                required DateTime lastRead,
                Value<int> versesRead = const Value.absent(),
              }) => ReadingHistoryCompanion.insert(
                id: id,
                book: book,
                chapter: chapter,
                versionId: versionId,
                lastRead: lastRead,
                versesRead: versesRead,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingHistoryTable, ReadingHistoryData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingHistoryTable,
                    ReadingHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingHistoryTable,
      ReadingHistoryData,
      $$ReadingHistoryTableFilterComposer,
      $$ReadingHistoryTableOrderingComposer,
      $$ReadingHistoryTableAnnotationComposer,
      $$ReadingHistoryTableCreateCompanionBuilder,
      $$ReadingHistoryTableUpdateCompanionBuilder,
      (
        ReadingHistoryData,
        BaseReferences<_$AppDatabase, $ReadingHistoryTable, ReadingHistoryData>,
      ),
      ReadingHistoryData,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> id,
      required String key,
      required String value,
      required DateTime lastModified,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> value,
      Value<DateTime> lastModified,
    });

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get lastModified => $composableBuilder(
    column: $table.lastModified,
    builder: (column) => column,
  );
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSetting,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (
            UserSetting,
            BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>,
          ),
          UserSetting,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> lastModified = const Value.absent(),
              }) => UserSettingsCompanion(
                id: id,
                key: key,
                value: value,
                lastModified: lastModified,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                required String value,
                required DateTime lastModified,
              }) => UserSettingsCompanion.insert(
                id: id,
                key: key,
                value: value,
                lastModified: lastModified,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserSettingsTable,
                    UserSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSetting,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (
        UserSetting,
        BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>,
      ),
      UserSetting,
      PrefetchHooks Function()
    >;
typedef $$InstalledDatabasesTableCreateCompanionBuilder =
    InstalledDatabasesCompanion Function({
      required String name,
      required DateTime installedAt,
      Value<int> rowid,
    });
typedef $$InstalledDatabasesTableUpdateCompanionBuilder =
    InstalledDatabasesCompanion Function({
      Value<String> name,
      Value<DateTime> installedAt,
      Value<int> rowid,
    });

class $$InstalledDatabasesTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledDatabasesTable> {
  $$InstalledDatabasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledDatabasesTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledDatabasesTable> {
  $$InstalledDatabasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledDatabasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledDatabasesTable> {
  $$InstalledDatabasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$InstalledDatabasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledDatabasesTable,
          DbInstalledDatabase,
          $$InstalledDatabasesTableFilterComposer,
          $$InstalledDatabasesTableOrderingComposer,
          $$InstalledDatabasesTableAnnotationComposer,
          $$InstalledDatabasesTableCreateCompanionBuilder,
          $$InstalledDatabasesTableUpdateCompanionBuilder,
          (
            DbInstalledDatabase,
            BaseReferences<
              _$AppDatabase,
              $InstalledDatabasesTable,
              DbInstalledDatabase
            >,
          ),
          DbInstalledDatabase,
          PrefetchHooks Function()
        > {
  $$InstalledDatabasesTableTableManager(
    _$AppDatabase db,
    $InstalledDatabasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledDatabasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledDatabasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledDatabasesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledDatabasesCompanion(
                name: name,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required DateTime installedAt,
                Value<int> rowid = const Value.absent(),
              }) => InstalledDatabasesCompanion.insert(
                name: name,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstalledDatabasesTable, DbInstalledDatabase>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $InstalledDatabasesTable,
                    DbInstalledDatabase
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledDatabasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledDatabasesTable,
      DbInstalledDatabase,
      $$InstalledDatabasesTableFilterComposer,
      $$InstalledDatabasesTableOrderingComposer,
      $$InstalledDatabasesTableAnnotationComposer,
      $$InstalledDatabasesTableCreateCompanionBuilder,
      $$InstalledDatabasesTableUpdateCompanionBuilder,
      (
        DbInstalledDatabase,
        BaseReferences<
          _$AppDatabase,
          $InstalledDatabasesTable,
          DbInstalledDatabase
        >,
      ),
      DbInstalledDatabase,
      PrefetchHooks Function()
    >;
typedef $$ReadingPlansTableCreateCompanionBuilder =
    ReadingPlansCompanion Function({
      required String id,
      required String name,
      required String type,
      required DateTime startDate,
      required DateTime endDate,
      required String books,
      required DateTime createdAt,
      Value<bool> reminderEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> rowid,
    });
typedef $$ReadingPlansTableUpdateCompanionBuilder =
    ReadingPlansCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<String> books,
      Value<DateTime> createdAt,
      Value<bool> reminderEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> rowid,
    });

final class $$ReadingPlansTableReferences
    extends BaseReferences<_$AppDatabase, $ReadingPlansTable, DbReadingPlan> {
  $$ReadingPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $ReadingPlanAssignmentsTable,
    List<DbReadingPlanAssignment>
  >
  _readingPlanAssignmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.readingPlanAssignments,
        aliasName: 'reading_plans__id__reading_plan_assignments__plan_id',
      );

  $$ReadingPlanAssignmentsTableProcessedTableManager
  get readingPlanAssignmentsRefs {
    final manager = $$ReadingPlanAssignmentsTableTableManager(
      $_db,
      $_db.readingPlanAssignments,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _readingPlanAssignmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReadingPlansTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingPlansTable> {
  $$ReadingPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get books => $composableBuilder(
    column: $table.books,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> readingPlanAssignmentsRefs(
    Expression<bool> Function($$ReadingPlanAssignmentsTableFilterComposer f) f,
  ) {
    final $$ReadingPlanAssignmentsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.readingPlanAssignments,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReadingPlanAssignmentsTableFilterComposer(
                $db: $db,
                $table: $db.readingPlanAssignments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReadingPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingPlansTable> {
  $$ReadingPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get books => $composableBuilder(
    column: $table.books,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingPlansTable> {
  $$ReadingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get books =>
      $composableBuilder(column: $table.books, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  Expression<T> readingPlanAssignmentsRefs<T extends Object>(
    Expression<T> Function($$ReadingPlanAssignmentsTableAnnotationComposer a) f,
  ) {
    final $$ReadingPlanAssignmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.readingPlanAssignments,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReadingPlanAssignmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.readingPlanAssignments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ReadingPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingPlansTable,
          DbReadingPlan,
          $$ReadingPlansTableFilterComposer,
          $$ReadingPlansTableOrderingComposer,
          $$ReadingPlansTableAnnotationComposer,
          $$ReadingPlansTableCreateCompanionBuilder,
          $$ReadingPlansTableUpdateCompanionBuilder,
          (DbReadingPlan, $$ReadingPlansTableReferences),
          DbReadingPlan,
          PrefetchHooks Function({bool readingPlanAssignmentsRefs})
        > {
  $$ReadingPlansTableTableManager(_$AppDatabase db, $ReadingPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<String> books = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingPlansCompanion(
                id: id,
                name: name,
                type: type,
                startDate: startDate,
                endDate: endDate,
                books: books,
                createdAt: createdAt,
                reminderEnabled: reminderEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                required DateTime startDate,
                required DateTime endDate,
                required String books,
                required DateTime createdAt,
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingPlansCompanion.insert(
                id: id,
                name: name,
                type: type,
                startDate: startDate,
                endDate: endDate,
                books: books,
                createdAt: createdAt,
                reminderEnabled: reminderEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingPlansTable, DbReadingPlan>(table),
                  $$ReadingPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({readingPlanAssignmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (readingPlanAssignmentsRefs) db.readingPlanAssignments,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (readingPlanAssignmentsRefs)
                    await $_getPrefetchedData<
                      DbReadingPlan,
                      $ReadingPlansTable,
                      DbReadingPlanAssignment
                    >(
                      currentTable: table,
                      referencedTable: $$ReadingPlansTableReferences
                          ._readingPlanAssignmentsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ReadingPlansTableReferences(
                            db,
                            table,
                            p0,
                          ).readingPlanAssignmentsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.planId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReadingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingPlansTable,
      DbReadingPlan,
      $$ReadingPlansTableFilterComposer,
      $$ReadingPlansTableOrderingComposer,
      $$ReadingPlansTableAnnotationComposer,
      $$ReadingPlansTableCreateCompanionBuilder,
      $$ReadingPlansTableUpdateCompanionBuilder,
      (DbReadingPlan, $$ReadingPlansTableReferences),
      DbReadingPlan,
      PrefetchHooks Function({bool readingPlanAssignmentsRefs})
    >;
typedef $$ReadingPlanAssignmentsTableCreateCompanionBuilder =
    ReadingPlanAssignmentsCompanion Function({
      Value<int> id,
      required String planId,
      required DateTime date,
      required String book,
      required int chapter,
      Value<String> status,
    });
typedef $$ReadingPlanAssignmentsTableUpdateCompanionBuilder =
    ReadingPlanAssignmentsCompanion Function({
      Value<int> id,
      Value<String> planId,
      Value<DateTime> date,
      Value<String> book,
      Value<int> chapter,
      Value<String> status,
    });

final class $$ReadingPlanAssignmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReadingPlanAssignmentsTable,
          DbReadingPlanAssignment
        > {
  $$ReadingPlanAssignmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ReadingPlansTable _planIdTable(_$AppDatabase db) => db.readingPlans
      .createAlias('reading_plan_assignments__plan_id__reading_plans__id');

  $$ReadingPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$ReadingPlansTableTableManager(
      $_db,
      $_db.readingPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingPlanAssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingPlanAssignmentsTable> {
  $$ReadingPlanAssignmentsTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$ReadingPlansTableFilterComposer get planId {
    final $$ReadingPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.readingPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingPlansTableFilterComposer(
            $db: $db,
            $table: $db.readingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingPlanAssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingPlanAssignmentsTable> {
  $$ReadingPlanAssignmentsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get book => $composableBuilder(
    column: $table.book,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReadingPlansTableOrderingComposer get planId {
    final $$ReadingPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.readingPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingPlansTableOrderingComposer(
            $db: $db,
            $table: $db.readingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingPlanAssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingPlanAssignmentsTable> {
  $$ReadingPlanAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get book =>
      $composableBuilder(column: $table.book, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$ReadingPlansTableAnnotationComposer get planId {
    final $$ReadingPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.readingPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.readingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingPlanAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingPlanAssignmentsTable,
          DbReadingPlanAssignment,
          $$ReadingPlanAssignmentsTableFilterComposer,
          $$ReadingPlanAssignmentsTableOrderingComposer,
          $$ReadingPlanAssignmentsTableAnnotationComposer,
          $$ReadingPlanAssignmentsTableCreateCompanionBuilder,
          $$ReadingPlanAssignmentsTableUpdateCompanionBuilder,
          (DbReadingPlanAssignment, $$ReadingPlanAssignmentsTableReferences),
          DbReadingPlanAssignment,
          PrefetchHooks Function({bool planId})
        > {
  $$ReadingPlanAssignmentsTableTableManager(
    _$AppDatabase db,
    $ReadingPlanAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingPlanAssignmentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReadingPlanAssignmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReadingPlanAssignmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> book = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => ReadingPlanAssignmentsCompanion(
                id: id,
                planId: planId,
                date: date,
                book: book,
                chapter: chapter,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String planId,
                required DateTime date,
                required String book,
                required int chapter,
                Value<String> status = const Value.absent(),
              }) => ReadingPlanAssignmentsCompanion.insert(
                id: id,
                planId: planId,
                date: date,
                book: book,
                chapter: chapter,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ReadingPlanAssignmentsTable,
                    DbReadingPlanAssignment
                  >(table),
                  $$ReadingPlanAssignmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (planId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.planId,
                                referencedTable:
                                    $$ReadingPlanAssignmentsTableReferences
                                        ._planIdTable(db),
                                referencedColumn:
                                    $$ReadingPlanAssignmentsTableReferences
                                        ._planIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadingPlanAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingPlanAssignmentsTable,
      DbReadingPlanAssignment,
      $$ReadingPlanAssignmentsTableFilterComposer,
      $$ReadingPlanAssignmentsTableOrderingComposer,
      $$ReadingPlanAssignmentsTableAnnotationComposer,
      $$ReadingPlanAssignmentsTableCreateCompanionBuilder,
      $$ReadingPlanAssignmentsTableUpdateCompanionBuilder,
      (DbReadingPlanAssignment, $$ReadingPlanAssignmentsTableReferences),
      DbReadingPlanAssignment,
      PrefetchHooks Function({bool planId})
    >;
typedef $$ReadingPlanRecordsTableCreateCompanionBuilder =
    ReadingPlanRecordsCompanion Function({
      required DateTime date,
      Value<int> chaptersRead,
      Value<int> planChaptersCompleted,
      Value<int> rowid,
    });
typedef $$ReadingPlanRecordsTableUpdateCompanionBuilder =
    ReadingPlanRecordsCompanion Function({
      Value<DateTime> date,
      Value<int> chaptersRead,
      Value<int> planChaptersCompleted,
      Value<int> rowid,
    });

class $$ReadingPlanRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingPlanRecordsTable> {
  $$ReadingPlanRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chaptersRead => $composableBuilder(
    column: $table.chaptersRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planChaptersCompleted => $composableBuilder(
    column: $table.planChaptersCompleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingPlanRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingPlanRecordsTable> {
  $$ReadingPlanRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chaptersRead => $composableBuilder(
    column: $table.chaptersRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planChaptersCompleted => $composableBuilder(
    column: $table.planChaptersCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingPlanRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingPlanRecordsTable> {
  $$ReadingPlanRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get chaptersRead => $composableBuilder(
    column: $table.chaptersRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get planChaptersCompleted => $composableBuilder(
    column: $table.planChaptersCompleted,
    builder: (column) => column,
  );
}

class $$ReadingPlanRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingPlanRecordsTable,
          DbReadingPlanRecord,
          $$ReadingPlanRecordsTableFilterComposer,
          $$ReadingPlanRecordsTableOrderingComposer,
          $$ReadingPlanRecordsTableAnnotationComposer,
          $$ReadingPlanRecordsTableCreateCompanionBuilder,
          $$ReadingPlanRecordsTableUpdateCompanionBuilder,
          (
            DbReadingPlanRecord,
            BaseReferences<
              _$AppDatabase,
              $ReadingPlanRecordsTable,
              DbReadingPlanRecord
            >,
          ),
          DbReadingPlanRecord,
          PrefetchHooks Function()
        > {
  $$ReadingPlanRecordsTableTableManager(
    _$AppDatabase db,
    $ReadingPlanRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingPlanRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingPlanRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingPlanRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> date = const Value.absent(),
                Value<int> chaptersRead = const Value.absent(),
                Value<int> planChaptersCompleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingPlanRecordsCompanion(
                date: date,
                chaptersRead: chaptersRead,
                planChaptersCompleted: planChaptersCompleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime date,
                Value<int> chaptersRead = const Value.absent(),
                Value<int> planChaptersCompleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingPlanRecordsCompanion.insert(
                date: date,
                chaptersRead: chaptersRead,
                planChaptersCompleted: planChaptersCompleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingPlanRecordsTable, DbReadingPlanRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingPlanRecordsTable,
                    DbReadingPlanRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingPlanRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingPlanRecordsTable,
      DbReadingPlanRecord,
      $$ReadingPlanRecordsTableFilterComposer,
      $$ReadingPlanRecordsTableOrderingComposer,
      $$ReadingPlanRecordsTableAnnotationComposer,
      $$ReadingPlanRecordsTableCreateCompanionBuilder,
      $$ReadingPlanRecordsTableUpdateCompanionBuilder,
      (
        DbReadingPlanRecord,
        BaseReferences<
          _$AppDatabase,
          $ReadingPlanRecordsTable,
          DbReadingPlanRecord
        >,
      ),
      DbReadingPlanRecord,
      PrefetchHooks Function()
    >;
typedef $$AppStreaksTableCreateCompanionBuilder =
    AppStreaksCompanion Function({
      required String id,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<String?> lastActiveDate,
      Value<int> rowid,
    });
typedef $$AppStreaksTableUpdateCompanionBuilder =
    AppStreaksCompanion Function({
      Value<String> id,
      Value<int> currentStreak,
      Value<int> longestStreak,
      Value<String?> lastActiveDate,
      Value<int> rowid,
    });

class $$AppStreaksTableFilterComposer
    extends Composer<_$AppDatabase, $AppStreaksTable> {
  $$AppStreaksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppStreaksTableOrderingComposer
    extends Composer<_$AppDatabase, $AppStreaksTable> {
  $$AppStreaksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppStreaksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppStreaksTable> {
  $$AppStreaksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => column,
  );
}

class $$AppStreaksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppStreaksTable,
          DbAppStreak,
          $$AppStreaksTableFilterComposer,
          $$AppStreaksTableOrderingComposer,
          $$AppStreaksTableAnnotationComposer,
          $$AppStreaksTableCreateCompanionBuilder,
          $$AppStreaksTableUpdateCompanionBuilder,
          (
            DbAppStreak,
            BaseReferences<_$AppDatabase, $AppStreaksTable, DbAppStreak>,
          ),
          DbAppStreak,
          PrefetchHooks Function()
        > {
  $$AppStreaksTableTableManager(_$AppDatabase db, $AppStreaksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppStreaksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppStreaksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppStreaksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<String?> lastActiveDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppStreaksCompanion(
                id: id,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                lastActiveDate: lastActiveDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> currentStreak = const Value.absent(),
                Value<int> longestStreak = const Value.absent(),
                Value<String?> lastActiveDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppStreaksCompanion.insert(
                id: id,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                lastActiveDate: lastActiveDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppStreaksTable, DbAppStreak>(table),
                  BaseReferences<_$AppDatabase, $AppStreaksTable, DbAppStreak>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppStreaksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppStreaksTable,
      DbAppStreak,
      $$AppStreaksTableFilterComposer,
      $$AppStreaksTableOrderingComposer,
      $$AppStreaksTableAnnotationComposer,
      $$AppStreaksTableCreateCompanionBuilder,
      $$AppStreaksTableUpdateCompanionBuilder,
      (
        DbAppStreak,
        BaseReferences<_$AppDatabase, $AppStreaksTable, DbAppStreak>,
      ),
      DbAppStreak,
      PrefetchHooks Function()
    >;
typedef $$MigrationJournalTableCreateCompanionBuilder =
    MigrationJournalCompanion Function({
      required String dataGroup,
      required int recordsMigrated,
      required DateTime migratedAt,
      required String status,
      Value<String?> errorMessage,
      Value<int> rowid,
    });
typedef $$MigrationJournalTableUpdateCompanionBuilder =
    MigrationJournalCompanion Function({
      Value<String> dataGroup,
      Value<int> recordsMigrated,
      Value<DateTime> migratedAt,
      Value<String> status,
      Value<String?> errorMessage,
      Value<int> rowid,
    });

class $$MigrationJournalTableFilterComposer
    extends Composer<_$AppDatabase, $MigrationJournalTable> {
  $$MigrationJournalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dataGroup => $composableBuilder(
    column: $table.dataGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordsMigrated => $composableBuilder(
    column: $table.recordsMigrated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get migratedAt => $composableBuilder(
    column: $table.migratedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MigrationJournalTableOrderingComposer
    extends Composer<_$AppDatabase, $MigrationJournalTable> {
  $$MigrationJournalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dataGroup => $composableBuilder(
    column: $table.dataGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordsMigrated => $composableBuilder(
    column: $table.recordsMigrated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get migratedAt => $composableBuilder(
    column: $table.migratedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MigrationJournalTableAnnotationComposer
    extends Composer<_$AppDatabase, $MigrationJournalTable> {
  $$MigrationJournalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dataGroup =>
      $composableBuilder(column: $table.dataGroup, builder: (column) => column);

  GeneratedColumn<int> get recordsMigrated => $composableBuilder(
    column: $table.recordsMigrated,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get migratedAt => $composableBuilder(
    column: $table.migratedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );
}

class $$MigrationJournalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MigrationJournalTable,
          DbMigrationJournal,
          $$MigrationJournalTableFilterComposer,
          $$MigrationJournalTableOrderingComposer,
          $$MigrationJournalTableAnnotationComposer,
          $$MigrationJournalTableCreateCompanionBuilder,
          $$MigrationJournalTableUpdateCompanionBuilder,
          (
            DbMigrationJournal,
            BaseReferences<
              _$AppDatabase,
              $MigrationJournalTable,
              DbMigrationJournal
            >,
          ),
          DbMigrationJournal,
          PrefetchHooks Function()
        > {
  $$MigrationJournalTableTableManager(
    _$AppDatabase db,
    $MigrationJournalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MigrationJournalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MigrationJournalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MigrationJournalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dataGroup = const Value.absent(),
                Value<int> recordsMigrated = const Value.absent(),
                Value<DateTime> migratedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MigrationJournalCompanion(
                dataGroup: dataGroup,
                recordsMigrated: recordsMigrated,
                migratedAt: migratedAt,
                status: status,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dataGroup,
                required int recordsMigrated,
                required DateTime migratedAt,
                required String status,
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MigrationJournalCompanion.insert(
                dataGroup: dataGroup,
                recordsMigrated: recordsMigrated,
                migratedAt: migratedAt,
                status: status,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MigrationJournalTable, DbMigrationJournal>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $MigrationJournalTable,
                    DbMigrationJournal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MigrationJournalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MigrationJournalTable,
      DbMigrationJournal,
      $$MigrationJournalTableFilterComposer,
      $$MigrationJournalTableOrderingComposer,
      $$MigrationJournalTableAnnotationComposer,
      $$MigrationJournalTableCreateCompanionBuilder,
      $$MigrationJournalTableUpdateCompanionBuilder,
      (
        DbMigrationJournal,
        BaseReferences<
          _$AppDatabase,
          $MigrationJournalTable,
          DbMigrationJournal
        >,
      ),
      DbMigrationJournal,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$VerseBookmarksTableTableManager get verseBookmarks =>
      $$VerseBookmarksTableTableManager(_db, _db.verseBookmarks);
  $$DeletedNotesTableTableManager get deletedNotes =>
      $$DeletedNotesTableTableManager(_db, _db.deletedNotes);
  $$HighlightsTableTableManager get highlights =>
      $$HighlightsTableTableManager(_db, _db.highlights);
  $$ReadingHistoryTableTableManager get readingHistory =>
      $$ReadingHistoryTableTableManager(_db, _db.readingHistory);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$InstalledDatabasesTableTableManager get installedDatabases =>
      $$InstalledDatabasesTableTableManager(_db, _db.installedDatabases);
  $$ReadingPlansTableTableManager get readingPlans =>
      $$ReadingPlansTableTableManager(_db, _db.readingPlans);
  $$ReadingPlanAssignmentsTableTableManager get readingPlanAssignments =>
      $$ReadingPlanAssignmentsTableTableManager(
        _db,
        _db.readingPlanAssignments,
      );
  $$ReadingPlanRecordsTableTableManager get readingPlanRecords =>
      $$ReadingPlanRecordsTableTableManager(_db, _db.readingPlanRecords);
  $$AppStreaksTableTableManager get appStreaks =>
      $$AppStreaksTableTableManager(_db, _db.appStreaks);
  $$MigrationJournalTableTableManager get migrationJournal =>
      $$MigrationJournalTableTableManager(_db, _db.migrationJournal);
}
