import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:openbible/utils/bible_class.dart';

Future<BibleBook> loadBibleBook(String bookKey, String versionId) async {
  String fileName = _getFileNameForVersion(versionId);
  String jsonString = await rootBundle.loadString('assets/bible/$fileName');
  final Map<String, dynamic> data = jsonDecode(jsonString);

  String actualBookKey = bookKey;
  if (!data.containsKey(bookKey)) {
    // Try to find the first available book if the requested one doesn't exist
    String? firstBook;
    for (var key in data.keys) {
      if (data[key] is Map<String, dynamic>) {
        firstBook = key;
        break;
      }
    }
    if (firstBook != null) {
      actualBookKey = firstBook;
    } else {
      throw Exception('No books found in version: $versionId');
    }
  }

  final Map<String, dynamic> bookData =
      data[actualBookKey] as Map<String, dynamic>;

  List<BibleChapter> chapters = [];
  int chapterIndex = 1;

  while (bookData.containsKey(chapterIndex.toString())) {
    final chapterData =
        bookData[chapterIndex.toString()] as Map<String, dynamic>;
    List<Verse> verses = [];

    var sortedKeys = chapterData.keys.toList()
      ..sort((a, b) {
        int aNum = _parseVerseKey(a);
        int bNum = _parseVerseKey(b);
        return aNum.compareTo(bNum);
      });

    for (var key in sortedKeys) {
      verses.add(Verse.fromJson(chapterData[key], verseNum: key.toString()));
    }

    chapters.add(
      BibleChapter(
        chapter: chapterIndex.toString(),
        title: 'Chapter $chapterIndex',
        verses: verses,
      ),
    );
    chapterIndex++;
  }

  return BibleBook(title: actualBookKey, abbv: '', chapters: chapters);
}

Future<Map<String, List<String>>> getBooksList(String versionId) async {
  String fileName = _getFileNameForVersion(versionId);
  String jsonString = await rootBundle.loadString('assets/bible/$fileName');
  final Map<String, dynamic> data = jsonDecode(jsonString);

  Map<String, List<String>> books = {};

  for (var entry in data.entries) {
    String bookName = entry.key;
    if (entry.value is Map<String, dynamic>) {
      List<String> chapters = [];
      var bookData = entry.value as Map<String, dynamic>;
      int i = 1;
      while (bookData.containsKey(i.toString())) {
        chapters.add(i.toString());
        i++;
      }
      books[bookName] = chapters;
    }
  }

  return books;
}

String _getFileNameForVersion(String versionId) {
  switch (versionId.toUpperCase()) {
    case 'KJV':
      return 'kjv.json';
    case 'AMH':
      return 'amh.json';
    case 'NASV':
      return 'nasv.json';
    case 'NIV':
      return 'niv.json';
    case 'ORO':
      return 'oro.json';
    case 'TIG':
      return 'tig.json';
    default:
      return 'kjv.json';
  }
}

int _parseVerseKey(String key) {
  if (key.contains('-')) {
    final parts = key.split('-');
    if (parts.length == 2) {
      final secondNum = int.tryParse(parts[1]) ?? 0;
      return secondNum;
    }
  }
  final match = RegExp(r'^\d+').firstMatch(key);
  if (match != null) {
    return int.tryParse(match.group(0)!) ?? 0;
  }
  return 0;
}
