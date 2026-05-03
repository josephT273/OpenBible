import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:openbible/utils/bible_versions.dart';

Directory _getBibleDir() {
  if (Platform.isAndroid || Platform.isIOS) {
    // Use app documents directory for mobile
    // This will be handled by the repository
    return Directory(p.join('.', 'bible'));
  }
  // Use .openbible for desktop
  final home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '.';
  return Directory(p.join(home, '.openbible'));
}

Future<List<BibleVersion>> loadBibleVersions() async {
  final directory = _getBibleDir();
  final List<BibleVersion> versions = [];

  if (!await directory.exists()) return versions;

  final files = directory.listSync();
  for (var file in files) {
    if (file is File && file.path.endsWith('.sqlite')) {
      final fileName = p.basename(file.path);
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
        } catch (_) {}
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

  final dir = _getBibleDir();
  String dbName = versionId.endsWith('.sqlite')
      ? versionId
      : '$versionId.sqlite';
  final dbPath = p.join(dir.path, dbName);

  if (!await File(dbPath).exists()) return results;

  // Split query into words; also include the full phrase if multi-word
  final words = query
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return results;

  sqlite3.Database? db;
  try {
    db = sqlite3.sqlite3.open(dbPath);

    // Build AND condition: every word must appear in the verse
    final conditions = words.map((_) => 'v.text LIKE ?').join(' AND ');
    final params = <Object?>[...words.map((w) => '%$w%')];

    String sql =
        '''
      SELECT b.name as bookTitle, b.id as bookId,
             v.chapter as chapterNum, v.verse as verseNum, v.text as verseText
      FROM verses v
      JOIN books b ON v.book_id = b.id
      WHERE $conditions
    ''';

    if (bookName != null && bookName.isNotEmpty) {
      sql += ' AND b.name = ?';
      params.add(bookName);
    }

    final resultSet = db.select(sql, params);
    final seen = <String>{};

    for (final row in resultSet) {
      final bookTitle = row['bookTitle'].toString();
      final chapterNum = row['chapterNum'];
      final verseNum = row['verseNum'].toString();
      final key = '$bookTitle-$chapterNum-$verseNum';
      if (seen.contains(key)) continue;
      seen.add(key);

      final verseText = row['verseText'].toString().replaceAll(
        RegExp(r'\{[HG]\d+\}'),
        '',
      );

      results.add({
        "text": verseText,
        "reference": "$bookTitle $chapterNum:$verseNum",
        "book": bookTitle,
        "bookId": row['bookId'],
        "chapter": chapterNum is int
            ? chapterNum
            : int.tryParse(chapterNum.toString()) ?? 1,
        "verse": verseNum,
        "queryWords": words,
      });
    }
  } catch (e) {
    debugPrint('Error searching bible $dbName: $e');
  } finally {
    db?.close();
  }

  return results;
}
