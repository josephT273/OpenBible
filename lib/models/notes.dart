class Note {
  int? id; // Supabase ID
  String title;
  String content;
  String? verse;
  String? verseReference; // Full verse reference like "John 3:16"
  String? book; // Book name
  int? chapter; // Chapter number
  int? verseNumber; // Verse number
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
    title: json['title'],
    content: json['content'],
    verse: json['verse'],
    verseReference: json['verse_reference'],
    book: json['book'],
    chapter: json['chapter'],
    verseNumber: json['verse_number'],
    userId: json['user_id'],
    date: DateTime.parse(json['date']),
    lastModified: json['last_modified'] != null 
        ? DateTime.parse(json['last_modified'])
        : DateTime.parse(json['date']),
    isLocalOnly: json['is_local_only'] ?? false,
    isBookmark: json['is_bookmark'] ?? false,
  );
}
