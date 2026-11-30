import 'package:openbible/database/bookmark_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/repositories/persistence_contracts.dart';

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

class DbInstalledDatabase {
  final String name;
  final DateTime installedAt;
  DbInstalledDatabase({required this.name, required this.installedAt});
}

class DbReadingPlan {
  final String id;
  final String name;
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final String books;
  final DateTime createdAt;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  DbReadingPlan({
    required this.id,
    required this.name,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.books,
    required this.createdAt,
    this.reminderEnabled = false,
    this.reminderHour = 6,
    this.reminderMinute = 0,
  });
}

class DbReadingPlanAssignment {
  final int id;
  final String planId;
  final DateTime date;
  final String book;
  final int chapter;
  final String status;

  DbReadingPlanAssignment({
    required this.id,
    required this.planId,
    required this.date,
    required this.book,
    required this.chapter,
    required this.status,
  });
}

class DbReadingPlanRecord {
  final DateTime date;
  final int chaptersRead;
  final int planChaptersCompleted;

  DbReadingPlanRecord({
    required this.date,
    required this.chaptersRead,
    required this.planChaptersCompleted,
  });
}

class DbAppStreak {
  final String id;
  final int currentStreak;
  final int longestStreak;
  final String? lastActiveDate;

  DbAppStreak({
    required this.id,
    required this.currentStreak,
    required this.longestStreak,
    this.lastActiveDate,
  });
}

class DbMigrationJournal {
  final String dataGroup;
  final int recordsMigrated;
  final DateTime migratedAt;
  final String status;
  final String? errorMessage;

  DbMigrationJournal({
    required this.dataGroup,
    required this.recordsMigrated,
    required this.migratedAt,
    required this.status,
    this.errorMessage,
  });
}

class AppDatabase
    implements
        BookmarkDatabase,
        NoteStore,
        SettingsStore,
        InstalledDatabaseStore {
  static AppDatabase? _instance;

  static AppDatabase get instance {
    _instance ??= AppDatabase._();
    return _instance!;
  }

  static Future<void> resetInstance() async {
    _instance?._initFuture = null;
    _instance?._initialized = false;
    _instance = null;
  }

  AppDatabase._();

  Future<void>? _initFuture;
  bool _initialized = false;
  bool get isInitialized => _initialized;

  static const Duration _initTimeout = Duration(seconds: 15);

  final Map<int, Map<String, dynamic>> _notes = {};
  final Map<int, Map<String, dynamic>> _bookmarks = {};
  final Map<int, Map<String, dynamic>> _deletedNotes = {};
  final Map<int, Map<String, dynamic>> _highlights = {};
  final Map<int, Map<String, dynamic>> _readingHistory = {};
  final Map<String, String> _userSettings = {};
  final Map<String, DateTime> _installedDatabases = {};
  final Map<String, DbReadingPlan> _readingPlans = {};
  final List<DbReadingPlanAssignment> _readingPlanAssignments = [];
  final Map<DateTime, DbReadingPlanRecord> _readingPlanRecords = {};
  final Map<String, DbAppStreak> _appStreaks = {};
  final Map<String, DbMigrationJournal> _migrationJournal = {};
  final Map<String, int> _counters = {};

  int _nextId(String key) {
    final next = (_counters[key] ?? 1);
    _counters[key] = next + 1;
    return next;
  }

  Future<void> init() {
    if (_initialized) return Future.value();
    return _initFuture ??= _performInit().timeout(_initTimeout).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _initFuture = null;
      _initialized = false;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<void> _performInit() async {
    _initialized = true;
  }

  @override
  Future<List<Note>> getAllNotes() async {
    return _notes.values.map((map) => Note.fromJson(map)).toList();
  }

  @override
  Future<int> addNote(Note note) async {
    final localId = _nextId('notes');
    final noteWithId = note.copyWith(localId: localId);
    _notes[localId] = noteWithId.toJson();
    return localId;
  }

  @override
  Future<bool> updateNote(Note note) async {
    if (note.localId != null) {
      _notes[note.localId!] = note.toJson();
      return true;
    }
    return false;
  }

  @override
  Future<int> deleteNote(Note note) async {
    if (note.localId != null) {
      _notes.remove(note.localId);
      return 1;
    }
    return 0;
  }

  @override
  Future<List<VerseBookmark>> getAllBookmarks() async {
    return _bookmarks.values.map((map) => VerseBookmark.fromJson(map)).toList();
  }

  @override
  Future<int> addBookmark(VerseBookmark bookmark) async {
    final localId = _nextId('bookmarks');
    final bmWithId = bookmark.copyWith(id: localId);
    _bookmarks[localId] = bmWithId.toJson();
    return localId;
  }

  @override
  Future<bool> updateBookmark(VerseBookmark bookmark) async {
    if (bookmark.id != null) {
      _bookmarks[bookmark.id!] = bookmark.toJson();
      return true;
    }
    return false;
  }

  @override
  Future<int> deleteBookmark(VerseBookmark bookmark) async {
    if (bookmark.id != null) {
      _bookmarks.remove(bookmark.id);
      return 1;
    }
    return 0;
  }

  @override
  Future<void> clearAllBookmarks() async {
    _bookmarks.clear();
  }

  Future<List<DeletedNote>> getDeletedNotes() async {
    return _deletedNotes.values
        .map(
          (map) => DeletedNote(
            id: map['id'] as int?,
            noteId: map['noteId'] as int,
          ),
        )
        .toList();
  }

  @override
  Future<List<DeletedNoteRecord>> getDeletedNoteRecords() async {
    final rows = await getDeletedNotes();
    return rows
        .map((r) => DeletedNoteRecord(id: r.id, noteId: r.noteId))
        .toList();
  }

  Future<int> addDeletedNote(DeletedNote deleted) =>
      addDeletedNoteById(deleted.noteId);

  @override
  Future<int> addDeletedNoteById(int noteId) async {
    final existing = _deletedNotes[noteId];
    if (existing != null) {
      return existing['id'] as int;
    }
    final id = _nextId('deleted_notes');
    _deletedNotes[noteId] = {'id': id, 'noteId': noteId};
    return id;
  }

  @override
  Future<void> clearDeletedNotes() async {
    _deletedNotes.clear();
  }

  Future<List<Highlight>> getAllHighlights() async {
    return _highlights.values.map((data) {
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

  Future<int> addHighlightEntry({
    required String verseReference,
    required String book,
    required int chapter,
    required int verseNumber,
    required String verseText,
    required String color,
    required String versionId,
    required DateTime dateCreated,
  }) =>
      addHighlight(
        verseReference: verseReference,
        book: book,
        chapter: chapter,
        verseNumber: verseNumber,
        verseText: verseText,
        color: color,
        versionId: versionId,
        dateCreated: dateCreated,
      );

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
    final id = _nextId('highlights');
    _highlights[id] = {
      'id': id,
      'verseReference': verseReference,
      'book': book,
      'chapter': chapter,
      'verseNumber': verseNumber,
      'verseText': verseText,
      'color': color,
      'versionId': versionId,
      'dateCreated': dateCreated.toIso8601String(),
    };
    return id;
  }

  Future<int> deleteHighlight(int id) async {
    _highlights.remove(id);
    return 1;
  }

  Future<List<ReadingHistoryData>> getReadingHistory() async {
    final history = _readingHistory.values.map((data) {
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
    } catch (_) {
      return null;
    }
  }

  Future<int> addReadingHistoryEntry({
    required String book,
    required int chapter,
    required String versionId,
    required DateTime lastRead,
    required int versesRead,
  }) =>
      addOrUpdateReadingHistory(
        book: book,
        chapter: chapter,
        versionId: versionId,
        lastRead: lastRead,
        versesRead: versesRead,
      );

  Future<int> addOrUpdateReadingHistory({
    required String book,
    required int chapter,
    required String versionId,
    required DateTime lastRead,
    required int versesRead,
  }) async {
    final existing = await getLastRead(book, chapter, versionId);
    if (existing != null) {
      _readingHistory[existing.id] = {
        'id': existing.id,
        'book': book,
        'chapter': chapter,
        'versionId': versionId,
        'lastRead': lastRead.toIso8601String(),
        'versesRead': versesRead,
      };
      return existing.id;
    }
    final id = _nextId('reading_history');
    _readingHistory[id] = {
      'id': id,
      'book': book,
      'chapter': chapter,
      'versionId': versionId,
      'lastRead': lastRead.toIso8601String(),
      'versesRead': versesRead,
    };
    return id;
  }

  @override
  Future<String?> getSetting(String key) async {
    return _userSettings[key];
  }

  @override
  Future<Map<String, String>> getAllSettings() async {
    return Map<String, String>.from(_userSettings);
  }

  @override
  Future<int> setSetting(String key, String value) async {
    _userSettings[key] = value;
    return 1;
  }

  @override
  Future<int> deleteSetting(String key) async {
    _userSettings.remove(key);
    return 1;
  }

  @override
  Future<List<String>> getInstalledDatabases() async {
    return _installedDatabases.keys.toList();
  }

  @override
  Future<bool> isDatabaseInstalled(String name) async {
    return _installedDatabases.containsKey(name);
  }

  @override
  Future<int> addInstalledDatabase(String name, [DateTime? installedAt]) async {
    _installedDatabases[name] = installedAt ?? DateTime.now();
    return 1;
  }

  @override
  Future<int> removeInstalledDatabase(String name) async {
    _installedDatabases.remove(name);
    return 1;
  }

  Future<DbAppStreak?> getStreak(String id) async {
    return _appStreaks[id];
  }

  Future<int> saveStreak(
    String id,
    int current,
    int longest,
    String? lastActiveDate,
  ) async {
    _appStreaks[id] = DbAppStreak(
      id: id,
      currentStreak: current,
      longestStreak: longest,
      lastActiveDate: lastActiveDate,
    );
    return 1;
  }

  Future<List<DbReadingPlan>> getAllReadingPlans() async {
    return _readingPlans.values.toList();
  }

  Future<DbReadingPlan?> getReadingPlan(String id) async {
    return _readingPlans[id];
  }

  Future<int> insertOrUpdateReadingPlan(dynamic plan) async {
    final p = plan is DbReadingPlan
        ? plan
        : DbReadingPlan(
            id: plan.id.value,
            name: plan.name.value,
            type: plan.type.value,
            startDate: plan.startDate.value,
            endDate: plan.endDate.value,
            books: plan.books.value,
            createdAt: plan.createdAt.value,
            reminderEnabled: plan.reminderEnabled.value,
            reminderHour: plan.reminderHour.value,
            reminderMinute: plan.reminderMinute.value,
          );
    _readingPlans[p.id] = p;
    return 1;
  }

  Future<int> deleteReadingPlan(String id) async {
    _readingPlans.remove(id);
    _readingPlanAssignments.removeWhere((a) => a.planId == id);
    return 1;
  }

  Future<List<DbReadingPlanAssignment>> getAssignmentsForPlan(
    String planId,
  ) async {
    return _readingPlanAssignments.where((a) => a.planId == planId).toList();
  }

  Future<void> replaceAssignmentsForPlan(
    String planId,
    List<dynamic> assignments,
  ) async {
    _readingPlanAssignments.removeWhere((a) => a.planId == planId);
    for (final a in assignments) {
      if (a is DbReadingPlanAssignment) {
        _readingPlanAssignments.add(a);
      } else {
        _readingPlanAssignments.add(
          DbReadingPlanAssignment(
            id: _nextId('assignment'),
            planId: a.planId.value,
            date: a.date.value,
            book: a.book.value,
            chapter: a.chapter.value,
            status: a.status.value,
          ),
        );
      }
    }
  }

  Future<int> updateAssignmentStatus({
    required String planId,
    required DateTime date,
    required String book,
    required int chapter,
    required String status,
  }) async {
    for (int i = 0; i < _readingPlanAssignments.length; i++) {
      final a = _readingPlanAssignments[i];
      if (a.planId == planId &&
          a.date == date &&
          a.book == book &&
          a.chapter == chapter) {
        _readingPlanAssignments[i] = DbReadingPlanAssignment(
          id: a.id,
          planId: a.planId,
          date: a.date,
          book: a.book,
          chapter: a.chapter,
          status: status,
        );
        return 1;
      }
    }
    return 0;
  }

  Future<int> deleteAssignmentsForPlan(String planId) async {
    _readingPlanAssignments.removeWhere((a) => a.planId == planId);
    return 1;
  }

  Future<List<DbReadingPlanRecord>> getAllReadingPlanRecords() async {
    final list = _readingPlanRecords.values.toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  Future<int> insertOrUpdateReadingPlanRecord(dynamic record) async {
    final r = record is DbReadingPlanRecord
        ? record
        : DbReadingPlanRecord(
            date: record.date.value,
            chaptersRead: record.chaptersRead.value,
            planChaptersCompleted: record.planChaptersCompleted.value,
          );
    _readingPlanRecords[r.date] = r;
    return 1;
  }

  Future<DbMigrationJournal?> getMigrationRecord(String dataGroup) async {
    return _migrationJournal[dataGroup];
  }

  Future<List<DbMigrationJournal>> getAllMigrationRecords() async {
    return _migrationJournal.values.toList();
  }

  Future<int> recordMigrationProgress({
    required String dataGroup,
    required int recordsMigrated,
    required String status,
    String? errorMessage,
  }) async {
    _migrationJournal[dataGroup] = DbMigrationJournal(
      dataGroup: dataGroup,
      recordsMigrated: recordsMigrated,
      migratedAt: DateTime.now(),
      status: status,
      errorMessage: errorMessage,
    );
    return 1;
  }
}
