import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:openbible/models/bible.dart';
import 'package:openbible/utils/bible_versions.dart';
import 'package:openbible/utils/services.dart';

Future<List<BibleVersion>> loadBibleVersions() async {
  final jsonString = await rootBundle.loadString(
    'assets/bible/version_manifest.json',
  );

  final Map<String, dynamic> data = json.decode(jsonString);

  final List versions = data['versions'];

  return versions.map((v) => BibleVersion.fromJson(v)).toList();
}

Future<Bible> loadFullBible(String fileName) async {
  final jsonString = await rootBundle.loadString('assets/bible/$fileName');
  final Map<String, dynamic> data = json.decode(jsonString);

  return Bible.fromJson(data);
}

Future<List<Map<String, dynamic>>> searchBible(
  String query,
  String versionId, {
  String? bookName,
}) async {
  List<Map<String, dynamic>> results = [];

  final fileName = _getFileNameForVersion(versionId);
  final jsonString = await rootBundle.loadString('assets/bible/$fileName');
  final Map<String, dynamic> data = json.decode(jsonString);

  final booksToSearch = bookName != null && data.containsKey(bookName)
      ? {bookName: data[bookName]}
      : data;

  for (var bookEntry in booksToSearch.entries) {
    String bookTitle = bookEntry.key;
    if (bookEntry.value is! Map<String, dynamic>) continue;

    var bookData = bookEntry.value as Map<String, dynamic>;

    for (var chapterEntry in bookData.entries) {
      String chapterNum = chapterEntry.key;
      if (chapterEntry.value is! Map<String, dynamic>) continue;

      var chapterData = chapterEntry.value as Map<String, dynamic>;

      for (var verseEntry in chapterData.entries) {
        String verseNum = verseEntry.key;
        String verseText = verseEntry.value.toString();

        if (verseText.toLowerCase().contains(query.toLowerCase())) {
          results.add({
            "text": verseText,
            "reference": "$bookTitle $chapterNum:$verseNum",
            "book": bookTitle,
            "chapter": int.tryParse(chapterNum) ?? 1,
            "verse": verseNum,
          });
        }
      }
    }
  }

  return results;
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
