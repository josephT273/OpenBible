import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/notes.dart';

void main() {
  group('Note', () {
    final testDate = DateTime(2024, 6, 15, 14, 30);

    Note createDefault() => Note(
          id: 42,
          localId: 1,
          title: 'My Note',
          content: 'This is the note content',
          verse: 'For God so loved the world',
          verseReference: 'John 3:16',
          book: 'John',
          chapter: 3,
          verseNumber: '16',
          userId: 'user-1',
          createdAt: testDate,
          date: testDate,
          lastModified: testDate,
          isLocalOnly: false,
          isBookmark: false,
        );

    group('constructor', () {
      test('creates with all fields', () {
        final n = createDefault();
        expect(n.id, 42);
        expect(n.localId, 1);
        expect(n.title, 'My Note');
        expect(n.content, 'This is the note content');
        expect(n.verse, 'For God so loved the world');
        expect(n.verseReference, 'John 3:16');
        expect(n.book, 'John');
        expect(n.chapter, 3);
        expect(n.verseNumber, '16');
        expect(n.userId, 'user-1');
        expect(n.createdAt, testDate);
        expect(n.date, testDate);
        expect(n.lastModified, testDate);
        expect(n.isLocalOnly, isFalse);
        expect(n.isBookmark, isFalse);
      });

      test('lastModified defaults to date when null', () {
        final n = Note(
          title: 'Test',
          content: 'Content',
          date: testDate,
        );
        expect(n.lastModified, testDate);
      });

      test('createdAt is null when not provided', () {
        final n = Note(
          title: 'Test',
          content: 'Content',
          date: testDate,
        );
        expect(n.createdAt, isNull);
      });
    });

    group('toJson', () {
      test('produces correct map', () {
        final n = createDefault();
        final json = n.toJson();
        expect(json['title'], 'My Note');
        expect(json['content'], 'This is the note content');
        expect(json['verse'], 'For God so loved the world');
        expect(json['verse_reference'], 'John 3:16');
        expect(json['book'], 'John');
        expect(json['chapter'], 3);
        expect(json['verse_number'], '16');
        expect(json['user_id'], 'user-1');
        expect(json['id'], 42);
        expect(json['is_bookmark'], isFalse);
      });

      test('omits null optional fields', () {
        final n = Note(
          title: 'Test',
          content: 'Content',
          date: testDate,
        );
        final json = n.toJson();
        expect(json['verse'], isNull);
        expect(json['verse_reference'], isNull);
        expect(json['book'], isNull);
        expect(json['chapter'], isNull);
        expect(json['verse_number'], isNull);
        expect(json['user_id'], isNull);
      });

      test('includes id when present', () {
        final n = Note(
          id: 99,
          title: 'Test',
          content: 'Content',
          date: testDate,
        );
        final json = n.toJson();
        expect(json['id'], 99);
      });

      test('includes localId when present', () {
        final n = Note(
          localId: 101,
          title: 'Test',
          content: 'Content',
          date: testDate,
        );
        final json = n.toJson();
        expect(json['localId'], 101);
      });

      test('handles isBookmark true', () {
        final n = Note(
          title: 'Test',
          content: 'Content',
          date: testDate,
          isBookmark: true,
        );
        final json = n.toJson();
        expect(json['is_bookmark'], isTrue);
      });
    });

    group('fromJson', () {
      test('restores all fields', () {
        final json = {
          'id': 42,
          'localId': 1,
          'title': 'Restored Note',
          'content': 'Restored content',
          'verse': 'Test verse',
          'verse_reference': 'Gen 1:1',
          'book': 'Genesis',
          'chapter': 1,
          'verse_number': '1',
          'user_id': 'user-2',
          'created_at': testDate.toIso8601String(),
          'last_modified': testDate.toIso8601String(),
          'is_bookmark': 'true',
        };
        final n = Note.fromJson(json);
        expect(n.id, 42);
        expect(n.localId, 1);
        expect(n.title, 'Restored Note');
        expect(n.content, 'Restored content');
        expect(n.verse, 'Test verse');
        expect(n.verseReference, 'Gen 1:1');
        expect(n.book, 'Genesis');
        expect(n.chapter, 1);
        expect(n.verseNumber, '1');
        expect(n.userId, 'user-2');
        expect(n.createdAt, testDate);
        expect(n.lastModified, testDate);
        expect(n.isBookmark, isTrue);
      });

      test('handles missing optional fields', () {
        final json = {
          'title': 'Test',
          'content': 'Content',
          'created_at': testDate.toIso8601String(),
        };
        final n = Note.fromJson(json);
        expect(n.verse, isNull);
        expect(n.verseReference, isNull);
        expect(n.book, isNull);
        expect(n.chapter, isNull);
        expect(n.verseNumber, isNull);
        expect(n.userId, isNull);
        expect(n.isBookmark, isFalse);
      });

      test('handles isBookmark as bool or string', () {
        final j1 = {
          'title': 'A',
          'content': 'B',
          'created_at': testDate.toIso8601String(),
          'is_bookmark': true,
        };
        final j2 = {
          'title': 'A',
          'content': 'B',
          'created_at': testDate.toIso8601String(),
          'is_bookmark': 'true',
        };
        expect(Note.fromJson(j1).isBookmark, isTrue);
        expect(Note.fromJson(j2).isBookmark, isTrue);
      });
    });

    group('copyWith', () {
      test('preserves unchanged fields', () {
        final n = createDefault();
        final copy = n.copyWith(content: 'Updated content');
        expect(copy.title, n.title);
        expect(copy.content, 'Updated content');
        expect(copy.book, n.book);
        expect(copy.verseReference, n.verseReference);
      });

      test('overrides specified fields', () {
        final n = createDefault();
        final copy = n.copyWith(
          title: 'New title',
          isBookmark: true,
        );
        expect(copy.title, 'New title');
        expect(copy.isBookmark, isTrue);
      });
    });

    group('drift columns', () {
      test('toColumns includes all keys', () {
        final n = createDefault();
        final cols = n.toColumns(false);
        expect(cols.containsKey('id'), isTrue);
        expect(cols.containsKey('local_id'), isTrue);
        expect(cols.containsKey('title'), isTrue);
        expect(cols.containsKey('content'), isTrue);
        expect(cols.containsKey('verse'), isTrue);
        expect(cols.containsKey('verse_reference'), isTrue);
        expect(cols.containsKey('book'), isTrue);
        expect(cols.containsKey('chapter'), isTrue);
        expect(cols.containsKey('verse_number'), isTrue);
        expect(cols.containsKey('user_id'), isTrue);
        expect(cols.containsKey('date'), isTrue);
        expect(cols.containsKey('last_modified'), isTrue);
        expect(cols.containsKey('is_bookmark'), isTrue);
        expect(cols.containsKey('is_local_only'), isTrue);
      });

      test('toColumns omits null optional fields', () {
        final n = Note(
          title: 'Test',
          content: 'Content',
          date: testDate,
        );
        final cols = n.toColumns(true);
        expect(cols.containsKey('verse_reference'), isFalse);
        expect(cols.containsKey('verse'), isFalse);
        expect(cols.containsKey('book'), isFalse);
        expect(cols.containsKey('chapter'), isFalse);
      });
    });

    test('round-trip JSON serialization', () {
      final original = createDefault();
      final json = original.toJson();
      final restored = Note.fromJson(json);
      expect(restored.title, original.title);
      expect(restored.content, original.content);
      expect(restored.verse, original.verse);
      expect(restored.verseReference, original.verseReference);
      expect(restored.book, original.book);
      expect(restored.chapter, original.chapter);
      expect(restored.verseNumber, original.verseNumber);
      expect(restored.isBookmark, original.isBookmark);
      expect(restored.isLocalOnly, original.isLocalOnly);
    });
  });
}
