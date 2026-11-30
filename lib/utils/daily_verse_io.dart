import 'dart:convert';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/utils/bible_loader.dart';

Future<Map<String, dynamic>?> loadDailyVerseFromDatabase([DateTime? date]) async {
  final reference = await _getDailyVerseReference(date);
  if (reference == null) return null;

  final verseData = await _getVersesFromActiveBible(
    reference['bookId'] as int,
    reference['chapter'] as int,
    reference['verses'] as List<int>,
  );

  if (verseData == null ||
      verseData['text'] == null ||
      (verseData['text'] as String).isEmpty) {
    return null;
  }

  return {
    'verse': verseData['verse'],
    'text': verseData['text'],
    'bookTitle': verseData['bookTitle'] as String,
    'bookId': reference['bookId'] as int,
    'chapterNum': reference['chapter'].toString(),
    'verseNum': verseData['verseNum'] as String,
  };
}

Future<Map<String, dynamic>?> _getDailyVerseReference([DateTime? date]) async {
  final loader = BibleLoader();
  const dailyDbName = 'daily_verses.sqlite';

  try {
    if (!await loader.isBibleDownloaded(
      dailyDbName,
      requiredTables: const ['daily_verses'],
    )) {
      return null;
    }
    await loader.openBible(dailyDbName);

    final countResult = await loader.query(
      'SELECT COUNT(*) as count FROM daily_verses',
    );
    if (countResult.isEmpty) return null;

    final total = int.tryParse(countResult.first['count'].toString()) ?? 0;
    if (total <= 0) return null;

    final today = date ?? DateTime.now();
    final dayOfYear = today.difference(DateTime(today.year, 1, 1)).inDays + 1;
    final index = dayOfYear % total;

    final result = await loader.query(
      'SELECT book_id, name, chapter, verses FROM daily_verses LIMIT 1 OFFSET ?',
      [index],
    );

    if (result.isEmpty) return null;

    final row = result.first;
    final bookId = int.tryParse(row['book_id'].toString()) ?? 0;
    final chapter = int.tryParse(row['chapter'].toString()) ?? 0;
    final versesJson = row['verses'].toString();
    final name = row['name'].toString();

    final List<dynamic> parsed = json.decode(versesJson);
    final verses = parsed.map((e) => e as int).toList();

    if (bookId == 0 || chapter == 0 || verses.isEmpty) return null;

    return {
      'bookId': bookId,
      'bookTitle': name,
      'chapter': chapter,
      'verses': verses,
    };
  } catch (_) {
    return null;
  } finally {
    loader.close();
  }
}

Future<Map<String, dynamic>?> _getVersesFromActiveBible(
  int bookId,
  int chapter,
  List<int> verseList,
) async {
  final settings = SettingsService.instance;
  String? lastVersion = settings.getString('lastVersion') ??
      settings.getString('currentVersion');
  if (lastVersion == null || lastVersion.isEmpty) {
    lastVersion = 'KJV';
  }

  String dbName = lastVersion.endsWith('.sqlite')
      ? lastVersion
      : '$lastVersion.sqlite';
  final loader = BibleLoader();

  try {
    if (!await loader.isBibleDownloaded(dbName)) return null;
    await loader.openBible(dbName);

    final placeholders = verseList.map((_) => '?').join(',');
    final result = await loader.query(
      '''
      SELECT b.name as bookTitle,
             v.verse as verseNum,
             v.text as verseText
      FROM verses v
      JOIN books b ON v.book_id = b.id
      WHERE v.book_id = ? AND v.chapter = ? AND v.verse IN ($placeholders)
      ORDER BY v.verse ASC
      ''',
      [bookId, chapter, ...verseList],
    );

    if (result.isEmpty) return null;

    final bookTitle = result.first['bookTitle'].toString();
    final combinedText = result
        .map((r) => r['verseText']
            .toString()
            .replaceAll(RegExp(r'\{[HG]\d+\}'), '')
            .trim())
        .join(' ');

    final sortedVerses = verseList..sort();
    final refStr = _formatReference(bookTitle, chapter, sortedVerses);

    return {
      'bookTitle': bookTitle,
      'text': combinedText,
      'verse': refStr,
      'verseNum': sortedVerses.map((v) => v.toString()).join(','),
    };
  } catch (_) {
    return null;
  } finally {
    loader.close();
  }
}

String _formatReference(String book, int chapter, List<int> verses) {
  if (verses.length == 1) {
    return '$book $chapter:${verses[0]}';
  }

  final ranges = <String>[];
  int? start;
  int? prev;

  for (final v in verses) {
    if (start == null) {
      start = v;
    } else if (prev != null && v != prev + 1) {
      ranges.add(start == prev ? '$start' : '$start-$prev');
      start = v;
    }
    prev = v;
  }
  if (start != null) {
    ranges.add(prev != null && start == prev ? '$start' : '$start-$prev');
  }

  return '$book $chapter:${ranges.join(', ')}';
}
