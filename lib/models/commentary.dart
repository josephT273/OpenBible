class Father {
  final int id;
  final String code;
  final String name;
  final int? deathDate;

  Father({
    required this.id,
    required this.code,
    required this.name,
    this.deathDate,
  });

  factory Father.fromMap(Map<String, dynamic> map) {
    return Father(
      id: (map['id'] as num).toInt(),
      code: map['code'] as String,
      name: map['name'] as String,
      deathDate: map['date'] as int?,
    );
  }
}

class CommentaryEntry {
  final int verseId;
  final int fatherId;
  final String? source;
  final String commentaryText;
  final String fatherName;
  final String fatherCode;
  final String? fatherDate;

  CommentaryEntry({
    required this.verseId,
    required this.fatherId,
    required this.source,
    required this.commentaryText,
    required this.fatherName,
    required this.fatherCode,
    this.fatherDate,
  });

  factory CommentaryEntry.fromMap(Map<String, dynamic> map) {
    return CommentaryEntry(
      verseId: (map['verse_id'] as num).toInt(),
      fatherId: (map['father_id'] as num).toInt(),
      source: map['source'] as String?,
      commentaryText: map['commentary_text'] as String,
      fatherName: map['father_name'] as String? ?? 'Unknown',
      fatherCode: map['father_code'] as String? ?? '',
      fatherDate: map['father_date']?.toString(),
    );
  }
}

class CommentaryVerseRef {
  final int id;
  final String scripture;
  final int? bookId;
  final int? chapter;
  final int? verse;

  CommentaryVerseRef({
    required this.id,
    required this.scripture,
    this.bookId,
    this.chapter,
    this.verse,
  });

  factory CommentaryVerseRef.fromMap(Map<String, dynamic> map) {
    return CommentaryVerseRef(
      id: (map['id'] as num).toInt(),
      scripture: map['scripture'] as String,
      bookId: map['book_id'] as int?,
      chapter: map['chapter'] as int?,
      verse: map['verse'] as int?,
    );
  }
}
