import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/models/database_asset.dart';
import 'package:openbible/services/database_download_service.dart';
import 'package:openbible/services/database_verification_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;

class _MockStreamClient extends http.BaseClient {
  final Future<http.StreamedResponse> Function(http.BaseRequest) handler;
  bool closed = false;

  _MockStreamClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);

  @override
  void close() {
    closed = true;
    super.close();
  }
}

List<int> _createValidSqliteBytes(Directory dir, String filename) {
  final path = p.join(dir.path, filename);
  final db = sqlite3.sqlite3.open(path);
  db.execute('CREATE TABLE books (id INTEGER PRIMARY KEY, name TEXT);');
  db.execute(
    'CREATE TABLE verses (id INTEGER PRIMARY KEY, book_id INTEGER, chapter INTEGER, verse INTEGER, text TEXT);',
  );
  db.execute("INSERT INTO books (id, name) VALUES (1, 'Genesis');");
  db.close();
  final bytes = File(path).readAsBytesSync();
  File(path).deleteSync();
  return bytes;
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('openbible_dl_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DatabaseAsset', () {
    test('parses sha256 and GitHub digest format', () {
      final a1 = DatabaseAsset.fromJson({
        'name': 'strongs.sqlite',
        'url': 'https://github.com/test/strongs.sqlite',
        'size': 100,
        'sha256': 'ABCD1234',
      });
      expect(a1.sha256, 'abcd1234');

      final a2 = DatabaseAsset.fromJson({
        'name': 'strongs.sqlite',
        'url': 'https://github.com/test/strongs.sqlite',
        'size': 100,
        'digest': 'sha256:DEADBEEF',
      });
      expect(a2.sha256, 'deadbeef');
    });
  });

  group('DatabaseVerificationService', () {
    test(
      'verifies valid SQLite file with SHA-256 and required tables',
      () async {
        final bytes = _createValidSqliteBytes(tempDir, 'source.sqlite');
        final file = File(p.join(tempDir.path, 'valid.sqlite'));
        await file.writeAsBytes(bytes);

        final expectedHash = sha256.convert(bytes).toString();
        final service = DatabaseVerificationService();

        final result = await service.verifyFile(
          name: 'valid.sqlite',
          path: file.path,
          expectedSize: bytes.length,
          expectedSha256: expectedHash,
          requiredTables: const ['books', 'verses'],
        );
        expect(result.isValid, isTrue);

        final badHashResult = await service.verifyFile(
          name: 'valid.sqlite',
          path: file.path,
          expectedSize: bytes.length,
          expectedSha256: '0000000000000000',
        );
        expect(badHashResult.isValid, isFalse);
        expect(badHashResult.error, contains('SHA-256'));
      },
    );
  });

  group('DatabaseDownloadService', () {
    test(
      'downloads, verifies SHA-256, and atomically installs without leaving .part',
      () async {
        final bytes = _createValidSqliteBytes(tempDir, 'template.sqlite');
        final hash = sha256.convert(bytes).toString();
        late _MockStreamClient mockClient;

        final service = DatabaseDownloadService(
          clientFactory: () {
            mockClient = _MockStreamClient((_) async {
              return http.StreamedResponse(
                Stream.value(bytes),
                200,
                contentLength: bytes.length,
                headers: {'content-type': 'application/octet-stream'},
              );
            });
            return mockClient;
          },
        );

        String? completionError;
        final progressValues = <double>[];

        await service.download(
          asset: DatabaseAsset(
            name: 'kjv.sqlite',
            url:
                'https://github.com/josephT273/open-bible-release/releases/download/v1/kjv.sqlite',
            size: bytes.length,
            sha256: hash,
          ),
          destDir: tempDir.path,
          onProgress: (p) => progressValues.add(p.fraction),
          onComplete: (err) => completionError = err,
          requiredTables: const ['books', 'verses'],
        );

        expect(completionError, isNull);
        expect(progressValues, isNotEmpty);
        expect(progressValues.last, 1.0);
        expect(mockClient.closed, isTrue);
        expect(await File(p.join(tempDir.path, 'kjv.sqlite')).exists(), isTrue);
        expect(
          await File(p.join(tempDir.path, 'kjv.sqlite.part')).exists(),
          isFalse,
        );
      },
    );

    test(
      'preserves existing valid database when update checksum fails',
      () async {
        final existingBytes = _createValidSqliteBytes(
          tempDir,
          'existing_src.sqlite',
        );
        final existingFile = File(p.join(tempDir.path, 'kjv.sqlite'));
        await existingFile.writeAsBytes(existingBytes);

        final badBytes = [1, 2, 3, 4, 5];
        final service = DatabaseDownloadService(
          clientFactory: () => _MockStreamClient((_) async {
            return http.StreamedResponse(
              Stream.value(badBytes),
              200,
              contentLength: badBytes.length,
              headers: {'content-type': 'application/octet-stream'},
            );
          }),
        );

        String? completionError;
        await service.download(
          asset: DatabaseAsset(
            name: 'kjv.sqlite',
            url:
                'https://github.com/josephT273/open-bible-release/releases/download/v1/kjv.sqlite',
            size: badBytes.length,
            sha256: 'expected_different_hash',
          ),
          destDir: tempDir.path,
          onProgress: (_) {},
          onComplete: (err) => completionError = err,
        );

        expect(completionError, isNotNull);
        expect(await existingFile.exists(), isTrue);
        expect(await existingFile.readAsBytes(), existingBytes);
        expect(
          await File(p.join(tempDir.path, 'kjv.sqlite.part')).exists(),
          isFalse,
        );
      },
    );
  });
}
