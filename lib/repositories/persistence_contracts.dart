import 'package:openbible/models/notes.dart' as note_model;

/// Abstract persistence contract for notes.
abstract class NoteStore {
  Future<List<note_model.Note>> getAllNotes();
  Future<int> addNote(note_model.Note note);
  Future<bool> updateNote(note_model.Note note);
  Future<int> deleteNote(note_model.Note note);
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
