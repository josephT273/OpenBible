import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/update_info.dart';

void main() {
  group('UpdateInfo', () {
    test('creates with all fields', () {
      final info = UpdateInfo(
        id: 'u1',
        version: '2.0.0',
        releaseNotes: 'Bug fixes and improvements',
        fileHash: 'abc123def456',
        downloadUrl: 'https://example.com/app.apk',
        platform: 'android',
        createdAt: DateTime(2024, 6, 15),
      );
      expect(info.id, 'u1');
      expect(info.version, '2.0.0');
      expect(info.releaseNotes, 'Bug fixes and improvements');
      expect(info.fileHash, 'abc123def456');
      expect(info.downloadUrl, 'https://example.com/app.apk');
      expect(info.platform, 'android');
      expect(info.createdAt, DateTime(2024, 6, 15));
    });

    test('fromJson parses correctly', () {
      final info = UpdateInfo.fromJson({
        'id': 'u2',
        'version': '1.5.0',
        'releaseNotes': 'Minor update',
        'fileHash': 'xyz789',
        'downloadUrl': 'https://example.com/update.apk',
        'platform': 'ios',
        'createdAt': '2024-01-01T00:00:00.000',
      });
      expect(info.id, 'u2');
      expect(info.version, '1.5.0');
      expect(info.platform, 'ios');
      expect(info.createdAt, DateTime(2024, 1, 1));
    });

    test('all fields are accessible via getters', () {
      final info = UpdateInfo(
        id: 'u3',
        version: '3.0.0',
        releaseNotes: 'Major update with new features',
        fileHash: 'hash123',
        downloadUrl: 'https://example.com/update',
        platform: 'android',
        createdAt: DateTime(2024, 6, 1, 12, 30, 0),
      );
      expect(info.version, '3.0.0');
      expect(info.downloadUrl, 'https://example.com/update');
      expect(info.releaseNotes, 'Major update with new features');
      expect(info.fileHash, 'hash123');
      expect(info.platform, 'android');
      expect(info.createdAt.hour, 12);
    });
  });
}
