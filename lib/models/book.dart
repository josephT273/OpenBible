import 'package:openbible/models/chapter.dart';

class Book {
  final String title;
  final List<Chapter> chapters;

  Book({required this.title, required this.chapters});

  factory Book.fromJson(String title, Map<String, dynamic> json) {
    return Book(
      title: title,
      chapters: json.entries
          .map((e) => Chapter.fromJson(e.key, e.value))
          .toList(),
    );
  }
}
