import 'package:openbible/models/book.dart';

class Bible {
  final List<Book> books;

  Bible({required this.books});

  factory Bible.fromJson(Map<String, dynamic> json) {
    return Bible(
      books: json.entries.map((e) => Book.fromJson(e.key, e.value)).toList(),
    );
  }
}
