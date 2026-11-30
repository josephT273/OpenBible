import 'package:flutter/foundation.dart';
import 'package:openbible/models/notes.dart' as note_model;
import 'package:openbible/repositories/persistence_contracts.dart';
import 'app_database.dart'
    if (dart.library.html) 'app_database_web.dart'
    as drift_db;

class NoteDatabase extends ChangeNotifier {
  static final NoteDatabase _instance = NoteDatabase._internal();
  factory NoteDatabase() => _instance;
  NoteDatabase._internal();

  NoteStore? _storeOverride;
  NoteStore get _db => _storeOverride ?? drift_db.AppDatabase.instance;

  /// Allows injecting a custom [NoteStore] (e.g., for unit tests).
  void setStoreForTesting(NoteStore? store) {
    _storeOverride = store;
  }

  List<note_model.Note> notes = [];
  List<int> deletedNoteIds = [];
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;
    await loadNotes();
    await _loadDeletedIds();
    _isInitialized = true;
  }

  Future<void> reload() async {
    await loadNotes();
    await _loadDeletedIds();
    _isInitialized = true;
  }

  Future<void> _loadDeletedIds() async {
    final stored = await _db.getDeletedNoteRecords();
    deletedNoteIds = stored.map((row) => row.noteId).toList();
  }

  Future<void> loadNotes() async {
    notes = await _db.getAllNotes();
    notifyListeners();
  }

  Future<void> addNote(note_model.Note note) async {
    await _db.addNote(note);
    await loadNotes();
  }

  Future<void> updateNote(note_model.Note updatedNote) async {
    await _db.updateNote(updatedNote);
    await loadNotes();
  }

  Future<void> deleteNoteById(int? remoteId, int? localId) async {
    if (remoteId != null) {
      await _db.addDeletedNoteById(remoteId);
      if (!deletedNoteIds.contains(remoteId)) {
        deletedNoteIds.add(remoteId);
      }
    }
    final noteToDelete = notes.where((n) {
      if (localId != null && n.localId == localId) return true;
      if (remoteId != null && n.id == remoteId) return true;
      return false;
    }).firstOrNull;

    if (noteToDelete != null) {
      await _db.deleteNote(noteToDelete);
    } else if (localId != null) {
      await _db.deleteNote(
        note_model.Note(
          localId: localId,
          id: remoteId,
          title: '',
          content: '',
          date: DateTime.now(),
        ),
      );
    }
    await loadNotes();
  }

  Future<void> clearDeletedIds() async {
    await _db.clearDeletedNotes();
    deletedNoteIds.clear();
  }

  List<note_model.Note> getPendingSyncNotes() {
    return notes.where((note) => note.isLocalOnly || note.id == null).toList();
  }

  bool get hasData => notes.isNotEmpty;
}
