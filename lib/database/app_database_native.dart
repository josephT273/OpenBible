import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:openbible/models/notes.dart' as note_model;
import 'package:openbible/models/verse_bookmark.dart' as bookmark_model;

part 'app_database_native.g.dart';

@UseRowClass(note_model.Note)
class Notes extends Table {
  IntColumn get localId => integer().autoIncrement()();
  IntColumn get id => integer().nullable()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get verse => text().nullable()();
  TextColumn get verseReference => text().nullable()();
  TextColumn get book => text().nullable()();
  IntColumn get chapter => integer().nullable()();
  TextColumn get verseNumber => text().nullable()();
  TextColumn get userId => text().nullable()();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get lastModified => dateTime()();
  BoolColumn get isBookmark => boolean().withDefault(const Constant(false))();
  BoolColumn get isLocalOnly => boolean().withDefault(const Constant(true))();
}

@UseRowClass(bookmark_model.VerseBookmark)
class VerseBookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get remoteId => integer().nullable()();
  TextColumn get verseText => text()();
  TextColumn get verseReference => text()();
  TextColumn get book => text()();
  IntColumn get chapter => integer()();
  IntColumn get verse => integer()();
  DateTimeColumn get dateAdded => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get color => integer().nullable()();
}

class DeletedNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get noteId => integer().unique()();
}

class Highlights extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get verseReference => text()();
  TextColumn get book => text()();
  IntColumn get chapter => integer()();
  IntColumn get verseNumber => integer()();
  TextColumn get verseText => text()();
  TextColumn get color => text()();
  TextColumn get versionId => text()();
  DateTimeColumn get dateCreated => dateTime()();
}

class ReadingHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get book => text()();
  IntColumn get chapter => integer()();
  TextColumn get versionId => text()();
  DateTimeColumn get lastRead => dateTime()();
  IntColumn get versesRead => integer().withDefault(const Constant(0))();
}

class UserSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text()();
  DateTimeColumn get lastModified => dateTime()();
}

@DriftDatabase(
  tables: [
    Notes,
    VerseBookmarks,
    DeletedNotes,
    Highlights,
    ReadingHistory,
    UserSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());

  static AppDatabase? _instance;

  static AppDatabase get instance {
    _instance ??= AppDatabase._internal();
    return _instance!;
  }

  static Future<void> resetInstance() async {
    if (_instance != null) {
      await _instance!.close();
      _instance = null;
    }
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        try {
          await m.addColumn(verseBookmarks, verseBookmarks.color);
        } on SqliteException catch (e) {
          if (e.resultCode != 1) rethrow;
        }
      }
      if (from < 3) {
        try {
          await m.addColumn(deletedNotes, deletedNotes.id);
        } on SqliteException catch (e) {
          if (e.resultCode != 1) rethrow;
        }
      }
    },
  );

  // Note methods
  Future<List<note_model.Note>> getAllNotes() => select(notes).get();
  Future<int> addNote(note_model.Note note) => into(notes).insert(note);
  Future<bool> updateNote(note_model.Note note) => update(notes).replace(note);
  Future<int> deleteNote(note_model.Note note) => delete(notes).delete(note);

  // Bookmark methods
  Future<List<bookmark_model.VerseBookmark>> getAllBookmarks() =>
      select(verseBookmarks).get();
  Future<int> addBookmark(bookmark_model.VerseBookmark bookmark) =>
      into(verseBookmarks).insert(bookmark);
  Future<bool> updateBookmark(bookmark_model.VerseBookmark bookmark) =>
      update(verseBookmarks).replace(bookmark);
  Future<int> deleteBookmark(bookmark_model.VerseBookmark bookmark) =>
      delete(verseBookmarks).delete(bookmark);
  Future<void> clearAllBookmarks() => delete(verseBookmarks).go();

  // DeletedNote methods
  Future<List<DeletedNote>> getDeletedNotes() => select(deletedNotes).get();
  Future<int> addDeletedNote(DeletedNote deleted) =>
      into(deletedNotes).insert(deleted);
  Future<void> clearDeletedNotes() => delete(deletedNotes).go();

  // Highlight methods
  Future<List<Highlight>> getAllHighlights() => select(highlights).get();
  Future<List<Highlight>> getHighlightsByVersion(String versionId) =>
      (select(highlights)..where((h) => h.versionId.equals(versionId))).get();
  Future<int> addHighlight(HighlightsCompanion highlight) =>
      into(highlights).insert(highlight);
  Future<int> deleteHighlight(int id) =>
      (delete(highlights)..where((h) => h.id.equals(id))).go();

  // Reading history methods
  Future<List<ReadingHistoryData>> getReadingHistory() => (select(
    readingHistory,
  )..orderBy([(t) => OrderingTerm.desc(t.lastRead)])).get();
  Future<ReadingHistoryData?> getLastRead(
    String book,
    int chapter,
    String versionId,
  ) =>
      (select(readingHistory)..where(
            (r) =>
                r.book.equals(book) &
                r.chapter.equals(chapter) &
                r.versionId.equals(versionId),
          ))
          .getSingleOrNull();
  Future<int> addOrUpdateReadingHistory(ReadingHistoryCompanion entry) async {
    final existing = await getLastRead(
      entry.book.value,
      entry.chapter.value,
      entry.versionId.value,
    );
    if (existing != null) {
      return (update(
        readingHistory,
      )..where((r) => r.id.equals(existing.id))).write(
        ReadingHistoryCompanion(
          lastRead: entry.lastRead,
          versesRead: entry.versesRead,
        ),
      );
    }
    return into(readingHistory).insert(entry);
  }

  // User settings methods
  Future<String?> getSetting(String key) async {
    final result = await (select(
      userSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return result?.value;
  }

  Future<int> setSetting(String key, String value) async {
    final existing = await (select(
      userSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    if (existing != null) {
      return (update(
        userSettings,
      )..where((s) => s.id.equals(existing.id))).write(
        UserSettingsCompanion(
          value: Value(value),
          lastModified: Value(DateTime.now()),
        ),
      );
    }
    return into(userSettings).insert(
      UserSettingsCompanion(
        key: Value(key),
        value: Value(value),
        lastModified: Value(DateTime.now()),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
