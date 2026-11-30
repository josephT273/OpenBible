import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:openbible/database/bookmark_database.dart';
import 'package:openbible/models/notes.dart' as note_model;
import 'package:openbible/models/verse_bookmark.dart' as bookmark_model;
import 'package:openbible/repositories/persistence_contracts.dart';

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

@DataClassName('DbInstalledDatabase')
class InstalledDatabases extends Table {
  TextColumn get name => text()();
  DateTimeColumn get installedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {name};
}

@DataClassName('DbReadingPlan')
class ReadingPlans extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get books => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get reminderEnabled => boolean().withDefault(const Constant(false))();
  IntColumn get reminderHour => integer().withDefault(const Constant(6))();
  IntColumn get reminderMinute => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbReadingPlanAssignment')
class ReadingPlanAssignments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get planId => text().references(ReadingPlans, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  TextColumn get book => text()();
  IntColumn get chapter => integer()();
  TextColumn get status => text().withDefault(const Constant('pending'))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {planId, date, book, chapter},
  ];
}

@DataClassName('DbReadingPlanRecord')
class ReadingPlanRecords extends Table {
  DateTimeColumn get date => dateTime()();
  IntColumn get chaptersRead => integer().withDefault(const Constant(0))();
  IntColumn get planChaptersCompleted => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {date};
}

@DataClassName('DbAppStreak')
class AppStreaks extends Table {
  TextColumn get id => text()();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  TextColumn get lastActiveDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbMigrationJournal')
class MigrationJournal extends Table {
  TextColumn get dataGroup => text()();
  IntColumn get recordsMigrated => integer()();
  DateTimeColumn get migratedAt => dateTime()();
  TextColumn get status => text()();
  TextColumn get errorMessage => text().nullable()();

  @override
  Set<Column> get primaryKey => {dataGroup};
}

@DriftDatabase(
  tables: [
    Notes,
    VerseBookmarks,
    DeletedNotes,
    Highlights,
    ReadingHistory,
    UserSettings,
    InstalledDatabases,
    ReadingPlans,
    ReadingPlanAssignments,
    ReadingPlanRecords,
    AppStreaks,
    MigrationJournal,
  ],
)
class AppDatabase extends _$AppDatabase
    implements
        BookmarkDatabase,
        NoteStore,
        SettingsStore,
        InstalledDatabaseStore {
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
  int get schemaVersion => 4;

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
      if (from < 4) {
        await m.createTable(installedDatabases);
        await m.createTable(readingPlans);
        await m.createTable(readingPlanAssignments);
        await m.createTable(readingPlanRecords);
        await m.createTable(appStreaks);
        await m.createTable(migrationJournal);
      }
    },
  );

  // Note methods
  @override
  Future<List<note_model.Note>> getAllNotes() => select(notes).get();
  @override
  Future<int> addNote(note_model.Note note) => into(notes).insert(note);
  @override
  Future<bool> updateNote(note_model.Note note) => update(notes).replace(note);
  @override
  Future<int> deleteNote(note_model.Note note) => delete(notes).delete(note);

  // Bookmark methods
  @override
  Future<List<bookmark_model.VerseBookmark>> getAllBookmarks() =>
      select(verseBookmarks).get();
  @override
  Future<int> addBookmark(bookmark_model.VerseBookmark bookmark) =>
      into(verseBookmarks).insert(bookmark);
  @override
  Future<bool> updateBookmark(bookmark_model.VerseBookmark bookmark) =>
      update(verseBookmarks).replace(bookmark);
  @override
  Future<int> deleteBookmark(bookmark_model.VerseBookmark bookmark) =>
      delete(verseBookmarks).delete(bookmark);
  @override
  Future<void> clearAllBookmarks() => delete(verseBookmarks).go();

  // DeletedNote methods
  Future<void> init() async {}

  Future<List<DeletedNote>> getDeletedNotes() => select(deletedNotes).get();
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
  Future<int> addDeletedNoteById(int noteId) => into(deletedNotes).insert(
    DeletedNotesCompanion.insert(noteId: noteId),
    mode: InsertMode.insertOrIgnore,
  );
  @override
  Future<void> clearDeletedNotes() => delete(deletedNotes).go();

  // Highlight methods
  Future<List<Highlight>> getAllHighlights() => select(highlights).get();
  Future<List<Highlight>> getHighlightsByVersion(String versionId) =>
      (select(highlights)..where((h) => h.versionId.equals(versionId))).get();
  Future<int> addHighlight(HighlightsCompanion highlight) =>
      into(highlights).insert(highlight);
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
      into(highlights).insert(
        HighlightsCompanion.insert(
          verseReference: verseReference,
          book: book,
          chapter: chapter,
          verseNumber: verseNumber,
          verseText: verseText,
          color: color,
          versionId: versionId,
          dateCreated: dateCreated,
        ),
      );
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

  Future<int> addReadingHistoryEntry({
    required String book,
    required int chapter,
    required String versionId,
    required DateTime lastRead,
    required int versesRead,
  }) =>
      addOrUpdateReadingHistory(
        ReadingHistoryCompanion.insert(
          book: book,
          chapter: chapter,
          versionId: versionId,
          lastRead: lastRead,
          versesRead: Value(versesRead),
        ),
      );

  // User settings methods
  @override
  Future<String?> getSetting(String key) async {
    final result = await (select(
      userSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return result?.value;
  }

  @override
  Future<Map<String, String>> getAllSettings() async {
    final list = await select(userSettings).get();
    return {for (final item in list) item.key: item.value};
  }

  @override
  Future<int> deleteSetting(String key) =>
      (delete(userSettings)..where((s) => s.key.equals(key))).go();

  @override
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

  // Installed databases methods
  @override
  Future<List<String>> getInstalledDatabases() async {
    final rows = await select(installedDatabases).get();
    return rows.map((r) => r.name).toList();
  }

  @override
  Future<bool> isDatabaseInstalled(String name) async {
    final row = await (select(
      installedDatabases,
    )..where((d) => d.name.equals(name))).getSingleOrNull();
    return row != null;
  }

  @override
  Future<int> addInstalledDatabase(String name, [DateTime? installedAt]) {
    return into(installedDatabases).insertOnConflictUpdate(
      InstalledDatabasesCompanion(
        name: Value(name),
        installedAt: Value(installedAt ?? DateTime.now()),
      ),
    );
  }

  @override
  Future<int> removeInstalledDatabase(String name) =>
      (delete(installedDatabases)..where((d) => d.name.equals(name))).go();

  // App streak methods
  Future<DbAppStreak?> getStreak(String id) =>
      (select(appStreaks)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<int> saveStreak(
    String id,
    int current,
    int longest,
    String? lastActiveDate,
  ) {
    return into(appStreaks).insertOnConflictUpdate(
      AppStreaksCompanion(
        id: Value(id),
        currentStreak: Value(current),
        longestStreak: Value(longest),
        lastActiveDate: Value(lastActiveDate),
      ),
    );
  }

  // Reading plans methods
  Future<List<DbReadingPlan>> getAllReadingPlans() =>
      select(readingPlans).get();

  Future<DbReadingPlan?> getReadingPlan(String id) =>
      (select(readingPlans)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertOrUpdateReadingPlan(ReadingPlansCompanion plan) =>
      into(readingPlans).insertOnConflictUpdate(plan);

  Future<int> deleteReadingPlan(String id) =>
      (delete(readingPlans)..where((p) => p.id.equals(id))).go();

  // Reading plan assignments methods
  Future<List<DbReadingPlanAssignment>> getAssignmentsForPlan(String planId) =>
      (select(readingPlanAssignments)
            ..where((a) => a.planId.equals(planId))
            ..orderBy([(a) => OrderingTerm.asc(a.date)]))
          .get();

  Future<void> replaceAssignmentsForPlan(
    String planId,
    List<ReadingPlanAssignmentsCompanion> assignments,
  ) async {
    await transaction(() async {
      await (delete(readingPlanAssignments)
            ..where((a) => a.planId.equals(planId)))
          .go();
      for (final a in assignments) {
        await into(readingPlanAssignments).insert(a);
      }
    });
  }

  Future<int> updateAssignmentStatus({
    required String planId,
    required DateTime date,
    required String book,
    required int chapter,
    required String status,
  }) {
    return (update(readingPlanAssignments)
          ..where(
            (a) =>
                a.planId.equals(planId) &
                a.date.equals(date) &
                a.book.equals(book) &
                a.chapter.equals(chapter),
          ))
        .write(ReadingPlanAssignmentsCompanion(status: Value(status)));
  }

  Future<int> deleteAssignmentsForPlan(String planId) =>
      (delete(readingPlanAssignments)
            ..where((a) => a.planId.equals(planId)))
          .go();

  // Reading plan records methods
  Future<List<DbReadingPlanRecord>> getAllReadingPlanRecords() =>
      (select(readingPlanRecords)
            ..orderBy([(r) => OrderingTerm.asc(r.date)]))
          .get();

  Future<int> insertOrUpdateReadingPlanRecord(
    ReadingPlanRecordsCompanion record,
  ) =>
      into(readingPlanRecords).insertOnConflictUpdate(record);

  // Migration journal methods
  Future<DbMigrationJournal?> getMigrationRecord(String dataGroup) =>
      (select(migrationJournal)
            ..where((m) => m.dataGroup.equals(dataGroup)))
          .getSingleOrNull();

  Future<List<DbMigrationJournal>> getAllMigrationRecords() =>
      select(migrationJournal).get();

  Future<int> recordMigrationProgress({
    required String dataGroup,
    required int recordsMigrated,
    required String status,
    String? errorMessage,
  }) {
    return into(migrationJournal).insertOnConflictUpdate(
      MigrationJournalCompanion(
        dataGroup: Value(dataGroup),
        recordsMigrated: Value(recordsMigrated),
        migratedAt: Value(DateTime.now()),
        status: Value(status),
        errorMessage: Value(errorMessage),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'db.sqlite'));
      return NativeDatabase(file);
    } catch (_) {
      return NativeDatabase.memory();
    }
  });
}
