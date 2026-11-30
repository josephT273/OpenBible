import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/update_info.dart';
import 'package:openbible/utils/update_service.dart';
import 'package:path/path.dart' as p;

void main() {
  group('UpdateService', () {
    test('isNewerVersion compares semantic versions accurately', () {
      expect(UpdateService.isNewerVersion('1.2.1', '1.2.2'), isTrue);
      expect(UpdateService.isNewerVersion('1.2.1', '1.3.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.2.1', '2.0.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.2.1', '1.2.1'), isFalse);
      expect(UpdateService.isNewerVersion('1.2.1+5', '1.2.1+6'), isFalse);
      expect(UpdateService.isNewerVersion('1.3.0', '1.2.9'), isFalse);
    });

    test('isAllowedUpdateUrl allows trusted HTTPS hosts and rejects others', () {
      expect(
        UpdateService.isAllowedUpdateUrl(
          'https://open-bible-mu.vercel.app/downloads/openbible.AppImage',
        ),
        isTrue,
      );
      expect(
        UpdateService.isAllowedUpdateUrl(
          'https://github.com/josephT273/OpenBible/releases/download/v1.2.2/openbible.apk',
        ),
        isTrue,
      );
      expect(
        UpdateService.isAllowedUpdateUrl(
          'http://open-bible-mu.vercel.app/downloads/openbible.AppImage',
        ),
        isFalse,
      );
      expect(
        UpdateService.isAllowedUpdateUrl(
          'https://evil-open-bible-mu.vercel.app/payload.apk',
        ),
        isFalse,
      );
    });

    test('isValidUpdateInfo rejects empty version or untrusted URL', () {
      final valid = UpdateInfo(
        id: '1',
        version: '1.2.2',
        releaseNotes: 'Fixes',
        fileHash: 'abc123',
        downloadUrl:
            'https://github.com/josephT273/OpenBible/releases/download/v1.2.2/app.apk',
        platform: 'android',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(UpdateService.isValidUpdateInfo(valid), isTrue);

      final emptyVersion = UpdateInfo(
        id: '1',
        version: ' ',
        releaseNotes: '',
        fileHash: 'abc123',
        downloadUrl: valid.downloadUrl,
        platform: 'android',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(UpdateService.isValidUpdateInfo(emptyVersion), isFalse);

      final badUrl = UpdateInfo(
        id: '1',
        version: '1.2.2',
        releaseNotes: '',
        fileHash: 'abc123',
        downloadUrl: 'http://example.com/app.apk',
        platform: 'android',
        createdAt: DateTime(2026, 1, 1),
      );
      expect(UpdateService.isValidUpdateInfo(badUrl), isFalse);
    });

    test(
      'verifyFileHash validates streaming SHA-256 with optional prefix',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'openbible_upd_test_',
        );
        try {
          final file = File(p.join(dir.path, 'pkg.bin'));
          final bytes = 'openbible-update-payload'.codeUnits;
          await file.writeAsBytes(bytes);
          final expected = sha256.convert(bytes).toString();

          expect(
            await UpdateService.verifyFileHash(file.path, expected),
            isTrue,
          );
          expect(
            await UpdateService.verifyFileHash(file.path, 'sha256: $expected'),
            isTrue,
          );
          expect(
            await UpdateService.verifyFileHash(file.path, '0000deadbeef'),
            isFalse,
          );
          expect(
            await UpdateService.verifyFileHash(
              p.join(dir.path, 'missing.bin'),
              expected,
            ),
            isFalse,
          );
        } finally {
          await dir.delete(recursive: true);
        }
      },
    );
  });
}
