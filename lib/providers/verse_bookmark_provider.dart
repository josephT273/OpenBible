import 'package:flutter/foundation.dart';
import 'package:openbible/database/bookmark_database.dart';
import 'package:openbible/database/app_database.dart'
    if (dart.library.html) 'package:openbible/database/app_database_web.dart'
    as drift_db;
import 'package:openbible/models/verse_bookmark.dart' as bookmark_model;

class VerseBookmarkProvider extends ChangeNotifier {
  final BookmarkDatabase _db;
  List<bookmark_model.VerseBookmark> _bookmarks = [];
  bool _isInitialized = false;

  VerseBookmarkProvider({BookmarkDatabase? database})
    : _db = database ?? drift_db.AppDatabase.instance;

  List<bookmark_model.VerseBookmark> get bookmarks =>
      List.unmodifiable(_bookmarks);
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;
    await loadBookmarks();
    _isInitialized = true;
  }

  Future<void> reload() async {
    await loadBookmarks();
    _isInitialized = true;
  }

  Future<void> loadBookmarks() async {
    _bookmarks = await _db.getAllBookmarks();
    _bookmarks.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    notifyListeners();
  }

  Future<void> addBookmark(bookmark_model.VerseBookmark bookmark) async {
    if (_bookmarks.any((b) => b.verseReference == bookmark.verseReference)) {
      return; // Already bookmarked
    }
    await _db.addBookmark(bookmark);
    await loadBookmarks();
  }

  Future<void> removeBookmark(bookmark_model.VerseBookmark bookmark) async {
    await _db.deleteBookmark(bookmark);
    await loadBookmarks();
  }

  Future<void> updateBookmark(bookmark_model.VerseBookmark bookmark) async {
    await _db.updateBookmark(bookmark);
    await loadBookmarks();
  }

  Future<void> clearAllBookmarks() async {
    await _db.clearAllBookmarks();
    await loadBookmarks();
  }

  Future<void> toggleFavorite(bookmark_model.VerseBookmark bookmark) async {
    final updatedBookmark = bookmark.copyWith(isFavorite: !bookmark.isFavorite);
    await updateBookmark(updatedBookmark);
  }

  bool isBookmarked(String verseReference) {
    return _bookmarks.any((b) => b.verseReference == verseReference);
  }

  bookmark_model.VerseBookmark? getBookmarkByReference(String verseReference) {
    try {
      return _bookmarks.firstWhere((b) => b.verseReference == verseReference);
    } catch (e) {
      return null;
    }
  }

  List<bookmark_model.VerseBookmark> getFavoriteBookmarks() {
    return _bookmarks.where((b) => b.isFavorite).toList();
  }

  List<bookmark_model.VerseBookmark> searchBookmarks(String query) {
    if (query.isEmpty) return _bookmarks;

    final lowercaseQuery = query.toLowerCase();
    return _bookmarks.where((bookmark) {
      return bookmark.verseText.toLowerCase().contains(lowercaseQuery) ||
          bookmark.verseReference.toLowerCase().contains(lowercaseQuery) ||
          bookmark.book.toLowerCase().contains(lowercaseQuery) ||
          (bookmark.note?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }
}
