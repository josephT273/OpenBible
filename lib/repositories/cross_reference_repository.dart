import 'package:openbible/models/cross_reference.dart';
import 'package:openbible/services/resource_service.dart';
import 'package:openbible/utils/services.dart';

class CrossReferenceRepository {
  final ResourceService _res = ResourceService();

  static const _db = 'cross_references.sqlite';

  Future<CrossReference?> getForVerse(
    int bookId,
    int chapter,
    int verse,
  ) async {
    final results = await _res.query(
      _db,
      '''SELECT target_book_id, target_chapter, target_verse, target_verse_end
         FROM cross_reference_targets
         WHERE source_book_id = ? AND source_chapter = ? AND source_verse = ?
         ORDER BY target_book_id, target_chapter, target_verse''',
      [bookId, chapter, verse],
    );
    if (results.isEmpty) return null;
    final targets = <ParsedReference>[];
    for (final r in results) {
      final ref = ParsedReference(
        bookId: (r['target_book_id'] as num).toInt(),
        chapter: (r['target_chapter'] as num).toInt(),
        verse: (r['target_verse'] as num).toInt(),
        verseEnd: r['target_verse_end'] != null
            ? (r['target_verse_end'] as num).toInt()
            : null,
      );
      targets.add(ref);
    }
    final texts = await Future.wait(
      targets.map((t) => getVerseText(t.bookId, t.chapter, t.verse)),
    );
    for (int i = 0; i < targets.length; i++) {
      targets[i] = ParsedReference(
        bookId: targets[i].bookId,
        chapter: targets[i].chapter,
        verse: targets[i].verse,
        verseEnd: targets[i].verseEnd,
        text: texts[i],
      );
    }
    return CrossReference(
      sourceBookId: bookId,
      sourceChapter: chapter,
      sourceVerse: verse,
      targets: targets,
    );
  }
}
