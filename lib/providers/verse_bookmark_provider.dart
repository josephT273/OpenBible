import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/models/verse_bookmark.dart';

class VerseBookmarkProvider extends ChangeNotifier {
  late Box<VerseBookmark> _bookmarksBox;
  List<VerseBookmark> _bookmarks = [];
  bool _isInitialized = false;

  List<VerseBookmark> get bookmarks => List.unmodifiable(_bookmarks);
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    _bookmarksBox = await Hive.openBox<VerseBookmark>('verseBookmarks');
    _loadBookmarks();
    _isInitialized = true;
    notifyListeners();
  }

  void _loadBookmarks() {
    _bookmarks = _bookmarksBox.values.toList();
    _bookmarks.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  Future<void> addBookmark(VerseBookmark bookmark) async {
    if (_bookmarks.any((b) => b.verseReference == bookmark.verseReference)) {
      return; // Already bookmarked
    }

    final id = await _bookmarksBox.add(bookmark);
    final newBookmark = bookmark.copyWith(id: id);
    _bookmarks.insert(0, newBookmark);
    notifyListeners();
  }

  Future<void> removeBookmark(VerseBookmark bookmark) async {
    if (bookmark.id != null) {
      await _bookmarksBox.delete(bookmark.id);
    }
    _bookmarks.removeWhere((b) => b.verseReference == bookmark.verseReference);
    notifyListeners();
  }

  Future<void> updateBookmark(VerseBookmark bookmark) async {
    if (bookmark.id != null) {
      await _bookmarksBox.put(bookmark.id, bookmark);
      final index = _bookmarks.indexWhere((b) => b.id == bookmark.id);
      if (index != -1) {
        _bookmarks[index] = bookmark;
        notifyListeners();
      }
    }
  }

  Future<void> toggleFavorite(VerseBookmark bookmark) async {
    final updatedBookmark = bookmark.copyWith(isFavorite: !bookmark.isFavorite);
    await updateBookmark(updatedBookmark);
  }

  bool isBookmarked(String verseReference) {
    return _bookmarks.any((b) => b.verseReference == verseReference);
  }

  VerseBookmark? getBookmarkByReference(String verseReference) {
    try {
      return _bookmarks.firstWhere((b) => b.verseReference == verseReference);
    } catch (e) {
      return null;
    }
  }

  List<VerseBookmark> getFavoriteBookmarks() {
    return _bookmarks.where((b) => b.isFavorite).toList();
  }

  List<VerseBookmark> searchBookmarks(String query) {
    if (query.isEmpty) return _bookmarks;
    
    final lowercaseQuery = query.toLowerCase();
    return _bookmarks.where((bookmark) {
      return bookmark.verseText.toLowerCase().contains(lowercaseQuery) ||
             bookmark.verseReference.toLowerCase().contains(lowercaseQuery) ||
             bookmark.book.toLowerCase().contains(lowercaseQuery) ||
             (bookmark.note?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }

  Future<void> clearAllBookmarks() async {
    await _bookmarksBox.clear();
    _bookmarks.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _bookmarksBox.close();
    super.dispose();
  }
}
