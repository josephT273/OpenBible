import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/utils/bible_models.dart';

void main() {
  group('Book', () {
    test('constructor creates with all fields', () {
      final book = Book(id: 1, name: 'Genesis', totalChapter: 50);
      expect(book.id, 1);
      expect(book.name, 'Genesis');
      expect(book.totalChapter, 50);
    });

    test('fromMap parses valid map', () {
      final map = {'id': 1, 'name': 'Exodus', 'total_chapter': 40};
      final book = Book.fromMap(map);
      expect(book.id, 1);
      expect(book.name, 'Exodus');
      expect(book.totalChapter, 40);
    });

    test('fromMap handles integer total_chapter', () {
      final map = {'id': 2, 'name': 'Leviticus', 'total_chapter': 27};
      final book = Book.fromMap(map);
      expect(book.totalChapter, 27);
    });
  });

  group('Verse', () {
    test('constructor creates with all fields including title', () {
      final verse = Verse(
        id: 1,
        bookId: 1,
        chapter: 1,
        verse: 1,
        text: 'In the beginning God created the heavens and the earth.',
        title: 'Creation',
      );
      expect(verse.id, 1);
      expect(verse.bookId, 1);
      expect(verse.chapter, 1);
      expect(verse.verse, 1);
      expect(verse.text, 'In the beginning God created the heavens and the earth.');
      expect(verse.title, 'Creation');
    });

    test('constructor creates without title', () {
      final verse = Verse(
        id: 2,
        bookId: 1,
        chapter: 1,
        verse: 2,
        text: 'And the earth was without form and void.',
      );
      expect(verse.title, isNull);
    });

    test('fromMap parses valid map with title', () {
      final map = {
        'id': 1,
        'book_id': 1,
        'chapter': 1,
        'verse': 1,
        'text': 'In the beginning...',
        'title': 'The Beginning',
      };
      final verse = Verse.fromMap(map);
      expect(verse.id, 1);
      expect(verse.bookId, 1);
      expect(verse.chapter, 1);
      expect(verse.verse, 1);
      expect(verse.text, 'In the beginning...');
      expect(verse.title, 'The Beginning');
    });

    test('fromMap parses valid map without title', () {
      final map = {
        'id': 2,
        'book_id': 1,
        'chapter': 1,
        'verse': 2,
        'text': 'And the earth was without form and void.',
      };
      final verse = Verse.fromMap(map);
      expect(verse.title, isNull);
    });
  });
}
