class Note {
  String title;
  String content;
  String? verse;
  DateTime date;

  Note({
    required this.title,
    required this.content,
    required this.date,
    this.verse,
  });

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    title: json['title'] ?? '',
    content: json['content'] ?? '',
    verse: json['verse'] ?? '',
    date: DateTime.parse(json['date']),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'content': content,
    'verse': verse,
    'date': date.toIso8601String(),
  };
}

class BookNotes {
  String bookName;
  List<Note> notes;

  BookNotes({required this.bookName, required this.notes});

  factory BookNotes.fromJson(String bookName, List<dynamic> jsonList) =>
      BookNotes(
        bookName: bookName,
        notes: jsonList.map((e) => Note.fromJson(e)).toList(),
      );

  Map<String, dynamic> toJson() => {
    bookName: notes.map((e) => e.toJson()).toList(),
  };
}
