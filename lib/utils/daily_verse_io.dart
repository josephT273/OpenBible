import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/utils/bible_loader.dart';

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

  if (verseData == null ||
      verseData['text'] == null ||
      (verseData['text'] as String).isEmpty) {
    return null;
  }

  return {
    'verse':
        '${verseData['bookTitle']} ${reference['chapterNum']}:${reference['verseNum']}',
    'text': verseData['text'],
    'bookTitle': verseData['bookTitle'] as String,
    'chapterNum': reference['chapterNum'].toString(),
    'verseNum': reference['verseNum'].toString(),
  };
}

Future<Map<String, dynamic>?> _getDailyVerseReference() async {
  final loader = BibleLoader();
  final dailyDbName = 'amharic_daily.sqlite';

  try {
    if (!await loader.isBibleDownloaded(dailyDbName)) return null;
    await loader.openBible(dailyDbName);

    final countResult = await loader.query(
      'SELECT COUNT(*) as count FROM verses',
    );
    if (countResult.isEmpty) return null;

    final total = int.tryParse(countResult.first['count'].toString()) ?? 0;
    if (total <= 0) return null;

    final today = DateTime.now();
    final dayOfYear = today.difference(DateTime(today.year, 1, 1)).inDays + 1;
    final index = dayOfYear % total;

    final result = await loader.query(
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
    loader.close();
  }
}

Future<Map<String, String>?> _getVerseFromActiveBible(
  int bookId,
  int chapterNum,
  int verseNum,
) async {
  final settingsBox = await Hive.openBox('settings');
  final lastVersion = settingsBox.get('lastVersion') as String?;
  if (lastVersion == null || lastVersion.isEmpty) return null;

  String dbName = lastVersion.endsWith('.sqlite')
      ? lastVersion
      : '$lastVersion.sqlite';
  final loader = BibleLoader();

  try {
    if (!await loader.isBibleDownloaded(dbName)) return null;
    await loader.openBible(dbName);

    final result = await loader.query(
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
    loader.close();
  }
}
