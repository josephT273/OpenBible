import 'dart:collection';

import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/bible_loader.dart';
import 'package:openbible/utils/bible_models.dart' as bible_models;
import 'package:openbible/utils/book_names.dart';

const int _maxCachedBooks = 12;
const int _maxCachedChapters = 30;
const int _maxCachedBooksLists = 8;

final LinkedHashMap<String, BibleBook> _bookCache = LinkedHashMap();
final LinkedHashMap<String, BibleChapter> _chapterCache = LinkedHashMap();
final LinkedHashMap<String, Map<String, Map<String, dynamic>>> _booksListCache =
    LinkedHashMap();

final Map<String, Future<BibleBook>> _inFlightBooks = {};
final Map<String, Future<BibleChapter?>> _inFlightChapters = {};
final Map<String, Future<Map<String, Map<String, dynamic>>>>
_inFlightBooksLists = {};

String _normalizeDbName(String versionId) =>
    versionId.endsWith('.sqlite') ? versionId : '$versionId.sqlite';

void _putLru<K, V>(LinkedHashMap<K, V> cache, K key, V value, int maxSize) {
  cache.remove(key);
  cache[key] = value;
  while (cache.length > maxSize) {
    cache.remove(cache.keys.first);
  }
}

V? _getLru<K, V>(LinkedHashMap<K, V> cache, K key) {
  final value = cache.remove(key);
  if (value != null) {
    cache[key] = value;
  }
  return value;
}

/// Clears in-memory Bible caches (e.g. after deleting or updating a translation).
void clearBibleCaches() {
  _bookCache.clear();
  _chapterCache.clear();
  _booksListCache.clear();
}

Future<BibleBook> loadBibleBook(int bookId, String versionId) {
  final dbName = _normalizeDbName(versionId);
  final key = '$dbName:$bookId';

  final cached = _getLru(_bookCache, key);
  if (cached != null) return Future.value(cached);

  return _inFlightBooks.putIfAbsent(key, () async {
    try {
      final book = await _fetchBibleBook(bookId, dbName);
      if (book.chapters.isNotEmpty) {
        _putLru(_bookCache, key, book, _maxCachedBooks);
      }
      return book;
    } finally {
      _inFlightBooks.remove(key);
    }
  });
}

Future<BibleBook> _fetchBibleBook(int bookId, String dbName) async {
  final loader = BibleLoader();
  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      return BibleBook(title: '', abbv: '', chapters: []);
    }
    await loader.openBible(dbName);

    final dbBooks = await loader.getBooks();
    if (dbBooks.isEmpty) {
      return BibleBook(title: '', abbv: '', chapters: []);
    }

    final book = dbBooks.firstWhere(
      (b) => b.id == bookId,
      orElse: () => dbBooks.first,
    );

    // Fetch all verses for the book in one query instead of N per-chapter queries.
    final rows = await loader.query(
      'SELECT * FROM verses WHERE book_id = ? ORDER BY chapter ASC, verse ASC',
      [book.id],
    );

    final Map<int, List<Verse>> versesByChapter = {};
    for (final row in rows) {
      final v = bible_models.Verse.fromMap(row);
      versesByChapter
          .putIfAbsent(v.chapter, () => [])
          .add(Verse(text: v.text, verse: v.verse.toString(), title: v.title));
    }

    final chapters = List<BibleChapter>.generate(book.totalChapter, (idx) {
      final chapterNum = idx + 1;
      return BibleChapter(
        chapter: chapterNum.toString(),
        title: 'Chapter $chapterNum',
        verses: versesByChapter[chapterNum] ?? const [],
      );
    });

    return BibleBook(title: book.name, abbv: '', chapters: chapters);
  } catch (_) {
    return BibleBook(title: '', abbv: '', chapters: []);
  } finally {
    loader.close();
  }
}

/// Loads a single chapter without reading the entire book from SQLite.
Future<BibleChapter?> loadBibleChapter(
  int bookId,
  int chapter,
  String versionId,
) {
  final dbName = _normalizeDbName(versionId);
  final chapterKey = '$dbName:$bookId:$chapter';

  final cachedChapter = _getLru(_chapterCache, chapterKey);
  if (cachedChapter != null) return Future.value(cachedChapter);

  final cachedBook = _getLru(_bookCache, '$dbName:$bookId');
  if (cachedBook != null &&
      chapter >= 1 &&
      chapter <= cachedBook.chapters.length) {
    return Future.value(cachedBook.chapters[chapter - 1]);
  }

  return _inFlightChapters.putIfAbsent(chapterKey, () async {
    try {
      final result = await _fetchBibleChapter(bookId, chapter, dbName);
      if (result != null) {
        _putLru(_chapterCache, chapterKey, result, _maxCachedChapters);
      }
      return result;
    } finally {
      _inFlightChapters.remove(chapterKey);
    }
  });
}

Future<BibleChapter?> _fetchBibleChapter(
  int bookId,
  int chapter,
  String dbName,
) async {
  final loader = BibleLoader();
  try {
    if (!await loader.isBibleDownloaded(dbName)) return null;
    await loader.openBible(dbName);
    final dbVerses = await loader.getVerses(bookId, chapter);
    if (dbVerses.isEmpty) return null;

    final verses = dbVerses
        .map(
          (v) => Verse(text: v.text, verse: v.verse.toString(), title: v.title),
        )
        .toList();

    return BibleChapter(
      chapter: chapter.toString(),
      title: 'Chapter $chapter',
      verses: verses,
    );
  } catch (_) {
    return null;
  } finally {
    loader.close();
  }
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

Future<String?> getVerseText(
  int bookId,
  int chapter,
  int verse, {
  String versionId = 'KJV.sqlite',
}) async {
  final loader = BibleLoader();
  final dbName = _normalizeDbName(versionId);

  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      return null;
    }
    await loader.openBible(dbName);
    final results = await loader.query(
      'SELECT text FROM verses WHERE book_id = ? AND chapter = ? AND verse = ? LIMIT 1',
      [bookId, chapter, verse],
    );
    if (results.isEmpty) return null;
    return (results.first['text'] as String?)
        ?.replaceAll(RegExp(r'\{[HG]\d+\}'), '')
        .trim();
  } catch (_) {
    return null;
  } finally {
    loader.close();
  }
}

Future<Map<String, Map<String, dynamic>>> getBooksList(String versionId) {
  final dbName = _normalizeDbName(versionId);
  final cached = _getLru(_booksListCache, dbName);
  if (cached != null) return Future.value(cached);

  return _inFlightBooksLists.putIfAbsent(dbName, () async {
    try {
      final result = await _fetchBooksList(dbName);
      if (result.isNotEmpty) {
        _putLru(_booksListCache, dbName, result, _maxCachedBooksLists);
      }
      return result;
    } finally {
      _inFlightBooksLists.remove(dbName);
    }
  });
}

Future<Map<String, Map<String, dynamic>>> _fetchBooksList(String dbName) async {
  final loader = BibleLoader();
  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      return {};
    }
    await loader.openBible(dbName);
    final dbBooks = await loader.getBooks();

    // Returns {bookName: {id: int, chapters: List<String>}}
    final Map<String, Map<String, dynamic>> books = {};
    for (final b in dbBooks) {
      books[b.name] = {
        'id': b.id,
        'chapters': List.generate(b.totalChapter, (i) => '${i + 1}'),
      };
    }
    return books;
  } catch (_) {
    return {};
  } finally {
    loader.close();
  }
}

Future<int> getVerseCount(int bookId, int chapter, String versionId) async {
  final loader = BibleLoader();
  final dbName = _normalizeDbName(versionId);

  try {
    if (!await loader.isBibleDownloaded(dbName)) {
      return 0;
    }
    await loader.openBible(dbName);
    final results = await loader.query(
      'SELECT COUNT(*) as count FROM verses WHERE book_id = ? AND chapter = ?',
      [bookId, chapter],
    );
    if (results.isEmpty) return 0;
    return (results.first['count'] as int?) ?? 0;
  } catch (_) {
    return 0;
  } finally {
    loader.close();
  }
}
