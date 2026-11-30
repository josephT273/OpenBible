import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;

class VerificationResult {
  final bool isValid;
  final String? error;
  final String? actualSha256;

  const VerificationResult({
    required this.isValid,
    this.error,
    this.actualSha256,
  });

  const VerificationResult.valid({this.actualSha256})
    : isValid = true,
      error = null;

  const VerificationResult.invalid(String message, {this.actualSha256})
    : isValid = false,
      error = message;
}

class DatabaseVerificationService {
  Future<bool> verifySize(File file, int expectedSize) async {
    try {
      final actualSize = await file.length();
      if (expectedSize <= 0) {
        return actualSize > 0;
      }
      return actualSize == expectedSize;
    } catch (e) {
      debugPrint('Size verification failed: $e');
      return false;
    }
  }

  Future<String> computeSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }

  Future<bool> verifySha256(File file, String expectedSha256) async {
    try {
      final normalized = expectedSha256.trim().toLowerCase().replaceFirst(
        RegExp(r'^sha256:'),
        '',
      );
      if (normalized.isEmpty) return false;
      final actual = await computeSha256(file);
      return actual == normalized;
    } catch (e) {
      debugPrint('SHA-256 verification failed: $e');
      return false;
    }
  }

  Future<bool> verifyIntegrity(
    String filePath, {
    List<String> requiredTables = const [],
  }) async {
    sqlite3.Database? db;
    try {
      db = sqlite3.sqlite3.open(filePath, mode: sqlite3.OpenMode.readOnly);
      final results = db.select('PRAGMA integrity_check;');
      if (results.isEmpty) return false;

      final result = results.first.values.first.toString();
      if (result.toLowerCase() != 'ok') return false;

      if (requiredTables.isNotEmpty) {
        final tablesResult = db.select(
          "SELECT name FROM sqlite_master WHERE type='table';",
        );
        final existingTables = tablesResult
            .map((row) => row['name']?.toString().toLowerCase())
            .whereType<String>()
            .toSet();
        for (final table in requiredTables) {
          if (!existingTables.contains(table.toLowerCase())) {
            return false;
          }
        }
      }

      return true;
    } catch (e) {
      debugPrint('SQLite integrity check failed: $e');
      return false;
    } finally {
      try {
        db?.close();
      } catch (_) {}
    }
  }

  /// Verifies [path] without deleting it, returning a detailed [VerificationResult].
  Future<VerificationResult> verifyFile({
    required String name,
    required String path,
    int? expectedSize,
    String? expectedSha256,
    List<String> requiredTables = const [],
  }) async {
    final file = File(path);

    if (!await file.exists()) {
      return VerificationResult.invalid(
        'Verification failed for $name: file not found',
      );
    }

    final actualSize = await file.length();
    if (actualSize <= 0) {
      return VerificationResult.invalid(
        'Verification failed for $name: file is empty',
      );
    }

    if (expectedSize != null &&
        expectedSize > 0 &&
        actualSize != expectedSize) {
      return VerificationResult.invalid(
        'Verification failed for $name: expected $expectedSize bytes, got $actualSize',
      );
    }

    String? computedHash;
    if (expectedSha256 != null && expectedSha256.trim().isNotEmpty) {
      final normalized = expectedSha256.trim().toLowerCase().replaceFirst(
        RegExp(r'^sha256:'),
        '',
      );
      computedHash = await computeSha256(file);
      if (computedHash != normalized) {
        return VerificationResult.invalid(
          'Verification failed for $name: SHA-256 checksum mismatch',
          actualSha256: computedHash,
        );
      }
    }

    final integrityPassed = await verifyIntegrity(
      path,
      requiredTables: requiredTables,
    );
    if (!integrityPassed) {
      return VerificationResult.invalid(
        'Verification failed for $name: SQLite integrity check failed',
        actualSha256: computedHash,
      );
    }

    return VerificationResult.valid(actualSha256: computedHash);
  }

  Future<bool> verifyAll({
    required String name,
    required String path,
    required int expectedSize,
    String? expectedSha256,
    List<String> requiredTables = const [],
  }) async {
    final result = await verifyFile(
      name: name,
      path: path,
      expectedSize: expectedSize,
      expectedSha256: expectedSha256,
      requiredTables: requiredTables,
    );
    if (!result.isValid) {
      debugPrint(result.error);
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
      return false;
    }
    return true;
  }
}
