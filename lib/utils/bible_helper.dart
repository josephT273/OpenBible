import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:openbible/utils/bible_versions.dart';

Future<List<BibleVersion>> loadBibleVersions() async {
  final directory = await getApplicationDocumentsDirectory();
  final List<BibleVersion> versions = [];

  if (!await directory.exists()) {
    return versions;
  }

  final files = directory.listSync();
  for (var file in files) {
    if (file is File && file.path.endsWith('.sqlite')) {
      final fileName = p.basename(file.path);
      if (fileName == 'db.sqlite') continue; // skip app's own database
      String id = fileName.replaceAll('.sqlite', '');
      String name = id;
      String description = '';
      String language = '';

      sqlite3.Database? db;
      try {
        db = sqlite3.sqlite3.open(file.path);
        try {
          final results = db.select('SELECT * FROM metadata LIMIT 1');
          if (results.isNotEmpty) {
            final row = results.first;
            name = row['name']?.toString() ?? name;
            id = row['shortname']?.toString() ?? id;
            description = row['description']?.toString() ?? '';
            language = row['lang']?.toString() ?? '';
          }
        } catch (_) {
          // No metadata table — still a valid Bible, use filename as id/name
        }
      } catch (e) {
        debugPrint('Error opening $fileName: $e');
        db?.close();
        continue;
      } finally {
        db?.close();
      }

      versions.add(
        BibleVersion(
          id: id,
          name: name,
          description: description,
          language: language,
          file: fileName,
          coverImage: '',
        ),
      );
    }
  }

  return versions;
}

Future<List<Map<String, dynamic>>> searchBible(
  String query,
  String versionId, {
  String? bookName,
}) async {
  List<Map<String, dynamic>> results = [];

  final directory = await getApplicationDocumentsDirectory();
  String dbName = versionId.endsWith('.sqlite')
      ? versionId
      : '$versionId.sqlite';
  final dbPath = p.join(directory.path, dbName);

  if (!await File(dbPath).exists()) {
    return results;
  }

  sqlite3.Database? db;
  try {
    db = sqlite3.sqlite3.open(dbPath);

    String sql = '''
      SELECT b.name as bookTitle, v.chapter as chapterNum, v.verse as verseNum, v.text as verseText
      FROM verses v
      JOIN books b ON v.book_id = b.id
      WHERE v.text LIKE ?
    ''';

    List<Object?> params = ['%$query%'];

    if (bookName != null && bookName.isNotEmpty) {
      sql += ' AND b.name = ?';
      params.add(bookName);
    }

    final resultSet = db.select(sql, params);

    for (final row in resultSet) {
      final bookTitle = row['bookTitle'].toString();
      final chapterNum = row['chapterNum'];
      final verseNum = row['verseNum'].toString();
      final verseText = row['verseText'].toString().replaceAll(
        RegExp(r'\{[HG]\d+\}'),
        '',
      );

      results.add({
        "text": verseText,
        "reference": "$bookTitle $chapterNum:$verseNum",
        "book": bookTitle,
        "chapter": chapterNum is int
            ? chapterNum
            : int.tryParse(chapterNum.toString()) ?? 1,
        "verse": verseNum,
      });
    }
  } catch (e) {
    debugPrint('Error searching bible $dbName: $e');
  } finally {
    db?.close();
  }

  return results;
}
