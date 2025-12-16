// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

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
          ..write('isFavorite: $isFavorite')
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
  List<GeneratedColumn> get $columns => [noteId];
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
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  DeletedNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeletedNote(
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
  final int noteId;
  const DeletedNote({required this.noteId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    return map;
  }

  DeletedNotesCompanion toCompanion(bool nullToAbsent) {
    return DeletedNotesCompanion(noteId: Value(noteId));
  }

  factory DeletedNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeletedNote(noteId: serializer.fromJson<int>(json['noteId']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'noteId': serializer.toJson<int>(noteId)};
  }

  DeletedNote copyWith({int? noteId}) =>
      DeletedNote(noteId: noteId ?? this.noteId);
  DeletedNote copyWithCompanion(DeletedNotesCompanion data) {
    return DeletedNote(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeletedNote(')
          ..write('noteId: $noteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => noteId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeletedNote && other.noteId == this.noteId);
}

class DeletedNotesCompanion extends UpdateCompanion<DeletedNote> {
  final Value<int> noteId;
  final Value<int> rowid;
  const DeletedNotesCompanion({
    this.noteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeletedNotesCompanion.insert({
    required int noteId,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId);
  static Insertable<DeletedNote> custom({
    Expression<int>? noteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeletedNotesCompanion copyWith({Value<int>? noteId, Value<int>? rowid}) {
    return DeletedNotesCompanion(
      noteId: noteId ?? this.noteId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedNotesCompanion(')
          ..write('noteId: $noteId, ')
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notes,
    verseBookmarks,
    deletedNotes,
  ];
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
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
    DeletedNotesCompanion Function({required int noteId, Value<int> rowid});
typedef $$DeletedNotesTableUpdateCompanionBuilder =
    DeletedNotesCompanion Function({Value<int> noteId, Value<int> rowid});

class $$DeletedNotesTableFilterComposer
    extends Composer<_$AppDatabase, $DeletedNotesTable> {
  $$DeletedNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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
                Value<int> noteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeletedNotesCompanion(noteId: noteId, rowid: rowid),
          createCompanionCallback:
              ({
                required int noteId,
                Value<int> rowid = const Value.absent(),
              }) => DeletedNotesCompanion.insert(noteId: noteId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$VerseBookmarksTableTableManager get verseBookmarks =>
      $$VerseBookmarksTableTableManager(_db, _db.verseBookmarks);
  $$DeletedNotesTableTableManager get deletedNotes =>
      $$DeletedNotesTableTableManager(_db, _db.deletedNotes);
}
