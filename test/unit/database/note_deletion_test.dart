import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/database/app_database_web.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';

void main() {
  group('DeletedNotes queue integrity', () {
    setUp(() async {
      await AppDatabase.resetInstance();
    });

    test(
      'assigns distinct auto-increment IDs and preserves remote note IDs',
      () async {
        final db = AppDatabase.instance;

        final id1 = await db.addDeletedNoteById(101);
        final id2 = await db.addDeletedNoteById(202);
        final dupId = await db.addDeletedNoteById(101);

        expect(id1, isNot(equals(id2)));
        expect(dupId, equals(id1));

        final deleted = await db.getDeletedNotes();
        expect(deleted.length, 2);
        expect(deleted.map((d) => d.noteId).toSet(), {101, 202});
        expect(deleted.every((d) => d.id != null && d.id! > 0), isTrue);
      },
    );

    test(
      'NoteDatabase.deleteNoteById queues remote IDs without duplicates',
      () async {
        final noteDb = NoteDatabase();
        await noteDb.init();
        await noteDb.clearDeletedIds();

        final note1 = Note(
          id: 501,
          title: 'First',
          content: 'Body 1',
          date: DateTime(2025, 1, 1),
        );
        final note2 = Note(
          id: 502,
          title: 'Second',
          content: 'Body 2',
          date: DateTime(2025, 1, 2),
        );

        await noteDb.addNote(note1);
        await noteDb.addNote(note2);
        await noteDb.deleteNoteById(501, null);
        await noteDb.deleteNoteById(502, null);
        await noteDb.deleteNoteById(501, null);

        expect(noteDb.deletedNoteIds, [501, 502]);

        await noteDb.reload();
        expect(noteDb.deletedNoteIds, [501, 502]);
      },
    );
  });
}
