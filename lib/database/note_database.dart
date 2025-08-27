import 'package:hive/hive.dart';
import 'package:openbible/models/notes.dart';

class NoteDatabase {
  List<Note> notes = [];
  late final Box _myBox;

  Future<void> init() async {
    _myBox = await Hive.openBox("notes");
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
      notes.removeAt(index);
      updateNotes(notes);
    }
  }

  void deleteNoteById(int? id) {
    notes.removeWhere((n) => n.id == id);
    updateNotes(notes);
  }

  bool get hasData => _myBox.isNotEmpty;
}
