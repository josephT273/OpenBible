import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:openbible/utils/bible_helper.dart';

Directory _getBibleDir() {
  final home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '.';
  return Directory(p.join(home, '.openbible'));
}

Future<Map<String, String>?> loadDailyVerseFromDatabase() async {
  final dbPath = await _resolveActiveDatabasePath();
  if (dbPath == null) return null;

  sqlite3.Database? db;
  try {
    db = sqlite3.sqlite3.open(dbPath);

    final countResult = db.select('SELECT COUNT(*) as count FROM verses');
    if (countResult.isEmpty) return null;

    final total =
        int.tryParse(countResult.first['count'].toString()) ?? 0;
    if (total <= 0) return null;

    final today = DateTime.now();
    final dayOfYear =
        today.difference(DateTime(today.year, 1, 1)).inDays + 1;
    final index = dayOfYear % total;

    final result = db.select(
      '''
      SELECT b.name as bookTitle,
             v.chapter as chapterNum,
             v.verse as verseNum,
             v.text as verseText
      FROM verses v
      JOIN books b ON v.book_id = b.id
      LIMIT 1 OFFSET ?
    ''',
      [index],
    );

    if (result.isEmpty) return null;

    final row = result.first;
    final bookTitle = row['bookTitle'].toString();
    final chapterNum = row['chapterNum'].toString();
    final verseNum = row['verseNum'].toString();
    final verseText = row['verseText']
        .toString()
        .replaceAll(RegExp(r'\{[HG]\d+\}'), '')
        .trim();

    if (verseText.isEmpty) return null;

    return {'verse': '$bookTitle $chapterNum:$verseNum', 'text': verseText};
  } catch (_) {
    return null;
  } finally {
    db?.close();
  }
}

Future<String?> _resolveActiveDatabasePath() async {
  final directory = _getBibleDir();
  if (!await directory.exists()) return null;

  final settingsBox = await Hive.openBox('settings');
  final lastVersion = settingsBox.get('lastVersion') as String?;
  if (lastVersion != null && lastVersion.isNotEmpty) {
    final dbName =
        lastVersion.endsWith('.sqlite') ? lastVersion : '$lastVersion.sqlite';
    final dbPath = p.join(directory.path, dbName);
    if (await File(dbPath).exists()) return dbPath;
  }

  final currentVersionId = settingsBox.get('currentVersion') as String?;
  if (currentVersionId != null && currentVersionId.isNotEmpty) {
    final versions = await loadBibleVersions();
    final match = versions.where((v) => v.id == currentVersionId).toList();
    if (match.isNotEmpty) {
      final dbPath = p.join(directory.path, match.first.file);
      if (await File(dbPath).exists()) return dbPath;
    }
  }

  final files = directory.listSync();
  for (final file in files) {
    if (file is File && file.path.endsWith('.sqlite')) {
      return file.path;
    }
  }

  return null;
}
