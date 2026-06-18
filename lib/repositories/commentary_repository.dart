import 'package:openbible/models/commentary.dart';
import 'package:openbible/services/resource_service.dart';

class CommentaryRepository {
  final ResourceService _res = ResourceService();

  static const _db = 'catena_commentaries.sqlite';

  Future<int?> getVerseId(int bookId, int chapter, int verse) async {
    final results = await _res.query(
      _db,
      'SELECT id FROM verses WHERE book_id = ? AND chapter = ? AND verse = ?',
      [bookId, chapter, verse],
    );
    if (results.isEmpty) return null;
    return (results.first['id'] as num).toInt();
  }

  Future<List<CommentaryEntry>> getForVerse(
    int bookId,
    int chapter,
    int verse,
  ) async {
    final results = await _res.query(
      _db,
      '''SELECT c.verse_id, c.father_id, c.source, c.commentary_text,
                f.name as father_name, f.code as father_code, f.date as father_date
         FROM commentaries c
         JOIN fathers f ON c.father_id = f.id
         JOIN verses v ON c.verse_id = v.id
         WHERE v.book_id = ? AND v.chapter = ? AND v.verse = ?
         ORDER BY f.name''',
      [bookId, chapter, verse],
    );
    return results.map((r) => CommentaryEntry.fromMap(r)).toList();
  }

  Future<List<CommentaryEntry>> search(String query) async {
    final pattern = '%$query%';
    final results = await _res.query(
      _db,
      '''SELECT c.verse_id, c.father_id, c.source, c.commentary_text,
                f.name as father_name, f.code as father_code, f.date as father_date
         FROM commentaries c
         JOIN fathers f ON c.father_id = f.id
         WHERE c.commentary_text LIKE ?
         LIMIT 100''',
      [pattern],
    );
    return results.map((r) => CommentaryEntry.fromMap(r)).toList();
  }

  Future<List<Father>> getAllFathers() async {
    final results = await _res.query(
      _db,
      'SELECT * FROM fathers ORDER BY name',
    );
    return results.map((r) => Father.fromMap(r)).toList();
  }

  Future<List<CommentaryEntry>> getByFather(int fatherId) async {
    final results = await _res.query(
      _db,
      '''SELECT c.verse_id, c.father_id, c.source, c.commentary_text,
                f.name as father_name, f.code as father_code, f.date as father_date
         FROM commentaries c
         JOIN fathers f ON c.father_id = f.id
         WHERE c.father_id = ?
         LIMIT 200''',
      [fatherId],
    );
    return results.map((r) => CommentaryEntry.fromMap(r)).toList();
  }
}
