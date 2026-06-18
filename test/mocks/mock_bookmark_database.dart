import 'package:mocktail/mocktail.dart';
import 'package:openbible/database/bookmark_database.dart';
import 'package:openbible/models/verse_bookmark.dart';

class MockBookmarkDatabase extends Mock implements BookmarkDatabase {}

VerseBookmark createTestBookmark({
  String verseText = 'Test verse',
  String verseReference = 'Gen 1:1',
  String book = 'Genesis',
  int chapter = 1,
  int verse = 1,
  DateTime? dateAdded,
  String? note,
  bool isFavorite = false,
  int? color,
}) {
  return VerseBookmark(
    verseText: verseText,
    verseReference: verseReference,
    book: book,
    chapter: chapter,
    verse: verse,
    dateAdded: dateAdded ?? DateTime(2024, 1, 1),
    note: note,
    isFavorite: isFavorite,
    color: color,
  );
}

class VerseBookmarkFake extends Fake implements VerseBookmark {}
