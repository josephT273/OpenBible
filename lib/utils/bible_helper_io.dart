import 'package:flutter/widgets.dart';
import 'package:openbible/utils/bible_loader.dart';
import 'package:openbible/utils/bible_versions.dart';

Future<List<BibleVersion>> loadBibleVersions() async {
  final loader = BibleLoader();
  final versions = await loader.getDownloadedBibles();
  loader.close();
  return versions;
}

Future<List<Map<String, dynamic>>> searchBible(
  String query,
  String versionId, {
  String? bookName,
  Set<int>? bookIds,
}) async {
  List<Map<String, dynamic>> results = [];

  String dbName = versionId.endsWith('.sqlite') ? versionId : '$versionId.sqlite';
  final loader = BibleLoader();

  try {
    if (!await loader.isBibleDownloaded(dbName)) return results;
    await loader.openBible(dbName);

    // Split query into words; also include the full phrase if multi-word
    final words = query
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return results;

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

    if (bookIds != null && bookIds.isNotEmpty) {
      final placeholders = bookIds.map((_) => '?').join(',');
      sql += ' AND b.id IN ($placeholders)';
      params.addAll(bookIds);
    } else if (bookName != null && bookName.isNotEmpty) {
      sql += ' AND b.name = ?';
      params.add(bookName);
    }

    final resultSet = await loader.query(sql, params);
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
    loader.close();
  }

  return results;
}

Future<Map<String, int>> countBibleWordOccurrences(
  List<String> words,
  String versionId, {
  String? fullQuery,
  String? bookName,
  Set<int>? bookIds,
}) async {
  final Map<String, int> counts = {};
  final cleanWords = words
      .map((w) => w.trim())
      .where((w) => w.isNotEmpty)
      .toSet()
      .toList();
  if (cleanWords.isEmpty) return counts;

  final String dbName =
      versionId.endsWith('.sqlite') ? versionId : '$versionId.sqlite';
  final loader = BibleLoader();

  try {
    if (!await loader.isBibleDownloaded(dbName)) return counts;
    await loader.openBible(dbName);

    final selectClauses = <String>[];
    final params = <Object?>[];

    final bool hasFullQuery = fullQuery != null &&
        cleanWords.length > 1 &&
        fullQuery.trim().isNotEmpty;

    if (hasFullQuery) {
      final andClause = cleanWords.map((_) => 'v.text LIKE ?').join(' AND ');
      selectClauses.add(
        'COALESCE(SUM(CASE WHEN $andClause THEN 1 ELSE 0 END), 0) AS count_full',
      );
      for (final w in cleanWords) {
        params.add('%$w%');
      }
    }

    for (int i = 0; i < cleanWords.length; i++) {
      selectClauses.add(
        'COALESCE(SUM(CASE WHEN v.text LIKE ? THEN 1 ELSE 0 END), 0) AS count_$i',
      );
      params.add('%${cleanWords[i]}%');
    }

    String sql = 'SELECT ${selectClauses.join(', ')} FROM verses v';

    if (bookIds != null && bookIds.isNotEmpty) {
      final placeholders = bookIds.map((_) => '?').join(',');
      sql +=
          ' JOIN books b ON v.book_id = b.id WHERE b.id IN ($placeholders)';
      params.addAll(bookIds);
    } else if (bookName != null && bookName.isNotEmpty) {
      sql += ' JOIN books b ON v.book_id = b.id WHERE b.name = ?';
      params.add(bookName);
    }

    final resultSet = await loader.query(sql, params);
    if (resultSet.isNotEmpty) {
      final row = resultSet.first;
      if (hasFullQuery) {
        counts[fullQuery.trim()] =
            (row['count_full'] as num?)?.toInt() ?? 0;
      }
      for (int i = 0; i < cleanWords.length; i++) {
        counts[cleanWords[i]] =
            (row['count_$i'] as num?)?.toInt() ?? 0;
      }
    }
  } catch (e) {
    debugPrint('Error counting bible word occurrences $dbName: $e');
  } finally {
    loader.close();
  }

  return counts;
}
