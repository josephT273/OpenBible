class Note {
  int? id; // Supabase ID
  String title;
  String content;
  String? verse;
  String? userId; // UUID from Supabase
  DateTime date;

  Note({
    this.id,
    required this.title,
    required this.content,
    this.verse,
    this.userId,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'verse': verse,
    'user_id': userId,
    'date': date.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'],
    title: json['title'],
    content: json['content'],
    verse: json['verse'],
    userId: json['user_id'],
    date: DateTime.parse(json['date']),
  );
}
