import 'package:openbible/utils/book_names.dart';

class CrossReference {
  final int sourceBookId;
  final int sourceChapter;
  final int sourceVerse;
  final List<ParsedReference> targets;

  CrossReference({
    required this.sourceBookId,
    required this.sourceChapter,
    required this.sourceVerse,
    required this.targets,
  });
}

class ParsedReference {
  final int bookId;
  final int chapter;
  final int verse;
  final int? verseEnd;

  ParsedReference({
    required this.bookId,
    required this.chapter,
    required this.verse,
    this.verseEnd,
  });

  String get bookName => getBookName(bookId);

  String get display {
    final name = getBookName(bookId);
    return verseEnd != null
        ? '$name $chapter:$verse-$verseEnd'
        : '$name $chapter:$verse';
  }
}
