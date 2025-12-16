import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:openbible/models/notes.dart' as note_model;
import 'package:openbible/models/verse_bookmark.dart' as bookmark_model;

part 'app_database.g.dart';

@UseRowClass(note_model.Note)
class Notes extends Table {
  IntColumn get localId => integer().autoIncrement()();
  IntColumn get id => integer().nullable()(); // Remote ID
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
  IntColumn get id => integer().autoIncrement()(); // local id
  IntColumn get remoteId => integer().nullable()();
  TextColumn get verseText => text()();
  TextColumn get verseReference => text()();
  TextColumn get book => text()();
  IntColumn get chapter => integer()();
  IntColumn get verse => integer()();
  DateTimeColumn get dateAdded => dateTime()();
  TextColumn get note => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
}

class DeletedNotes extends Table {
  IntColumn get noteId => integer().unique()();
}

@DriftDatabase(tables: [Notes, VerseBookmarks, DeletedNotes])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
  
  // Note methods
  Future<List<note_model.Note>> getAllNotes() => select(notes).get();
  Future<int> addNote(note_model.Note note) => into(notes).insert(note);
  Future<bool> updateNote(note_model.Note note) => update(notes).replace(note);
  Future<int> deleteNote(note_model.Note note) => delete(notes).delete(note);
  
  // Bookmark methods
  Future<List<bookmark_model.VerseBookmark>> getAllBookmarks() => select(verseBookmarks).get();
  Future<int> addBookmark(bookmark_model.VerseBookmark bookmark) => into(verseBookmarks).insert(bookmark);
  Future<bool> updateBookmark(bookmark_model.VerseBookmark bookmark) => update(verseBookmarks).replace(bookmark);
  Future<int> deleteBookmark(bookmark_model.VerseBookmark bookmark) => delete(verseBookmarks).delete(bookmark);

  // DeletedNote methods
  Future<List<DeletedNote>> getDeletedNotes() => select(deletedNotes).get();
  Future<int> addDeletedNote(DeletedNote deleted) => into(deletedNotes).insert(deleted);
  Future<void> clearDeletedNotes() => delete(deletedNotes).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
