import 'package:hive/hive.dart';
import 'package:openbible/models/notes.dart';

class NoteDatabase {
  List<Note> notes = [];
  final _myBox = Hive.box("NoteBox");

  void createInitialData() {
    notes = [
      Note(
        title: "Sample Note",
        content: "This is a sample note.",
        date: DateTime.now(),
      ),
    ];
    final notesToDB = notes.map((e) => e.toJson()).toList();
    _myBox.put("notes", notesToDB);
  }

  void loadNotes() {
    final notesFromDB = _myBox.get("notes");
    if (notesFromDB != null) {
      notes = List<Note>.from(
        (notesFromDB as List).map(
          (e) => Note.fromJson(Map<String, dynamic>.from(e)),
        ),
      );
    }
  }

  void updateNotes(List<Note> notes) {
    notes = notes;
    final notesToDB = notes.map((e) => e.toJson()).toList();
    _myBox.put("notes", notesToDB);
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
}
