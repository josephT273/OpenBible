import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/database/app_database_web.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/settings_service.dart';

void main() {
  group('Web AppDatabase parity', () {
    setUp(() async {
      await AppDatabase.resetInstance();
    });

    test('init is idempotent and resetInstance clears state', () async {
      final db = AppDatabase.instance;
      expect(db.isInitialized, isFalse);
      await Future.wait([db.init(), db.init()]);
      expect(db.isInitialized, isTrue);

      await AppDatabase.resetInstance();
      expect(AppDatabase.instance.isInitialized, isFalse);
    });

    test('bookmarks CRUD preserves id, remoteId, and color', () async {
      final db = AppDatabase.instance;
      final id = await db.addBookmark(
        VerseBookmark(
          remoteId: 88,
          verseText: 'In the beginning',
          verseReference: 'Genesis 1:1',
          book: 'Genesis',
          chapter: 1,
          verse: 1,
          dateAdded: DateTime(2025, 1, 1),
          isFavorite: true,
          color: 0xFF112233,
        ),
      );

      final list = await db.getAllBookmarks();
      expect(list.length, 1);
      expect(list.first.id, id);
      expect(list.first.remoteId, 88);
      expect(list.first.color, 0xFF112233);
      expect(list.first.isFavorite, isTrue);

      final updated = await db.updateBookmark(
        list.first.copyWith(note: 'Updated', color: 0xFF445566),
      );
      expect(updated, isTrue);

      final afterUpdate = await db.getAllBookmarks();
      expect(afterUpdate.first.note, 'Updated');
      expect(afterUpdate.first.color, 0xFF445566);

      final deleted = await db.deleteBookmark(afterUpdate.first);
      expect(deleted, 1);
      expect(await db.getAllBookmarks(), isEmpty);
    });

    test(
      'notes, highlights, reading history, settings, and registry CRUD work',
      () async {
        final db = AppDatabase.instance;

        final noteId = await db.addNote(
          Note(
            title: 'Study',
            content: 'Grace',
            date: DateTime(2025, 1, 1),
            isLocalOnly: true,
          ),
        );
        final notes = await db.getAllNotes();
        expect(notes.length, 1);
        expect(notes.first.localId, noteId);

        await db.addHighlightEntry(
          verseReference: 'John 3:16',
          book: 'John',
          chapter: 3,
          verseNumber: 16,
          verseText: 'For God so loved',
          color: '#FFFF00',
          versionId: 'KJV',
          dateCreated: DateTime(2025, 1, 1),
        );
        expect((await db.getHighlightsByVersion('KJV')).length, 1);

        await db.addReadingHistoryEntry(
          book: 'John',
          chapter: 3,
          versionId: 'KJV',
          lastRead: DateTime(2025, 1, 2),
          versesRead: 36,
        );
        final lastRead = await db.getLastRead('John', 3, 'KJV');
        expect(lastRead?.versesRead, 36);

        SettingsService.instance.setStoreForTesting(db);
        await SettingsService.instance.put('test_key', 'test_val');
        expect(await db.getSetting('test_key'), 'test_val');
        SettingsService.instance.setStoreForTesting(null);

        final registry = DatabaseRegistryService();
        registry.setStoreForTesting(db);
        registry.markInstalled('strongs.sqlite');
        expect(registry.isInstalled('strongs.sqlite'), isTrue);
        registry.markRemoved('strongs.sqlite');
        expect(registry.isInstalled('strongs.sqlite'), isFalse);
        registry.setStoreForTesting(null);
      },
    );
  });
}
