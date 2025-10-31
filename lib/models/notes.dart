class Note {
  int? id; // Supabase ID
  String title;
  String content;
  String? verse;
  String? verseReference; // Full verse reference like "John 3:16"
  String? book; // Book name
  int? chapter; // Chapter number
  String? verseNumber; // Verse number
  String? userId; // UUID from Supabase
  DateTime date;
  DateTime lastModified;
  bool isLocalOnly; // True if note exists only locally (not synced yet)
  bool isBookmark; // True if this is a bookmarked verse

  Note({
    this.id,
    required this.title,
    required this.content,
    this.verse,
    this.verseReference,
    this.book,
    this.chapter,
    this.verseNumber,
    this.userId,
    required this.date,
    DateTime? lastModified,
    this.isLocalOnly = false,
    this.isBookmark = false,
  }) : lastModified = lastModified ?? date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'verse': verse,
    'verse_reference': verseReference,
    'book': book,
    'chapter': chapter,
    'verse_number': verseNumber,
    'user_id': userId,
    'date': date.toIso8601String(),
    'last_modified': lastModified.toIso8601String(),
    'is_local_only': isLocalOnly,
    'is_bookmark': isBookmark,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'],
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
    date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    lastModified: json['last_modified'] != null
        ? DateTime.tryParse(json['last_modified'].toString()) ?? DateTime.now()
        : DateTime.now(),
    isLocalOnly:
        json['is_local_only'] == true ||
        json['is_local_only']?.toString() == 'true',
    isBookmark:
        json['is_bookmark'] == true ||
        json['is_bookmark']?.toString() == 'true',
  );

  Note copyWith({
    int? id,
    String? title,
    String? content,
    String? verse,
    String? verseReference,
    String? book,
    int? chapter,
    String? verseNumber,
    String? userId,
    DateTime? date,
    DateTime? lastModified,
    bool? isLocalOnly,
    bool? isBookmark,
  }) {
    return Note(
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
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
      isBookmark: isBookmark ?? this.isBookmark,
    );
  }
}
