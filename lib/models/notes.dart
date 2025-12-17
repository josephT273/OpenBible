import 'package:drift/drift.dart';

class Note implements Insertable<Note> {
  int? id; // Supabase ID
  int? localId; // Drift local DB ID
  String title;
  String content;
  String? verse;
  String? verseReference; // Full verse reference like "John 3:16"
  String? book; // Book name
  int? chapter; // Chapter number
  String? verseNumber; // Verse number
  String? userId; // UUID from Supabase
  DateTime date;
  DateTime? createdAt;
  DateTime lastModified;
  bool isLocalOnly; // True if note exists only locally (not synced yet)
  bool isBookmark; // True if this is a bookmarked verse

  Note({
    this.id,
    this.localId,
    required this.title,
    required this.content,
    this.verse,
    this.verseReference,
    this.book,
    this.chapter,
    this.verseNumber,
    this.userId,
    this.createdAt,
    required this.date,
    DateTime? lastModified,
    this.isLocalOnly = false,
    this.isBookmark = false,
  }) : lastModified = lastModified ?? date;

  Map<String, dynamic> toJson() {
    final json = {
      'title': title,
      'content': content,
      'verse': verse,
      'verse_reference': verseReference,
      'book': book,
      'chapter': chapter,
      'verse_number': verseNumber,
      'user_id': userId,
      'created_at': (createdAt ?? date).toIso8601String(),
      'last_modified': lastModified.toIso8601String(),
      'is_bookmark': isBookmark,
    };
    if (id != null) {
      json['id'] = id;
    }
    return json;
  }

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'],
        localId: json['localId'],
        title: json['title']?.toString() ?? '',
        content: json['content']?.toString() ?? '',
        verse: json['verse']?.toString(),
        verseReference: json['verse_reference']?.toString(),
        book: json['book']?.toString(),
        chapter: json['chapter'] != null
            ? int.tryParse(json['chapter'].toString())
            : null,
        verseNumber: json['verse_number']?.toString(),
        userId: json['user_id']?.toString(),
        date: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
        lastModified: json['last_modified'] != null
            ? DateTime.tryParse(json['last_modified'].toString()) ??
                DateTime.now()
            : DateTime.now(),
        isBookmark: json['is_bookmark'] == true ||
            json['is_bookmark']?.toString() == 'true',
      );

  Note copyWith({
    int? id,
    int? localId,
    String? title,
    String? content,
    String? verse,
    String? verseReference,
    String? book,
    int? chapter,
    String? verseNumber,
    String? userId,
    DateTime? date,
    DateTime? createdAt,
    DateTime? lastModified,
    bool? isLocalOnly,
    bool? isBookmark,
  }) {
    return Note(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      title: title ?? this.title,
      content: content ?? this.content,
      verse: verse ?? this.verse,
      verseReference: verseReference ?? this.verseReference,
      book: book ?? this.book,
      chapter: chapter ?? this.chapter,
      verseNumber: verseNumber ?? this.verseNumber,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      lastModified: lastModified ?? this.lastModified,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
      isBookmark: isBookmark ?? this.isBookmark,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable(id);
    }
    if (!nullToAbsent || localId != null) {
      map['local_id'] = Variable(localId);
    }
    map['title'] = Variable(title);
    map['content'] = Variable(content);
    if (!nullToAbsent || verse != null) {
      map['verse'] = Variable(verse);
    }
    if (!nullToAbsent || verseReference != null) {
      map['verse_reference'] = Variable(verseReference);
    }
    if (!nullToAbsent || book != null) {
      map['book'] = Variable(book);
    }
    if (!nullToAbsent || chapter != null) {
      map['chapter'] = Variable(chapter);
    }
    if (!nullToAbsent || verseNumber != null) {
      map['verse_number'] = Variable(verseNumber);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable(userId);
    }
    map['date'] = Variable(date);
    map['last_modified'] = Variable(lastModified);
    map['is_bookmark'] = Variable(isBookmark);
    map['is_local_only'] = Variable(isLocalOnly);
    return map;
  }
}
