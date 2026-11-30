import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/services/download_security.dart';

class _FakeHttpClient extends http.BaseClient {
  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  handler;

  _FakeHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}

void main() {
  group('DownloadSecurity.isAllowedUrl', () {
    test('allows HTTPS URLs on exact allowed hosts and subdomains', () {
      expect(
        DownloadSecurity.isAllowedUrl(
          'https://github.com/josephT273/open-bible-release/releases/download/v1/strongs.sqlite',
        ),
        isTrue,
      );
      expect(
        DownloadSecurity.isAllowedUrl(
          'https://objects.githubusercontent.com/github-production-release-asset/123',
        ),
        isTrue,
      );
      expect(
        DownloadSecurity.isAllowedUrl(
          'https://release-assets.githubusercontent.com/asset.sqlite',
        ),
        isTrue,
      );
      expect(
        DownloadSecurity.isAllowedUrl(
          'https://raw.githubusercontent.com/josephT273/open-bible-data/main/manifest.json',
        ),
        isTrue,
      );
    });

    test('rejects non-HTTPS, substring spoofing, and userinfo URLs', () {
      expect(
        DownloadSecurity.isAllowedUrl('http://github.com/test/file.sqlite'),
        isFalse,
      );
      expect(
        DownloadSecurity.isAllowedUrl('https://evil-github.com/file.sqlite'),
        isFalse,
      );
      expect(
        DownloadSecurity.isAllowedUrl(
          'https://github.com.attacker.com/file.sqlite',
        ),
        isFalse,
      );
      expect(
        DownloadSecurity.isAllowedUrl(
          'https://user:pass@github.com/file.sqlite',
        ),
        isFalse,
      );
      expect(DownloadSecurity.isAllowedUrl('file:///etc/passwd'), isFalse);
      expect(DownloadSecurity.isAllowedUrl(''), isFalse);
    });
  });

  group('DownloadSecurity path safety', () {
    test('rejects path traversal and unsafe filenames', () {
      expect(
        () => DownloadSecurity.sanitizeFileName('../evil.sqlite'),
        throwsArgumentError,
      );
      expect(
        () => DownloadSecurity.sanitizeFileName('dir/file.sqlite'),
        throwsArgumentError,
      );
      expect(
        () => DownloadSecurity.sanitizeFileName(r'dir\file.sqlite'),
        throwsArgumentError,
      );
      expect(
        () => DownloadSecurity.sanitizeFileName(
          'file.txt',
          requiredExtension: '.sqlite',
        ),
        throwsArgumentError,
      );
    });

    test('resolves safe child path inside destination directory', () {
      final tempDir = Directory.systemTemp.path;
      final resolved = DownloadSecurity.resolveSafePath(
        tempDir,
        'kjv.sqlite',
        requiredExtension: '.sqlite',
      );
      expect(resolved.endsWith('kjv.sqlite'), isTrue);
    });
  });

  group('DownloadSecurity.isAllowedContentType', () {
    test('accepts binary types and rejects HTML/text error pages', () {
      expect(DownloadSecurity.isAllowedContentType(null), isTrue);
      expect(
        DownloadSecurity.isAllowedContentType('application/octet-stream'),
        isTrue,
      );
      expect(
        DownloadSecurity.isAllowedContentType('text/html; charset=utf-8'),
        isFalse,
      );
      expect(DownloadSecurity.isAllowedContentType('text/plain'), isFalse);
      expect(
        DownloadSecurity.isAllowedContentType('application/json'),
        isFalse,
      );
    });
  });

  group('DownloadSecurity.sendWithValidatedRedirects', () {
    test('follows valid HTTPS redirect to allowed host', () async {
      var callCount = 0;
      final client = _FakeHttpClient((request) async {
        callCount++;
        if (callCount == 1) {
          return http.StreamedResponse(
            const Stream.empty(),
            302,
            headers: {
              'location': 'https://objects.githubusercontent.com/asset.sqlite',
            },
          );
        }
        return http.StreamedResponse(
          Stream.value([1, 2, 3]),
          200,
          contentLength: 3,
        );
      });

      final response = await DownloadSecurity.sendWithValidatedRedirects(
        client: client,
        initialUri: Uri.parse(
          'https://github.com/org/repo/releases/download/v1/asset.sqlite',
        ),
      );

      expect(response.statusCode, 200);
      expect(callCount, 2);
      client.close();
    });

    test('blocks redirect to untrusted or non-HTTPS destination', () async {
      final client = _FakeHttpClient((request) async {
        return http.StreamedResponse(
          const Stream.empty(),
          302,
          headers: {'location': 'https://evil.example.com/payload.sqlite'},
        );
      });

      expect(
        () => DownloadSecurity.sendWithValidatedRedirects(
          client: client,
          initialUri: Uri.parse(
            'https://github.com/org/repo/releases/download/v1/asset.sqlite',
          ),
        ),
        throwsA(isA<SecurityException>()),
      );
      client.close();
    });
  });
}
