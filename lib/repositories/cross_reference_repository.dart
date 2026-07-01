import 'dart:io';
import 'package:flutter/services.dart';
import 'package:openbible/models/cross_reference.dart';
import 'package:openbible/utils/bible_loader.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;

class CrossReferenceRepository {
  static const _assetPath = 'assets/bible/cross_reference_targets.sqlite';
  static const _localName = 'cross_reference_targets.sqlite';

  sqlite3.Database? _db;

  Future<Directory> _getDir() async {
    final loader = BibleLoader();
    final dir = await loader.getBibleDirPublic();
    loader.close();
    return dir;
  }

  Future<void> _ensureDb() async {
    if (_db != null) {
      try {
        _db!.select('SELECT 1');
        return;
      } catch (_) {
        _db = null;
      }
    }
    final dir = await _getDir();
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}/$_localName');

    if (await file.exists()) {
      try {
        _db = sqlite3.sqlite3.open(file.path);
        _db!.select('SELECT 1');
        return;
      } catch (_) {
        _db?.close();
        _db = null;
        await file.delete();
      }
    }

    final byteData = await rootBundle.load(_assetPath);
    await file.writeAsBytes(
      byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
    );
    _db = sqlite3.sqlite3.open(file.path);
  }

  Future<CrossReference?> getForVerse(
    int bookId,
    int chapter,
    int verse, {
    String versionId = 'KJV.sqlite',
  }) async {
    await _ensureDb();
    final results = _db!.select(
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
      targets.map((t) => getVerseText(t.bookId, t.chapter, t.verse, versionId: versionId)),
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

  Future<Map<int, int>> getCountsForChapter(int bookId, int chapter) async {
    await _ensureDb();
    final results = _db!.select(
      '''SELECT source_verse, COUNT(*) as cnt
         FROM cross_reference_targets
         WHERE source_book_id = ? AND source_chapter = ?
         GROUP BY source_verse''',
      [bookId, chapter],
    );
    return {
      for (final r in results)
        (r['source_verse'] as num).toInt(): (r['cnt'] as num).toInt(),
    };
  }

  void close() {
    _db?.close();
    _db = null;
  }
}
