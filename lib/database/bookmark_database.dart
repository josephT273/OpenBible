import 'package:openbible/models/verse_bookmark.dart';

abstract class BookmarkDatabase {
  Future<List<VerseBookmark>> getAllBookmarks();
  Future<int> addBookmark(VerseBookmark bookmark);
  Future<bool> updateBookmark(VerseBookmark bookmark);
  Future<int> deleteBookmark(VerseBookmark bookmark);
  Future<void> clearAllBookmarks();
}
