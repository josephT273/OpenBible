import 'package:hive/hive.dart';
import 'package:openbible/models/notes.dart';

class NoteDatabase {
  List<Note> notes = [];
  late final Box _myBox;
  late final Box _deletedBox;
  List<int> deletedNoteIds = [];

  Future<void> init() async {
    _myBox = await Hive.openBox("notes");
    _deletedBox = await Hive.openBox("deletedNotes");
    await _loadDeletedIds();
  }

  Future<void> _loadDeletedIds() async {
    final stored = _deletedBox.get('deleted', defaultValue: []);
    deletedNoteIds = List<int>.from(stored);
  }

  void createInitialData() {
    notes = [
      Note(
        title: "Sample Note",
        content: "This is a sample note.",
        date: DateTime.now(),
      ),
    ];
    updateNotes(notes);
  }

  void loadNotes() {
    final notesFromDB = _myBox.values.toList();
    notes = notesFromDB
        .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> updateNotes(List<Note> newNotes) async {
    notes = newNotes;
    await _myBox.clear();
    for (var note in notes) {
      await _myBox.add(note.toJson());
    }
  }

  void addNote(Note note) {
    notes.add(note);
    updateNotes(notes);
  }

  void deleteNoteAt(int index) {
    if (index >= 0 && index < notes.length) {
      final note = notes[index];
      if (note.id != null) {
        deletedNoteIds.add(note.id!);
        _deletedBox.put('deleted', deletedNoteIds);
      }
      notes.removeAt(index);
      updateNotes(notes);
    }
  }

  void deleteNoteById(int? id) {
    if (id != null) {
      deletedNoteIds.add(id);
      _deletedBox.put('deleted', deletedNoteIds);
    }
    notes.removeWhere((n) => n.id == id);
    updateNotes(notes);
  }

  Future<void> clearDeletedIds() async {
    deletedNoteIds.clear();
    await _deletedBox.put('deleted', deletedNoteIds);
  }

  bool get hasData => _myBox.isNotEmpty;
}
