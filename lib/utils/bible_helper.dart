import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:openbible/models/bible.dart';
import 'package:openbible/utils/bible_versions.dart';

Future<List<BibleVersion>> loadBibleVersions() async {
  final jsonString = await rootBundle.loadString(
    'assets/version_manifest.json',
  );

  final Map<String, dynamic> data = json.decode(jsonString);

  final List versions = data['versions'];

  return versions.map((v) => BibleVersion.fromJson(v)).toList();
}

Future<Bible> loadFullBible(String fileName) async {
  final jsonString = await rootBundle.loadString('assets/bibles/$fileName');
  final Map<String, dynamic> data = json.decode(jsonString);

  return Bible.fromJson(data);
}

Future<List<Map<String, String>>> searchBible(
  String query,
  String versionId,
) async {
  List<Map<String, String>> results = [];

  final versions = await loadBibleVersions();

  final version = versions.firstWhere((v) => v.id == versionId);

  final bible = await loadFullBible(version.file);

  for (final book in bible.books) {
    for (final chapter in book.chapters) {
      for (final verse in chapter.verses) {
        if (verse.text.toLowerCase().contains(query.toLowerCase())) {
          results.add({
            "text": verse.text,
            "reference": "${book.title} ${chapter.chapter}:${verse.verse}",
          });
        }
      }
    }
  }

  return results;
}
