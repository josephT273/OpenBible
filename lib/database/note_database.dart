import 'package:hive/hive.dart';
import 'package:openbible/models/notes.dart';

class NoteDatabase {
  static final NoteDatabase _instance = NoteDatabase._internal();
  factory NoteDatabase() => _instance;
  NoteDatabase._internal();

  List<Note> notes = [];
  Box? _myBox;
  Box? _deletedBox;
  List<int> deletedNoteIds = [];
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    
    _myBox = await Hive.openBox("notes");
    _deletedBox = await Hive.openBox("deletedNotes");
    await _loadDeletedIds();
    _isInitialized = true;
  }

  Future<void> _loadDeletedIds() async {
    final stored = _deletedBox?.get('deleted', defaultValue: []);
    deletedNoteIds = List<int>.from(stored ?? []);
  }

  void createInitialData() {
    notes = [
      Note(
        title: "Sample Note",
        content: "This is a sample note.",
        date: DateTime.now(),
        lastModified: DateTime.now(),
        isLocalOnly: true,
      ),
    ];
    updateNotes(notes);
  }

  void loadNotes() {
    if (_myBox == null) return;
    final notesFromDB = _myBox!.values.toList();
    notes = notesFromDB
        .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> updateNotes(List<Note> newNotes) async {
    if (_myBox == null) return;
    notes = newNotes;
    await _myBox!.clear();
    for (var note in notes) {
      await _myBox!.add(note.toJson());
    }
  }

  void addNote(Note note) {
    print('NoteDatabase.addNote(): Adding note: ${note.toJson()}');
    
    // Update lastModified when adding/updating note
    final updatedNote = Note(
      id: note.id,
      title: note.title,
      content: note.content,
      verse: note.verse,
      verseReference: note.verseReference,
      book: note.book,
      chapter: note.chapter,
      verseNumber: note.verseNumber,
      userId: note.userId,
      date: note.date,
      lastModified: DateTime.now(),
      isLocalOnly: note.id == null,
      isBookmark: note.isBookmark,
    );
    
    print('NoteDatabase.addNote(): Updated note: ${updatedNote.toJson()}');
    
    notes.add(updatedNote);
    print('NoteDatabase.addNote(): Total notes after adding: ${notes.length}');
    print('NoteDatabase.addNote(): Bookmarks after adding: ${notes.where((n) => n.isBookmark).length}');
    
    updateNotes(notes);
  }

  void deleteNoteAt(int index) {
    if (index >= 0 && index < notes.length) {
      final note = notes[index];
      if (note.id != null) {
        deletedNoteIds.add(note.id!);
        _deletedBox?.put('deleted', deletedNoteIds);
      }
      notes.removeAt(index);
      updateNotes(notes);
    }
  }

  void deleteNoteById(int? id) {
    if (id != null) {
      deletedNoteIds.add(id);
      _deletedBox?.put('deleted', deletedNoteIds);
    }
    notes.removeWhere((n) => n.id == id);
    updateNotes(notes);
  }

  Future<void> clearDeletedIds() async {
    deletedNoteIds.clear();
    await _deletedBox?.put('deleted', deletedNoteIds);
  }

  void updateNote(Note updatedNote) {
    final index = notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      final noteWithTimestamp = Note(
        id: updatedNote.id,
        title: updatedNote.title,
        content: updatedNote.content,
        verse: updatedNote.verse,
        verseReference: updatedNote.verseReference,
        book: updatedNote.book,
        chapter: updatedNote.chapter,
        verseNumber: updatedNote.verseNumber,
        isBookmark: updatedNote.isBookmark,
        userId: updatedNote.userId,
        date: updatedNote.date,
        lastModified: DateTime.now(),
        isLocalOnly: updatedNote.id == null,
      );
      
      notes[index] = noteWithTimestamp;
      updateNotes(notes);
    }
  }

  List<Note> getPendingSyncNotes() {
    return notes.where((note) => note.id == null || note.isLocalOnly).toList();
  }

  List<Note> getLocalOnlyNotes() {
    return notes.where((note) => note.id == null).toList();
  }

  bool get hasData => _myBox?.isNotEmpty ?? false;
}
