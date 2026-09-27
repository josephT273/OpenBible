import 'dart:io';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _friendlyNames = {
  'strongs.sqlite': 'Strong\'s Concordance',
  'cross_references.sqlite': 'Cross References',
  'catena_commentaries.sqlite': 'Catena Commentaries',
  'ethiopian_orthodox_lectionary.sqlite': 'Ethiopian Orthodox Lectionary',
  'mekane_eyesus_lectionary.sqlite': 'Mekane Yesus Lectionary',
  'amh_references.sqlite': 'Amharic References',
};

class ResourceService {
  static final ResourceService _instance = ResourceService._();
  factory ResourceService() => _instance;
  ResourceService._();

  final Map<String, sqlite3.Database> _dbs = {};

  static Future<Directory> getResourceDir() async {
    if (Platform.isAndroid || Platform.isIOS) {
      final docDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docDir.path, 'resources'));
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    }
    final home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '.';
    final dir = Directory(p.join(home, '.openbible', 'resources'));
    if (!await dir.exists()) await dir.create(recursive: true);

    // Desktop backward-compatibility check:
    // If files were previously downloaded to app documents directory, migrate them.
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final oldDir = Directory(p.join(docDir.path, 'resources'));
      if (await oldDir.exists() && oldDir.path != dir.path) {
        await for (final entity in oldDir.list()) {
          if (entity is File) {
            final targetFile = File(p.join(dir.path, p.basename(entity.path)));
            if (!await targetFile.exists()) {
              await entity.copy(targetFile.path);
            }
          }
        }
      }
    } catch (_) {
      // Ignore migration errors; fallback to dir
    }

    return dir;
  }

  Future<Directory> _getResourceDir() => getResourceDir();

  /// Kept for backward compatibility.
  /// Reference databases are now downloaded via DatabaseDownloadService.
  Future<void> copyAssets() async {
    // No-op: reference databases are downloaded from GitHub release.
    // Verse/daily assets are still bundled and accessed via rootBundle directly.
  }

  Future<sqlite3.Database> _open(String dbName) async {
    if (_dbs.containsKey(dbName)) {
      try {
        _dbs[dbName]!.select('SELECT 1');
        return _dbs[dbName]!;
      } catch (_) {
        _dbs.remove(dbName);
      }
    }
    final dir = await _getResourceDir();
    final file = File(p.join(dir.path, dbName));
    if (!await file.exists()) {
      final friendly = _friendlyNames[dbName] ?? dbName;
      throw Exception(
        '$friendly database is not downloaded.\n'
        'Go to Settings \u2192 Study Resources to download it.',
      );
    }
    final db = sqlite3.sqlite3.open(file.path);
    _dbs[dbName] = db;
    return db;
  }

  Future<bool> isAvailable(String dbName) async {
    try {
      final dir = await _getResourceDir();
      final file = File(p.join(dir.path, dbName));
      return await file.exists();
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> query(
    String dbName,
    String sql, [
    List<Object?> params = const [],
  ]) async {
    final db = await _open(dbName);
    final results = db.select(sql, params);
    return results.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  void closeAll() {
    for (final db in _dbs.values) {
      try {
        db.close();
      } catch (_) {}
    }
    _dbs.clear();
  }

  void close(String dbName) {
    if (_dbs.containsKey(dbName)) {
      try {
        _dbs[dbName]!.close();
      } catch (_) {}
      _dbs.remove(dbName);
    }
  }
}
