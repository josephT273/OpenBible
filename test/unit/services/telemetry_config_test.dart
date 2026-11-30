import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/services/telemetry_config.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  group('TelemetryConfig', () {
    test('disables default PII and session replay by default', () {
      expect(TelemetryConfig.sendDefaultPii, isFalse);
      expect(TelemetryConfig.replaySessionSampleRate, 0.0);
      expect(TelemetryConfig.replayOnErrorSampleRate, 0.0);
      expect(TelemetryConfig.tracesSampleRate, lessThanOrEqualTo(0.1));
    });

    test('scrubEvent removes user and redacts sensitive fields', () async {
      final event = SentryEvent(
        user: SentryUser(
          id: 'user-123',
          email: 'user@example.com',
          ipAddress: '1.2.3.4',
        ),
        request: SentryRequest.fromUri(
          uri: Uri.parse('https://example.com/notes?token=secret123'),
          method: 'POST',
          headers: {
            'Authorization': 'Bearer abc',
            'Cookie': 'session=xyz',
            'Content-Type': 'application/json',
          },
          data: {
            'password': 'my-password',
            'note': 'Private prayer note',
            'safeField': 'ok',
          },
        ),
        // ignore: deprecated_member_use
        extra: {
          'api_key': 'secret-key',
          'verse_text': 'Private highlight',
          'version': 'KJV',
        },
        tags: {'auth_token': 'tok-123', 'platform': 'linux'},
      );

      final scrubbed = await TelemetryConfig.scrubEvent(event, Hint());
      expect(scrubbed, isNotNull);
      expect(scrubbed!.user, isNull);
      final req = scrubbed.request!;
      expect(req.url, 'https://example.com/notes');
      expect(
        req.headers['Authorization'] ?? req.headers['authorization'],
        anyOf(isNull, TelemetryConfig.redactedValue),
      );
      expect(
        req.headers['Cookie'] ?? req.headers['cookie'],
        anyOf(isNull, TelemetryConfig.redactedValue),
      );
      expect(
        req.headers['Content-Type'] ?? req.headers['content-type'],
        'application/json',
      );

      final data = req.data as Map;
      expect(data['password'], TelemetryConfig.redactedValue);
      expect(data['note'], TelemetryConfig.redactedValue);
      expect(data['safeField'], 'ok');

      // ignore: deprecated_member_use
      final extra = scrubbed.extra!;
      expect(extra['api_key'], TelemetryConfig.redactedValue);
      expect(extra['verse_text'], TelemetryConfig.redactedValue);
      expect(extra['version'], 'KJV');

      final tags = scrubbed.tags!;
      expect(tags['auth_token'], TelemetryConfig.redactedValue);
      expect(tags['platform'], 'linux');
    });

    test('scrubBreadcrumb redacts sensitive breadcrumb data', () {
      final crumb = Breadcrumb(
        message: 'API call',
        data: {
          'access_token': 'secret',
          'content': 'private note body',
          'book': 'Genesis',
        },
      );

      final scrubbed = TelemetryConfig.scrubBreadcrumb(crumb, Hint());
      expect(scrubbed, isNotNull);
      expect(scrubbed!.data!['access_token'], TelemetryConfig.redactedValue);
      expect(scrubbed.data!['content'], TelemetryConfig.redactedValue);
      expect(scrubbed.data!['book'], 'Genesis');
    });
  });
}
