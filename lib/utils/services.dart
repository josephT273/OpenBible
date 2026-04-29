import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/pages/bible_manager_screen.dart' as bm;

Future<BibleBook> loadBibleBook(String bookKey, String versionId) async {
  final repo = bm.BibleRepository();
  String dbName = versionId.endsWith('.sqlite') ? versionId : '$versionId.sqlite';
  
  try {
    if (!await repo.isBibleDownloaded(dbName)) {
      repo.close();
      return BibleBook(title: '', abbv: '', chapters: []);
    }
    await repo.downloadAndOpenBible(dbName);
  } catch (e) {
    repo.close();
    return BibleBook(title: '', abbv: '', chapters: []);
  }
  
  List<bm.Book> dbBooks = [];
  try {
    dbBooks = await repo.getBooks();
  } catch (e) {
    repo.close();
    return BibleBook(title: '', abbv: '', chapters: []);
  }

  if (dbBooks.isEmpty) {
    repo.close();
    return BibleBook(title: '', abbv: '', chapters: []);
  }
  
  // Find book by name matching bookKey (or fallback to first)
  bm.Book book = dbBooks.firstWhere((b) => b.name == bookKey, orElse: () => dbBooks.first);

  List<BibleChapter> chapters = [];
  
  for (int i = 1; i <= book.totalChapter; i++) {
    final dbVerses = await repo.getVerses(book.id, i);
    List<Verse> verses = dbVerses.map((v) => Verse(
      text: v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
      verse: v.verse.toString(),
      title: v.title,
    )).toList();

    chapters.add(BibleChapter(
      chapter: i.toString(),
      title: 'Chapter $i',
      verses: verses,
    ));
  }
  
  repo.close();
  return BibleBook(title: book.name, abbv: '', chapters: chapters);
}

Future<Map<String, List<String>>> getBooksList(String versionId) async {
  final repo = bm.BibleRepository();
  String dbName = versionId.endsWith('.sqlite') ? versionId : '$versionId.sqlite';
  
  try {
    if (!await repo.isBibleDownloaded(dbName)) {
      repo.close();
      return {};
    }
    await repo.downloadAndOpenBible(dbName);
  } catch (e) {
    repo.close();
    return {};
  }
  
  List<bm.Book> dbBooks = [];
  try {
    dbBooks = await repo.getBooks();
  } catch (e) {
    repo.close();
    return {};
  }
  
  Map<String, List<String>> books = {};
  for (var b in dbBooks) {
    List<String> chapters = [];
    for (int i = 1; i <= b.totalChapter; i++) {
      chapters.add(i.toString());
    }
    books[b.name] = chapters;
  }
  
  repo.close();
  return books;
}

