import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/verse_bookmark.dart';

void main() {
  group('VerseBookmark', () {
    final testDate = DateTime(2024, 1, 15, 10, 30);

    VerseBookmark createDefault() => VerseBookmark(
          verseText: 'For God so loved the world',
          verseReference: 'John 3:16',
          book: 'John',
          chapter: 3,
          verse: 16,
          dateAdded: testDate,
          note: 'My favorite verse',
          isFavorite: true,
          color: 0xFF0000FF,
        );

    group('constructor', () {
      test('creates with all fields', () {
        final b = createDefault();
        expect(b.verseText, 'For God so loved the world');
        expect(b.verseReference, 'John 3:16');
        expect(b.book, 'John');
        expect(b.chapter, 3);
        expect(b.verse, 16);
        expect(b.dateAdded, testDate);
        expect(b.note, 'My favorite verse');
        expect(b.isFavorite, isTrue);
        expect(b.color, 0xFF0000FF);
      });

      test('creates with minimal fields', () {
        final b = VerseBookmark(
          verseText: 'Test',
          verseReference: 'Gen 1:1',
          book: 'Genesis',
          chapter: 1,
          verse: 1,
          dateAdded: testDate,
        );
        expect(b.note, isNull);
        expect(b.isFavorite, isFalse);
        expect(b.color, isNull);
        expect(b.id, isNull);
        expect(b.remoteId, isNull);
      });
    });

    group('toJson', () {
      test('produces correct map', () {
        final b = createDefault();
        final json = b.toJson();
        expect(json['verseText'], 'For God so loved the world');
        expect(json['verseReference'], 'John 3:16');
        expect(json['book'], 'John');
        expect(json['chapter'], 3);
        expect(json['verse'], 16);
        expect(json['dateAdded'], testDate.toIso8601String());
        expect(json['note'], 'My favorite verse');
        expect(json['isFavorite'], isTrue);
      });

      test('handles null note', () {
        final b = VerseBookmark(
          verseText: 'Test',
          verseReference: 'Gen 1:1',
          book: 'Genesis',
          chapter: 1,
          verse: 1,
          dateAdded: testDate,
        );
        final json = b.toJson();
        expect(json['note'], isNull);
      });
    });

    group('fromJson', () {
      test('restores all fields', () {
        final json = {
          'localId': 1,
          'id': 42,
          'verseText': 'In the beginning',
          'verseReference': 'Gen 1:1',
          'book': 'Genesis',
          'chapter': 1,
          'verse': 1,
          'dateAdded': testDate.toIso8601String(),
          'note': 'Creation',
          'isFavorite': true,
        };
        final b = VerseBookmark.fromJson(json);
        expect(b.id, 1);
        expect(b.remoteId, 42);
        expect(b.verseText, 'In the beginning');
        expect(b.verseReference, 'Gen 1:1');
        expect(b.book, 'Genesis');
        expect(b.chapter, 1);
        expect(b.verse, 1);
        expect(b.dateAdded, testDate);
        expect(b.note, 'Creation');
        expect(b.isFavorite, isTrue);
      });

      test('handles missing optional fields', () {
        final json = {
          'verseText': 'Test',
          'verseReference': 'Gen 1:1',
          'book': 'Genesis',
          'chapter': 1,
          'verse': 1,
          'dateAdded': testDate.toIso8601String(),
        };
        final b = VerseBookmark.fromJson(json);
        expect(b.note, isNull);
        expect(b.isFavorite, isFalse);
        expect(b.id, isNull);
        expect(b.remoteId, isNull);
      });
    });

    group('copyWith', () {
      test('preserves unchanged fields', () {
        final b = createDefault();
        final copy = b.copyWith(note: 'Updated note');
        expect(copy.verseText, b.verseText);
        expect(copy.verseReference, b.verseReference);
        expect(copy.book, b.book);
        expect(copy.chapter, b.chapter);
        expect(copy.verse, b.verse);
        expect(copy.dateAdded, b.dateAdded);
        expect(copy.note, 'Updated note');
        expect(copy.isFavorite, b.isFavorite);
      });

      test('overrides specified fields', () {
        final b = createDefault();
        final copy = b.copyWith(
          verseText: 'New text',
          isFavorite: false,
          color: 0xFFFF0000,
        );
        expect(copy.verseText, 'New text');
        expect(copy.isFavorite, isFalse);
        expect(copy.color, 0xFFFF0000);
      });
    });

    group('equality', () {
      test('equal when same reference and text', () {
        final a = createDefault();
        final b = createDefault();
        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
      });

      test('not equal on different reference', () {
        final a = createDefault();
        final b = createDefault();
        final c = b.copyWith(verseReference: 'John 3:17');
        expect(a, isNot(equals(c)));
      });

      test('not equal on different verse text', () {
        final a = createDefault();
        final b = createDefault();
        final c = b.copyWith(verseText: 'Different text');
        expect(a, isNot(equals(c)));
      });
    });

    group('drift serialization', () {
      test('toColumns includes all keys', () {
        final b = createDefault();
        final cols = b.toColumns(false);
        expect(cols.containsKey('id'), isTrue);
        expect(cols.containsKey('remote_id'), isTrue);
        expect(cols.containsKey('verse_text'), isTrue);
        expect(cols.containsKey('verse_reference'), isTrue);
        expect(cols.containsKey('book'), isTrue);
        expect(cols.containsKey('chapter'), isTrue);
        expect(cols.containsKey('verse'), isTrue);
        expect(cols.containsKey('date_added'), isTrue);
        expect(cols.containsKey('note'), isTrue);
        expect(cols.containsKey('is_favorite'), isTrue);
        expect(cols.containsKey('color'), isTrue);
      });

      test('toColumns omits null optional fields with nullToAbsent true', () {
        final b = VerseBookmark(
          verseText: 'Test',
          verseReference: 'Gen 1:1',
          book: 'Genesis',
          chapter: 1,
          verse: 1,
          dateAdded: testDate,
        );
        final cols = b.toColumns(true);
        expect(cols.containsKey('note'), isFalse);
        expect(cols.containsKey('color'), isFalse);
      });

      test('toColumns includes null optional fields with nullToAbsent false', () {
        final b = VerseBookmark(
          verseText: 'Test',
          verseReference: 'Gen 1:1',
          book: 'Genesis',
          chapter: 1,
          verse: 1,
          dateAdded: testDate,
        );
        final cols = b.toColumns(false);
        expect(cols.containsKey('note'), isTrue);
        expect(cols.containsKey('color'), isTrue);
      });

      test('round-trip JSON', () {
        final original = createDefault().copyWith(id: 7, remoteId: 99);
        final json = original.toJson();
        final restored = VerseBookmark.fromJson(json);
        expect(restored.id, original.id);
        expect(restored.remoteId, original.remoteId);
        expect(restored.verseText, original.verseText);
        expect(restored.verseReference, original.verseReference);
        expect(restored.book, original.book);
        expect(restored.chapter, original.chapter);
        expect(restored.verse, original.verse);
        expect(restored.dateAdded, original.dateAdded);
        expect(restored.note, original.note);
        expect(restored.isFavorite, original.isFavorite);
        expect(restored.color, original.color);
      });
    });
  });
}
