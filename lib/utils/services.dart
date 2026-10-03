import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/bible_models.dart' as bible_models;
import 'package:openbible/utils/bible_loader.dart';
import 'package:openbible/utils/book_names.dart';

Future<BibleBook> loadBibleBook(int bookId, String versionId) async {
  final loader = BibleLoader();
  String dbName = versionId.endsWith('.sqlite')
      ? versionId
      : '$versionId.sqlite';

  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      loader.close();
      return BibleBook(title: '', abbv: '', chapters: []);
    }
    await loader.openBible(dbName);
  } catch (e) {
    loader.close();
    return BibleBook(title: '', abbv: '', chapters: []);
  }

  List<bible_models.Book> dbBooks = [];
  try {
    dbBooks = await loader.getBooks();
  } catch (e) {
    loader.close();
    return BibleBook(title: '', abbv: '', chapters: []);
  }

  if (dbBooks.isEmpty) {
    loader.close();
    return BibleBook(title: '', abbv: '', chapters: []);
  }

  // Find book by id (consistent across translations)
  bible_models.Book book = dbBooks.firstWhere(
    (b) => b.id == bookId,
    orElse: () => dbBooks.first,
  );

  List<BibleChapter> chapters = [];

  for (int i = 1; i <= book.totalChapter; i++) {
    final dbVerses = await loader.getVerses(book.id, i);
    List<Verse> verses = dbVerses.map((v) {
      // Map bible_models.dart Verse to bible_class.dart Verse
      return Verse(
        text: v.text,
        verse: v.verse.toString(),
        title: v.title,
      );
    }).toList();

    chapters.add(
      BibleChapter(chapter: i.toString(), title: 'Chapter $i', verses: verses),
    );
  }

  loader.close();
  return BibleBook(title: book.name, abbv: '', chapters: chapters);
}

Future<int?> getBookId(String bookName, String versionId) async {
  final books = await getBooksList(versionId);
  final direct = books[bookName]?['id'] as int?;
  if (direct != null) return direct;
  final trimmed = bookName.trim().toLowerCase();
  for (final entry in books.entries) {
    if (entry.key.trim().toLowerCase() == trimmed) {
      return entry.value['id'] as int?;
    }
  }
  return getCanonicalBookId(bookName);
}

Future<String?> getVerseText(int bookId, int chapter, int verse, {String versionId = 'KJV.sqlite'}) async {
  final loader = BibleLoader();
  String dbName = versionId.endsWith('.sqlite')
      ? versionId
      : '$versionId.sqlite';

  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      loader.close();
      return null;
    }
    await loader.openBible(dbName);
  } catch (e) {
    loader.close();
    return null;
  }

  try {
    final results = await loader.query(
      'SELECT text FROM verses WHERE book_id = ? AND chapter = ? AND verse = ? LIMIT 1',
      [bookId, chapter, verse],
    );
    loader.close();
    if (results.isEmpty) return null;
    return (results.first['text'] as String?)?.replaceAll(RegExp(r'\{[HG]\d+\}'), '').trim();
  } catch (e) {
    loader.close();
    return null;
  }
}

Future<Map<String, Map<String, dynamic>>> getBooksList(String versionId) async {
  final loader = BibleLoader();
  String dbName = versionId.endsWith('.sqlite')
      ? versionId
      : '$versionId.sqlite';

  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      loader.close();
      return {};
    }
    await loader.openBible(dbName);
  } catch (e) {
    loader.close();
    return {};
  }

  List<bible_models.Book> dbBooks = [];
  try {
    dbBooks = await loader.getBooks();
  } catch (e) {
    loader.close();
    return {};
  }

  // Returns {bookName: {id: int, chapters: List<String>}}
  final Map<String, Map<String, dynamic>> books = {};
  for (var b in dbBooks) {
    books[b.name] = {
      'id': b.id,
      'chapters': List.generate(b.totalChapter, (i) => '${i + 1}'),
    };
  }

  loader.close();
  return books;
}

Future<int> getVerseCount(int bookId, int chapter, String versionId) async {
  final loader = BibleLoader();
  String dbName = versionId.endsWith('.sqlite')
      ? versionId
      : '$versionId.sqlite';

  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      loader.close();
      return 0;
    }
    await loader.openBible(dbName);
    final results = await loader.query(
      'SELECT COUNT(*) as count FROM verses WHERE book_id = ? AND chapter = ?',
      [bookId, chapter],
    );
    loader.close();
    if (results.isEmpty) return 0;
    return (results.first['count'] as int?) ?? 0;
  } catch (_) {
    loader.close();
    return 0;
  }
}
