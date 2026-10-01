import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';

class DeletedNote {
  final int? id;
  final int noteId;
  DeletedNote({this.id, required this.noteId});
}

class Highlight {
  final int id;
  final String verseReference;
  final String book;
  final int chapter;
  final int verseNumber;
  final String verseText;
  final String color;
  final String versionId;
  final DateTime dateCreated;
  Highlight({
    required this.id,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verseNumber,
    required this.verseText,
    required this.color,
    required this.versionId,
    required this.dateCreated,
  });
}

class ReadingHistoryData {
  final int id;
  final String book;
  final int chapter;
  final String versionId;
  final DateTime lastRead;
  final int versesRead;
  ReadingHistoryData({
    required this.id,
    required this.book,
    required this.chapter,
    required this.versionId,
    required this.lastRead,
    required this.versesRead,
  });
}

class AppDatabase {
  static AppDatabase? _instance;
  static bool _isInitializing = false;

  static AppDatabase get instance {
    _instance ??= AppDatabase._();
    return _instance!;
  }

  static Future<void> resetInstance() async {
    _instance = null;
  }

  AppDatabase._();

  Box<Map>? _notesBox;
  Box<Map>? _bookmarksBox;
  Box<Map>? _deletedNotesBox;
  Box<Map>? _highlightsBox;
  Box<Map>? _readingHistoryBox;
  Box<Map>? _userSettingsBox;
  Box<int>? _countersBox;

  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    if (_isInitializing) {
      while (!_isInitialized) {
        await Future.delayed(const Duration(milliseconds: 10));
      }
      return;
    }
    _isInitializing = true;
    await Hive.initFlutter();
    _notesBox = await Hive.openBox<Map>('notes');
    _bookmarksBox = await Hive.openBox<Map>('bookmarks');
    _deletedNotesBox = await Hive.openBox<Map>('deleted_notes');
    _highlightsBox = await Hive.openBox<Map>('highlights');
    _readingHistoryBox = await Hive.openBox<Map>('reading_history');
    _userSettingsBox = await Hive.openBox<Map>('user_settings');
    _countersBox = await Hive.openBox<int>('counters');
    _isInitialized = true;
    _isInitializing = false;
  }

  Future<void> init() async {
    await _ensureInitialized();
  }

  int _nextId(String boxName) {
    final counter = _countersBox!.get(boxName, defaultValue: 1) ?? 1;
    _countersBox!.put(boxName, counter + 1);
    return counter;
  }

  Future<List<Note>> getAllNotes() async {
    await _ensureInitialized();
    final notes = _notesBox!.values.map((map) {
      final data = Map<String, dynamic>.from(map);
      return Note.fromJson(data);
    }).toList();
    return notes;
  }

  Future<int> addNote(Note note) async {
    await _ensureInitialized();
    final localId = _nextId('notes');
    final noteWithLocalId = note.copyWith(localId: localId);
    await _notesBox!.put(localId, noteWithLocalId.toJson());
    return localId;
  }

  Future<bool> updateNote(Note note) async {
    await _ensureInitialized();
    if (note.localId != null) {
      await _notesBox!.put(note.localId, note.toJson());
      return true;
    }
    return false;
  }

  Future<int> deleteNote(Note note) async {
    await _ensureInitialized();
    if (note.localId != null) {
      await _notesBox!.delete(note.localId);
      return 1;
    }
    return 0;
  }

  Future<List<VerseBookmark>> getAllBookmarks() async {
    await _ensureInitialized();
    final bookmarks = _bookmarksBox!.values.map((map) {
      final data = Map<String, dynamic>.from(map);
      return VerseBookmark.fromJson(data);
    }).toList();
    return bookmarks;
  }

  Future<int> addBookmark(VerseBookmark bookmark) async {
    await _ensureInitialized();
    final localId = _nextId('bookmarks');
    final bookmarkWithLocalId = bookmark.copyWith(id: localId);
    await _bookmarksBox!.put(localId, bookmarkWithLocalId.toJson());
    return localId;
  }

  Future<bool> updateBookmark(VerseBookmark bookmark) async {
    await _ensureInitialized();
    if (bookmark.id != null) {
      await _bookmarksBox!.put(bookmark.id, bookmark.toJson());
      return true;
    }
    return false;
  }

  Future<int> deleteBookmark(VerseBookmark bookmark) async {
    await _ensureInitialized();
    if (bookmark.id != null) {
      await _bookmarksBox!.delete(bookmark.id);
      return 1;
    }
    return 0;
  }

  Future<void> clearAllBookmarks() async {
    await _ensureInitialized();
    await _bookmarksBox!.clear();
  }

  Future<List<DeletedNote>> getDeletedNotes() async {
    await _ensureInitialized();
    return _deletedNotesBox!.values.map((map) {
      return DeletedNote(noteId: map['noteId'] as int);
    }).toList();
  }

  Future<int> addDeletedNote(DeletedNote deleted) async {
    await _ensureInitialized();
    await _deletedNotesBox!.put(deleted.noteId, {'noteId': deleted.noteId});
    return 1;
  }

  Future<void> clearDeletedNotes() async {
    await _ensureInitialized();
    await _deletedNotesBox!.clear();
  }

  Future<List<Highlight>> getAllHighlights() async {
    await _ensureInitialized();
    return _highlightsBox!.values.map((map) {
      final data = Map<String, dynamic>.from(map);
      return Highlight(
        id: data['id'] as int,
        verseReference: data['verseReference'] as String,
        book: data['book'] as String,
        chapter: data['chapter'] as int,
        verseNumber: data['verseNumber'] as int,
        verseText: data['verseText'] as String,
        color: data['color'] as String,
        versionId: data['versionId'] as String,
        dateCreated: DateTime.parse(data['dateCreated'] as String),
      );
    }).toList();
  }

  Future<List<Highlight>> getHighlightsByVersion(String versionId) async {
    final all = await getAllHighlights();
    return all.where((h) => h.versionId == versionId).toList();
  }

  Future<int> addHighlight({
    required String verseReference,
    required String book,
    required int chapter,
    required int verseNumber,
    required String verseText,
    required String color,
    required String versionId,
    required DateTime dateCreated,
  }) async {
    await _ensureInitialized();
    final id = _nextId('highlights');
    await _highlightsBox!.put(id, {
      'id': id,
      'verseReference': verseReference,
      'book': book,
      'chapter': chapter,
      'verseNumber': verseNumber,
      'verseText': verseText,
      'color': color,
      'versionId': versionId,
      'dateCreated': dateCreated.toIso8601String(),
    });
    return id;
  }

  Future<int> deleteHighlight(int id) async {
    await _ensureInitialized();
    await _highlightsBox!.delete(id);
    return 1;
  }

  Future<List<ReadingHistoryData>> getReadingHistory() async {
    await _ensureInitialized();
    final history = _readingHistoryBox!.values.map((map) {
      final data = Map<String, dynamic>.from(map);
      return ReadingHistoryData(
        id: data['id'] as int,
        book: data['book'] as String,
        chapter: data['chapter'] as int,
        versionId: data['versionId'] as String,
        lastRead: DateTime.parse(data['lastRead'] as String),
        versesRead: data['versesRead'] as int,
      );
    }).toList();
    history.sort((a, b) => b.lastRead.compareTo(a.lastRead));
    return history;
  }

  Future<ReadingHistoryData?> getLastRead(
    String book,
    int chapter,
    String versionId,
  ) async {
    final all = await getReadingHistory();
    try {
      return all.firstWhere(
        (r) =>
            r.book == book && r.chapter == chapter && r.versionId == versionId,
      );
    } catch (e) {
      return null;
    }
  }

  Future<int> addOrUpdateReadingHistory({
    required String book,
    required int chapter,
    required String versionId,
    required DateTime lastRead,
    required int versesRead,
  }) async {
    await _ensureInitialized();
    final existing = await getLastRead(book, chapter, versionId);
    if (existing != null) {
      await _readingHistoryBox!.put(existing.id, {
        'id': existing.id,
        'book': book,
        'chapter': chapter,
        'versionId': versionId,
        'lastRead': lastRead.toIso8601String(),
        'versesRead': versesRead,
      });
      return existing.id;
    }
    final id = _nextId('reading_history');
    await _readingHistoryBox!.put(id, {
      'id': id,
      'book': book,
      'chapter': chapter,
      'versionId': versionId,
      'lastRead': lastRead.toIso8601String(),
      'versesRead': versesRead,
    });
    return id;
  }

  Future<String?> getSetting(String key) async {
    await _ensureInitialized();
    final data = _userSettingsBox!.get(key);
    if (data != null) {
      return data['value'] as String?;
    }
    return null;
  }

  Future<int> setSetting(String key, String value) async {
    await _ensureInitialized();
    await _userSettingsBox!.put(key, {
      'key': key,
      'value': value,
      'lastModified': DateTime.now().toIso8601String(),
    });
    return 1;
  }
}
