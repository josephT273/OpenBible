class Book {
  final int id;
  final String name;
  final int totalChapter;

  Book({required this.id, required this.name, required this.totalChapter});

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      name: map['name'],
      totalChapter: map['total_chapter'],
    );
  }
}

class Verse {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String text;
  final String? title;

  Verse({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.text,
    this.title,
  });

  factory Verse.fromMap(Map<String, dynamic> map) {
    return Verse(
      id: map['id'],
      bookId: map['book_id'],
      chapter: map['chapter'],
      verse: map['verse'],
      text: map['text'],
      title: map['title'],
    );
  }
}
