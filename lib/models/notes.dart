class Note {
  int? id; // Supabase ID
  String title;
  String content;
  String? verse;
  String? userId; // UUID from Supabase
  DateTime date;
  DateTime lastModified;
  bool isLocalOnly; // True if note exists only locally (not synced yet)

  Note({
    this.id,
    required this.title,
    required this.content,
    this.verse,
    this.userId,
    required this.date,
    DateTime? lastModified,
    this.isLocalOnly = false,
  }) : lastModified = lastModified ?? date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'verse': verse,
    'user_id': userId,
    'date': date.toIso8601String(),
    'last_modified': lastModified.toIso8601String(),
    'is_local_only': isLocalOnly,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'],
    title: json['title'],
    content: json['content'],
    verse: json['verse'],
    userId: json['user_id'],
    date: DateTime.parse(json['date']),
    lastModified: json['last_modified'] != null 
        ? DateTime.parse(json['last_modified'])
        : DateTime.parse(json['date']),
    isLocalOnly: json['is_local_only'] ?? false,
  );
}
