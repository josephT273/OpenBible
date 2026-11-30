import 'package:openbible/models/notes.dart' as note_model;

/// Platform-agnostic record of a deleted remote note pending sync.
class DeletedNoteRecord {
  final int? id;
  final int noteId;

  const DeletedNoteRecord({this.id, required this.noteId});
}

/// Abstract persistence contract for notes and their deletion queue.
abstract class NoteStore {
  Future<List<note_model.Note>> getAllNotes();
  Future<int> addNote(note_model.Note note);
  Future<bool> updateNote(note_model.Note note);
  Future<int> deleteNote(note_model.Note note);
  Future<List<DeletedNoteRecord>> getDeletedNoteRecords();
  Future<int> addDeletedNoteById(int noteId);
  Future<void> clearDeletedNotes();
}

/// Abstract persistence contract for key-value user settings.
abstract class SettingsStore {
  Future<String?> getSetting(String key);
  Future<Map<String, String>> getAllSettings();
  Future<int> setSetting(String key, String value);
  Future<int> deleteSetting(String key);
}

/// Abstract persistence contract for tracking installed study databases.
abstract class InstalledDatabaseStore {
  Future<List<String>> getInstalledDatabases();
  Future<bool> isDatabaseInstalled(String name);
  Future<int> addInstalledDatabase(String name, [DateTime? installedAt]);
  Future<int> removeInstalledDatabase(String name);
}
