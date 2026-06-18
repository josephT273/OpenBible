import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ResourceService {
  static final ResourceService _instance = ResourceService._();
  factory ResourceService() => _instance;
  ResourceService._();

  final Map<String, sqlite3.Database> _dbs = {};

  static const _resourceAssets = {
    'strongs.sqlite': 'assets/referance/strongs.sqlite',
    'cross_references.sqlite': 'assets/referance/cross_references.sqlite',
    'catena_commentaries.sqlite': 'assets/referance/catena_commentaries.sqlite',
    'ethiopian_orthodox_lectionary.sqlite':
        'assets/referance/ethiopian_orthodox_lectionary.sqlite',
    'mekane_eyesus_lectionary.sqlite':
        'assets/referance/mekane_eyesus_lectionary.sqlite',
  };

  Future<Directory> _getResourceDir() async {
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
    return dir;
  }

  /// Schema version of resource databases.
  /// Increment when any resource DB schema changes.
  /// Schema version — bump when any resource DB changes.
  static const int _resourceVersion = 5;

  Future<void> copyAssets() async {
    final dir = await _getResourceDir();
    final versionFile = File(p.join(dir.path, '.version'));
    final existingVersion = await _readVersion(versionFile);

    final needsUpdate = existingVersion != _resourceVersion;

    if (needsUpdate) {
      closeAll();
      for (final entry in _resourceAssets.entries) {
        final base = p.join(dir.path, entry.key);
        for (final ext in ['', '-wal', '-shm', '-journal']) {
          final f = File('$base$ext');
          if (await f.exists()) {
            await f.delete();
          }
        }
      }
    }

    for (final entry in _resourceAssets.entries) {
      final targetFile = File(p.join(dir.path, entry.key));
      // Always overwrite cross_references to ensure schema is current.
      if (entry.key == 'cross_references.sqlite') {
        if (await targetFile.exists()) {
          for (final ext in ['', '-wal', '-shm', '-journal']) {
            final f = File('${targetFile.path}$ext');
            if (await f.exists()) await f.delete();
          }
        }
      } else if (await targetFile.exists()) {
        continue;
      }
      try {
        final byteData = await rootBundle.load(entry.value);
        await targetFile.writeAsBytes(byteData.buffer.asUint8List());
      } catch (e) {
        debugPrint('Error copying ${entry.key}: $e');
      }
    }

    await versionFile.writeAsString('$_resourceVersion');
  }

  Future<int> _readVersion(File file) async {
    try {
      if (await file.exists()) {
        return int.tryParse(await file.readAsString()) ?? 0;
      }
    } catch (_) {}
    return 0;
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
      throw Exception('Resource $dbName not found. Call copyAssets() first.');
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
