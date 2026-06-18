import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';

import '../../mocks/mock_bookmark_database.dart';

void main() {
  late MockBookmarkDatabase mockDb;
  late VerseBookmarkProvider provider;

  setUpAll(() {
    registerFallbackValue(VerseBookmarkFake());
  });

  setUp(() {
    mockDb = MockBookmarkDatabase();
    provider = VerseBookmarkProvider(database: mockDb);
  });

  group('initialization', () {
    test('starts with empty bookmarks', () {
      expect(provider.bookmarks, isEmpty);
      expect(provider.isInitialized, isFalse);
    });

    test('initialize loads bookmarks from database', () async {
      final bookmarks = [
        createTestBookmark(verseReference: 'Gen 1:1'),
        createTestBookmark(verseReference: 'John 3:16'),
      ];
      when(() => mockDb.getAllBookmarks()).thenAnswer((_) async => bookmarks);

      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.bookmarks, hasLength(2));
    });
  });

  group('addBookmark', () {
    test('adds bookmark and refreshes list', () async {
      final bookmark = createTestBookmark(verseReference: 'Gen 1:1');
      when(() => mockDb.addBookmark(any())).thenAnswer((_) async => 1);
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => [bookmark]);

      await provider.addBookmark(bookmark);

      verify(() => mockDb.addBookmark(bookmark)).called(1);
      expect(provider.bookmarks, hasLength(1));
    });

    test('does not add duplicate based on verseReference', () async {
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => [createTestBookmark(verseReference: 'Gen 1:1')]);

      await provider.initialize();

      final bookmark = createTestBookmark(verseReference: 'Gen 1:1');
      await provider.addBookmark(bookmark);

      verifyNever(() => mockDb.addBookmark(any()));
    });
  });

  group('removeBookmark', () {
    test('removes bookmark and refreshes list', () async {
      final existing = [createTestBookmark(verseReference: 'Gen 1:1')];
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => existing);

      await provider.initialize();
      expect(provider.bookmarks, hasLength(1));

      when(() => mockDb.deleteBookmark(existing.first))
          .thenAnswer((_) async => 1);
      when(() => mockDb.getAllBookmarks()).thenAnswer((_) async => []);

      await provider.removeBookmark(existing.first);

      verify(() => mockDb.deleteBookmark(existing.first)).called(1);
      expect(provider.bookmarks, isEmpty);
    });
  });

  group('updateBookmark', () {
    test('updates bookmark and refreshes list', () async {
      final existing = [createTestBookmark(verseReference: 'Gen 1:1')];
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => existing);

      await provider.initialize();

      when(() => mockDb.updateBookmark(existing.first))
          .thenAnswer((_) async => true);
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => existing);

      await provider.updateBookmark(existing.first);

      verify(() => mockDb.updateBookmark(existing.first)).called(1);
    });
  });

  group('toggleFavorite', () {
    test('toggles isFavorite and updates', () async {
      final existing = [
        createTestBookmark(verseReference: 'Gen 1:1', isFavorite: false),
      ];
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => existing);

      await provider.initialize();

      when(() => mockDb.updateBookmark(any())).thenAnswer((_) async => true);
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => existing);

      await provider.toggleFavorite(existing.first);

      final captured = verify(() => mockDb.updateBookmark(captureAny()))
          .captured
          .first as VerseBookmark;
      expect(captured.isFavorite, isTrue);
    });
  });

  group('isBookmarked', () {
    test('returns true if verseReference exists', () async {
      when(() => mockDb.getAllBookmarks()).thenAnswer(
        (_) async => [createTestBookmark(verseReference: 'Gen 1:1')],
      );

      await provider.initialize();

      expect(provider.isBookmarked('Gen 1:1'), isTrue);
      expect(provider.isBookmarked('John 3:16'), isFalse);
    });
  });

  group('getBookmarkByReference', () {
    test('returns bookmark when found', () async {
      final existing = [createTestBookmark(verseReference: 'Gen 1:1')];
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => existing);

      await provider.initialize();

      final result = provider.getBookmarkByReference('Gen 1:1');
      expect(result, isNotNull);
      expect(result!.verseReference, 'Gen 1:1');
    });

    test('returns null when not found', () async {
      when(() => mockDb.getAllBookmarks()).thenAnswer((_) async => []);

      await provider.initialize();

      expect(provider.getBookmarkByReference('Gen 1:1'), isNull);
    });
  });

  group('getFavoriteBookmarks', () {
    test('returns only favorites', () async {
      when(() => mockDb.getAllBookmarks()).thenAnswer(
        (_) async => [
          createTestBookmark(verseReference: 'Gen 1:1', isFavorite: true),
          createTestBookmark(verseReference: 'John 3:16', isFavorite: false),
        ],
      );

      await provider.initialize();

      final favorites = provider.getFavoriteBookmarks();
      expect(favorites, hasLength(1));
      expect(favorites.first.verseReference, 'Gen 1:1');
    });
  });

  group('searchBookmarks', () {
    test('returns all bookmarks for empty query', () async {
      final bookmarks = [
        createTestBookmark(verseText: 'In the beginning'),
        createTestBookmark(verseText: 'For God so loved'),
      ];
      when(() => mockDb.getAllBookmarks())
          .thenAnswer((_) async => bookmarks);

      await provider.initialize();

      expect(provider.searchBookmarks(''), hasLength(2));
    });

    test('filters by verse text', () async {
      when(() => mockDb.getAllBookmarks()).thenAnswer(
        (_) async => [
          createTestBookmark(
            verseText: 'In the beginning',
            verseReference: 'Gen 1:1',
          ),
          createTestBookmark(
            verseText: 'For God so loved',
            verseReference: 'John 3:16',
          ),
        ],
      );

      await provider.initialize();

      final results = provider.searchBookmarks('beginning');
      expect(results, hasLength(1));
      expect(results.first.verseReference, 'Gen 1:1');
    });

    test('filters by note text', () async {
      when(() => mockDb.getAllBookmarks()).thenAnswer(
        (_) async => [
          createTestBookmark(verseReference: 'Gen 1:1', note: 'Creation story'),
          createTestBookmark(verseReference: 'John 3:16'),
        ],
      );

      await provider.initialize();

      final results = provider.searchBookmarks('creation');
      expect(results, hasLength(1));
    });
  });

  group('clearAllBookmarks', () {
    test('clears all bookmarks', () async {
      when(() => mockDb.getAllBookmarks()).thenAnswer(
        (_) async => [createTestBookmark(verseReference: 'Gen 1:1')],
      );

      await provider.initialize();
      expect(provider.bookmarks, isNotEmpty);

      when(() => mockDb.clearAllBookmarks()).thenAnswer((_) async => {});
      when(() => mockDb.getAllBookmarks()).thenAnswer((_) async => []);

      await provider.clearAllBookmarks();

      verify(() => mockDb.clearAllBookmarks()).called(1);
      expect(provider.bookmarks, isEmpty);
    });
  });
}
