import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;

class DatabaseVerificationService {
  Future<bool> verifySize(File file, int expectedSize) async {
    try {
      final actualSize = await file.length();
      return actualSize == expectedSize;
    } catch (e) {
      debugPrint('Size verification failed: $e');
      return false;
    }
  }

  Future<bool> verifyIntegrity(String filePath) async {
    sqlite3.Database? db;
    try {
      db = sqlite3.sqlite3.open(filePath, mode: sqlite3.OpenMode.readOnly);
      final results = db.select('PRAGMA integrity_check;');
      if (results.isNotEmpty) {
        final result = results.first.values.first.toString();
        return result.toLowerCase() == 'ok';
      }
      return false;
    } catch (e) {
      debugPrint('SQLite integrity check failed: $e');
      return false;
    } finally {
      try {
        db?.close();
      } catch (_) {}
    }
  }

  Future<bool> verifyAll({
    required String name,
    required String path,
    required int expectedSize,
  }) async {
    final file = File(path);

    if (!await file.exists()) {
      debugPrint('Verification failed for $name: file not found');
      return false;
    }

    final sizeMatch = await verifySize(file, expectedSize);
    if (!sizeMatch) {
      debugPrint('Verification failed for $name: size mismatch');
      await file.delete();
      return false;
    }

    final integrityPassed = await verifyIntegrity(path);
    if (!integrityPassed) {
      debugPrint('Verification failed for $name: integrity check failed');
      await file.delete();
      return false;
    }

    return true;
  }
}
