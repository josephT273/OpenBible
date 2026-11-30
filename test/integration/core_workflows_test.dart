import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/database/app_database_web.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';

void main() {
  group('Core persistence workflows', () {
    setUp(() async {
      await AppDatabase.resetInstance();
    });

    test(
      'Bookmarks workflow: create, update metadata, reload, delete',
      () async {
        final db = AppDatabase.instance;
        final provider = VerseBookmarkProvider(database: db);
        await provider.initialize();

        await provider.addBookmark(
          VerseBookmark(
            verseText: 'The Lord is my shepherd',
            verseReference: 'Psalm 23:1',
            book: 'Psalms',
            chapter: 23,
            verse: 1,
            dateAdded: DateTime(2025, 2, 1),
          ),
        );
        expect(provider.isBookmarked('Psalm 23:1'), isTrue);

        final created = provider.getBookmarkByReference('Psalm 23:1')!;
        await provider.updateBookmark(
          created.copyWith(
            note: 'Comfort',
            isFavorite: true,
            color: 0xFF00FF00,
          ),
        );

        // Simulate restart with fresh provider reading same store.
        final restartedProvider = VerseBookmarkProvider(database: db);
        await restartedProvider.initialize();
        final restored = restartedProvider.getBookmarkByReference('Psalm 23:1');
        expect(restored, isNotNull);
        expect(restored!.note, 'Comfort');
        expect(restored.isFavorite, isTrue);
        expect(restored.color, 0xFF00FF00);

        await restartedProvider.removeBookmark(restored);
        expect(restartedProvider.isBookmarked('Psalm 23:1'), isFalse);
      },
    );

    test(
      'Notes workflow: create, edit, delete, reload deletion queue',
      () async {
        final db = AppDatabase.instance;
        final noteDb = NoteDatabase();
        noteDb.setStoreForTesting(db);
        await noteDb.clearDeletedIds();
        await noteDb.reload();

        await noteDb.addNote(
          Note(
            id: 777,
            title: 'Initial Title',
            content: 'Initial Content',
            date: DateTime(2025, 2, 1),
            isLocalOnly: false,
          ),
        );
        expect(noteDb.notes.length, 1);

        final added = noteDb.notes.first;
        await noteDb.updateNote(added.copyWith(title: 'Edited Title'));
        expect(noteDb.notes.first.title, 'Edited Title');

        await noteDb.deleteNoteById(added.id, added.localId);
        expect(noteDb.notes, isEmpty);
        expect(noteDb.deletedNoteIds, [777]);

        // Simulate restart reload.
        await noteDb.reload();
        expect(noteDb.notes, isEmpty);
        expect(noteDb.deletedNoteIds, [777]);
        noteDb.setStoreForTesting(null);
      },
    );
  });
}
