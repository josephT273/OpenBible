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

Future<Map<String, dynamic>?> loadDailyVerseFromDatabase() async {
  // 1. Get the verse reference (book_id, chapter, verse) from amharic_daily.sqlite
  final reference = await _getDailyVerseReference();
  if (reference == null) return null;

  // 2. Get the actual verse text AND book name from the active Bible using that reference
  final verseData = await _getVerseFromActiveBible(
    reference['bookId'] as int,
    reference['chapterNum'] as int,
    reference['verseNum'] as int,
  );

  if (verseData == null || verseData['text'] == null || (verseData['text'] as String).isEmpty) return null;

  return {
    'verse': '${verseData['bookTitle']} ${reference['chapterNum']}:${reference['verseNum']}',
    'text': verseData['text'],
    'bookTitle': verseData['bookTitle'] as String,
    'chapterNum': reference['chapterNum'].toString(),
    'verseNum': reference['verseNum'].toString(),
  };
}

Future<Map<String, dynamic>?> _getDailyVerseReference() async {
  final directory = _getBibleDir();
  final dailyDbPath = p.join(directory.path, 'amharic_daily.sqlite');

  if (!await File(dailyDbPath).exists()) return null;

  sqlite3.Database? db;
  try {
    db = sqlite3.sqlite3.open(dailyDbPath);

    final countResult = db.select('SELECT COUNT(*) as count FROM verses');
    if (countResult.isEmpty) return null;

    final total = int.tryParse(countResult.first['count'].toString()) ?? 0;
    if (total <= 0) return null;

    final today = DateTime.now();
    final dayOfYear = today.difference(DateTime(today.year, 1, 1)).inDays + 1;
    final index = dayOfYear % total;

    final result = db.select(
      '''
      SELECT b.id as bookId,
             b.name as bookTitle,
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
    final bookId = int.tryParse(row['bookId'].toString()) ?? 0;
    final bookTitle = row['bookTitle'].toString();
    final chapterNum = int.tryParse(row['chapterNum'].toString()) ?? 0;
    final verseNum = int.tryParse(row['verseNum'].toString()) ?? 0;

    if (bookId == 0 || chapterNum == 0 || verseNum == 0) return null;

    return {
      'verse': '$bookTitle $chapterNum:$verseNum',
      'bookId': bookId,
      'bookTitle': bookTitle,
      'chapterNum': chapterNum,
      'verseNum': verseNum,
    };
  } catch (_) {
    return null;
  } finally {
    db?.close();
  }
}

Future<Map<String, String>?> _getVerseFromActiveBible(int bookId, int chapterNum, int verseNum) async {
  final activeDbPath = await _resolveActiveDatabasePath();
  if (activeDbPath == null) return null;

  sqlite3.Database? db;
  try {
    db = sqlite3.sqlite3.open(activeDbPath);

    final result = db.select(
      '''
      SELECT b.name as bookTitle,
             v.text as verseText
      FROM verses v
      JOIN books b ON v.book_id = b.id
      WHERE v.book_id = ? AND v.chapter = ? AND v.verse = ?
    ''',
      [bookId, chapterNum, verseNum],
    );

    if (result.isEmpty) return null;

    return {
      'bookTitle': result.first['bookTitle'].toString(),
      'text': result.first['verseText']
          .toString()
          .replaceAll(RegExp(r'\{[HG]\d+\}'), '')
          .trim(),
    };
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
  final currentVersionId = settingsBox.get('currentVersion') as String?;
  if (currentVersionId == null || currentVersionId.isEmpty) return null;

  final versions = await loadBibleVersions();
  final match = versions.where((v) => v.id == currentVersionId).toList();
  if (match.isEmpty) return null;

  final dbPath = p.join(directory.path, match.first.file);
  return await File(dbPath).exists() ? dbPath : null;
}
