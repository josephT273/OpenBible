class VerseBookmark {
  int? id; // Local ID for Hive storage
  String verseText;
  String verseReference;
  String book;
  int chapter;
  int verse;
  DateTime dateAdded;
  String? note; // Optional personal note
  bool isFavorite;

  VerseBookmark({
    this.id,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verse,
    required this.dateAdded,
    this.note,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'verseText': verseText,
    'verseReference': verseReference,
    'book': book,
    'chapter': chapter,
    'verse': verse,
    'dateAdded': dateAdded.toIso8601String(),
    'note': note,
    'isFavorite': isFavorite,
  };

  factory VerseBookmark.fromJson(Map<String, dynamic> json) => VerseBookmark(
    id: json['id'],
    verseText: json['verseText'],
    verseReference: json['verseReference'],
    book: json['book'],
    chapter: json['chapter'],
    verse: json['verse'],
    dateAdded: DateTime.parse(json['dateAdded']),
    note: json['note'],
    isFavorite: json['isFavorite'] ?? false,
  );

  VerseBookmark copyWith({
    int? id,
    String? verseText,
    String? verseReference,
    String? book,
    int? chapter,
    int? verse,
    DateTime? dateAdded,
    String? note,
    bool? isFavorite,
  }) {
    return VerseBookmark(
      id: id ?? this.id,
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
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerseBookmark &&
        other.verseReference == verseReference &&
        other.verseText == verseText;
  }

  @override
  int get hashCode => verseReference.hashCode ^ verseText.hashCode;
}
