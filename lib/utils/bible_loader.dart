import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:openbible/utils/bible_models.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:openbible/utils/bible_versions.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BibleLoader {
  sqlite3.Database? _db;

  Future<Directory> _getBibleDir() async {
    if (Platform.isAndroid || Platform.isIOS) {
      final docDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docDir.path, 'bible'));
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    }
    // Desktop
    final home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '.';
    final dir = Directory(p.join(home, '.openbible'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  // Public method to get Bible directory (used by other classes)
  Future<Directory> getBibleDirPublic() async => _getBibleDir();

  Future<File?> _resolveBibleFile(String dbName) async {
    final dir = await _getBibleDir();
    final file = File(p.join(dir.path, dbName));
    if (await file.exists()) return file;
    if (await dir.exists()) {
      final list = await dir.list().toList();
      for (final entity in list) {
        if (entity is File &&
            p.basename(entity.path).toLowerCase() == dbName.toLowerCase()) {
          return entity;
        }
      }
    }
    return null;
  }

  Future<bool> isBibleDownloaded(String dbName) async {
    final file = await _resolveBibleFile(dbName);
    return file != null;
  }

  Future<void> openBible(String dbName) async {
    final file = await _resolveBibleFile(dbName);
    if (file == null) {
      throw Exception(
        'Bible $dbName is not downloaded. '
        'Download it from the Bible Manager.',
      );
    }
    _db = sqlite3.sqlite3.open(file.path);
  }

  Future<List<Book>> getBooks() async {
    if (_db == null) throw Exception('Database not opened');
    final results = _db!.select('SELECT * FROM books ORDER BY id ASC');
    return results.map((row) => Book.fromMap(row)).toList();
  }

  Future<List<Verse>> getVerses(int bookId, int chapter) async {
    if (_db == null) throw Exception('Database not opened');
    final results = _db!.select(
      'SELECT * FROM verses WHERE book_id = ? AND chapter = ? ORDER BY verse ASC',
      [bookId, chapter],
    );
    return results.map((row) => Verse.fromMap(row)).toList();
  }

  Future<List<Map<String, dynamic>>> query(
    String sql, [
    List<dynamic> params = const [],
  ]) async {
    if (_db == null) throw Exception('Database not opened');
    final results = _db!.select(sql, params);
    return results.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<List<BibleVersion>> getDownloadedBibles() async {
    final dir = await _getBibleDir();
    final List<BibleVersion> versions = [];

    if (!await dir.exists()) return versions;

    final files = dir.listSync();
    for (final file in files) {
      if (file is File &&
          file.path.endsWith('.sqlite') &&
          !file.path.endsWith('amharic_daily.sqlite') &&
          !file.path.endsWith('daily_verses.sqlite') &&
          !file.path.endsWith('cross_reference_targets.sqlite')) {
        final fileName = p.basename(file.path);
        String id = fileName.replaceAll('.sqlite', '');
        String name = id;
        String description = '';
        String language = '';

        sqlite3.Database? db;
        String copyrightStatement = '';
        String url = '';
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
              copyrightStatement = row['copyright_statement']?.toString() ?? '';
              url = row['url']?.toString() ?? '';
            }
          } catch (_) {
            // No metadata table - use filename as name
          }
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
            copyrightStatement: copyrightStatement,
            url: url,
          ),
        );
      }
    }

    return versions;
  }

  Future<void> downloadBibleWithProgress(
    String dbName,
    String downloadUrl,
    Function(double) onProgress,
  ) async {
    final dir = await _getBibleDir();
    final file = File(p.join(dir.path, dbName));
    if (await file.exists()) {
      onProgress(1.0);
      return;
    }

    final request = http.Request('GET', Uri.parse(downloadUrl));
    final response = await http.Client().send(request);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to download database. Status Code: ${response.statusCode}',
      );
    }

    final contentLength = response.contentLength ?? 0;
    int downloadedBytes = 0;
    final sink = file.openWrite();

    await for (final chunk in response.stream) {
      sink.add(chunk);
      downloadedBytes += chunk.length;
      if (contentLength > 0) onProgress(downloadedBytes / contentLength);
    }

    await sink.flush();
    await sink.close();
  }

  Future<void> deleteBible(String dbName) async {
    final dir = await _getBibleDir();
    final file = File(p.join(dir.path, dbName));
    if (await file.exists()) {
      await file.delete();
    }
  }

  void close() {
    _db?.close();
  }
}
