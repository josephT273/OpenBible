import 'package:openbible/models/strongs.dart';
import 'package:openbible/services/resource_service.dart';

class StrongRepository {
  final ResourceService _res = ResourceService();

  static const _db = 'strongs.sqlite';

  Future<StrongsEntry?> getById(String strongsId) async {
    final results = await _res.query(
      _db,
      'SELECT * FROM strongs_dictionary WHERE id = ?',
      [strongsId],
    );
    if (results.isEmpty) return null;
    return StrongsEntry.fromMap(results.first);
  }

  Future<List<StrongsEntry>> search(String query) async {
    final pattern = '%$query%';
    final results = await _res.query(
      _db,
      '''SELECT * FROM strongs_dictionary
         WHERE id LIKE ? OR lemma LIKE ? OR xlit LIKE ? OR strongs_def LIKE ? OR kjv_def LIKE ?
         LIMIT 100''',
      [pattern, pattern, pattern, pattern, pattern],
    );
    return results.map((r) => StrongsEntry.fromMap(r)).toList();
  }

  Future<Map<int, List<String>>> getMappingsForChapter(
    int bookId,
    int chapter,
  ) async {
    final results = await _res.query(
      _db,
      '''SELECT verse, word_index, strongs_id
         FROM strongs_mapping
         WHERE book_id = ? AND chapter = ?
         ORDER BY verse, word_index''',
      [bookId, chapter],
    );
    final map = <int, List<String>>{};
    for (final r in results) {
      final v = (r['verse'] as num).toInt();
      final sid = r['strongs_id'] as String;
      map.putIfAbsent(v, () => []).add(sid);
    }
    return map;
  }

  Future<List<StrongsMapping>> getMappingsForVerse(
    int bookId,
    int chapter,
    int verse,
  ) async {
    final ref = '$bookId:$chapter:$verse';
    final results = await _res.query(
      _db,
      '''SELECT sm.*, sd.lemma, sd.xlit, sd.strongs_def
         FROM strongs_mapping sm
         JOIN strongs_dictionary sd ON sm.strongs_id = sd.id
         WHERE sm.reference = ?
         ORDER BY sm.word_index''',
      [ref],
    );
    return results.map((r) => StrongsMapping.fromMap(r)).toList();
  }

  Future<List<StrongsOccurrence>> getOccurrences(String strongsId) async {
    final results = await _res.query(
      _db,
      'SELECT reference, word_index FROM strongs_mapping WHERE strongs_id = ? LIMIT 500',
      [strongsId],
    );
    return results.map((r) => StrongsOccurrence.fromMap(r)).toList();
  }

  Future<int> getOccurrenceCount(String strongsId) async {
    final results = await _res.query(
      _db,
      'SELECT COUNT(*) as cnt FROM strongs_mapping WHERE strongs_id = ?',
      [strongsId],
    );
    if (results.isEmpty) return 0;
    return (results.first['cnt'] as num).toInt();
  }

  Future<List<StrongsEntry>> getRelatedByStrongsDef(String keyword) async {
    final pattern = '%$keyword%';
    final results = await _res.query(
      _db,
      '''SELECT * FROM strongs_dictionary
         WHERE strongs_def LIKE ? OR kjv_def LIKE ?
         LIMIT 50''',
      [pattern, pattern],
    );
    return results.map((r) => StrongsEntry.fromMap(r)).toList();
  }
}
