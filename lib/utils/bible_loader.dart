import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:openbible/models/database_asset.dart';
import 'package:openbible/services/database_download_service.dart';
import 'package:openbible/services/database_verification_service.dart';
import 'package:openbible/services/download_security.dart';
import 'package:openbible/utils/bible_models.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:openbible/utils/bible_versions.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BibleLoader {
  sqlite3.Database? _db;
  final DatabaseVerificationService _verificationService;
  final DatabaseDownloadService _downloadService;

  BibleLoader({
    DatabaseVerificationService? verificationService,
    DatabaseDownloadService? downloadService,
  })  : _verificationService =
            verificationService ?? DatabaseVerificationService(),
        _downloadService = downloadService ?? DatabaseDownloadService();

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
    final String safeName;
    try {
      safeName = DownloadSecurity.sanitizeFileName(dbName);
    } on ArgumentError {
      return null;
    }

    final dir = await _getBibleDir();
    final file = File(p.join(dir.path, safeName));
    if (await file.exists()) return file;
    if (await dir.exists()) {
      final list = await dir.list().toList();
      for (final entity in list) {
        if (entity is File &&
            p.basename(entity.path).toLowerCase() == safeName.toLowerCase()) {
          return entity;
        }
      }
    }
    return null;
  }

  Future<bool> validateBibleDatabase(
    File file, {
    int? expectedSize,
    String? expectedSha256,
    List<String> requiredTables = const ['books', 'verses'],
  }) async {
    final result = await _verificationService.verifyFile(
      name: p.basename(file.path),
      path: file.path,
      expectedSize: expectedSize,
      expectedSha256: expectedSha256,
      requiredTables: requiredTables,
    );
    return result.isValid;
  }

  Future<bool> isBibleDownloaded(
    String dbName, {
    List<String> requiredTables = const ['books', 'verses'],
  }) async {
    final file = await _resolveBibleFile(dbName);
    if (file == null) return false;
    return validateBibleDatabase(file, requiredTables: requiredTables);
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
          db = sqlite3.sqlite3.open(
            file.path,
            mode: sqlite3.OpenMode.readOnly,
          );
          final integrity = db.select('PRAGMA integrity_check;');
          final isOk = integrity.isNotEmpty &&
              integrity.first.values.first.toString().toLowerCase() == 'ok';
          if (!isOk) {
            continue;
          }
          final tables = db.select(
            "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('books', 'verses');",
          );
          if (tables.length < 2) {
            continue;
          }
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
          continue;
        } finally {
          try {
            db?.close();
          } catch (_) {}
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
    Function(double) onProgress, {
    int expectedSize = 0,
    String? expectedSha256,
    CancellationToken? cancelToken,
  }) async {
    final dir = await _getBibleDir();
    final safePath = DownloadSecurity.resolveSafePath(
      dir.path,
      dbName,
      requiredExtension: '.sqlite',
    );
    final file = File(safePath);

    if (await file.exists()) {
      final isValid = await validateBibleDatabase(
        file,
        expectedSize: expectedSize > 0 ? expectedSize : null,
        expectedSha256: expectedSha256,
      );
      if (isValid) {
        onProgress(1.0);
        return;
      }
      // Remove corrupted or incomplete file before re-downloading.
      await file.delete();
    }

    final completer = Completer<void>();
    final asset = DatabaseAsset(
      name: p.basename(safePath),
      url: downloadUrl,
      size: expectedSize,
      sha256: expectedSha256,
    );

    await _downloadService.download(
      asset: asset,
      destDir: dir.path,
      cancelToken: cancelToken,
      verifyAndInstall: true,
      requiredTables: const ['books', 'verses'],
      onProgress: (progress) => onProgress(progress.fraction),
      onComplete: (error) {
        if (error != null) {
          completer.completeError(Exception(error));
        } else {
          onProgress(1.0);
          completer.complete();
        }
      },
    );

    return completer.future;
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
