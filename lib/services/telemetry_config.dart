import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Centralized telemetry configuration and PII scrubbing for Sentry.
class TelemetryConfig {
  TelemetryConfig._();

  static const String _defaultDsn =
      'https://11f0604ac023139b0854fd80d6f3dab9@o4511848834138112.ingest.us.sentry.io/4512255981387776';

  static String get sentryDsn =>
      const String.fromEnvironment('SENTRY_DSN', defaultValue: _defaultDsn);

  static bool get sendDefaultPii => false;

  static double get tracesSampleRate => kReleaseMode ? 0.1 : 0.0;

  static double get replaySessionSampleRate => 0.0;

  static double get replayOnErrorSampleRate => 0.0;

  static const Set<String> _sensitiveKeys = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'apikey',
    'api_key',
    'token',
    'access_token',
    'refresh_token',
    'password',
    'secret',
    'note',
    'notes',
    'content',
    'verse',
    'versetext',
    'verse_text',
    'email',
    'user_id',
    'userid',
    'phone',
  };

  static const String redactedValue = '[REDACTED]';

  /// Initializes Sentry with privacy-preserving defaults and data scrubbing.
  static Future<void> initSentry(FutureOr<void> Function() appRunner) async {
    await SentryFlutter.init((options) {
      options.dsn = sentryDsn;
      options.sendDefaultPii = sendDefaultPii;
      options.tracesSampleRate = tracesSampleRate;
      options.replay.sessionSampleRate = replaySessionSampleRate;
      options.replay.onErrorSampleRate = replayOnErrorSampleRate;
      options.beforeSend = scrubEvent;
      options.beforeBreadcrumb = scrubBreadcrumb;
    }, appRunner: appRunner);
  }

  /// Strips PII and sensitive fields from outgoing Sentry events.
  static FutureOr<SentryEvent?> scrubEvent(SentryEvent event, Hint hint) {
    final req = event.request;
    if (req != null) {
      final cleanUrl = _stripUrlQuery(req.url);
      final cleanHeaders = _scrubStringMap(req.headers);
      final cleanData = _scrubDynamic(req.data);
      final uri = cleanUrl != null ? Uri.tryParse(cleanUrl) : null;
      event.request = uri != null
          ? SentryRequest.fromUri(
              uri: uri,
              method: req.method,
              headers: cleanHeaders,
              data: cleanData,
            )
          : SentryRequest(
              url: cleanUrl,
              method: req.method,
              headers: cleanHeaders,
              cookies: null,
              queryString: null,
            );
    }

    event.user = null;
    // ignore: deprecated_member_use
    event.extra = _scrubDynamicMap(event.extra);
    event.tags = _scrubStringMap(event.tags);

    return event;
  }

  /// Strips sensitive keys from Sentry breadcrumbs.
  static Breadcrumb? scrubBreadcrumb(Breadcrumb? breadcrumb, Hint hint) {
    if (breadcrumb == null) return null;
    final data = breadcrumb.data;
    if (data == null || data.isEmpty) return breadcrumb;
    breadcrumb.data = _scrubDynamicMap(data);
    return breadcrumb;
  }

  static bool isSensitiveKey(String key) {
    final normalized = key.toLowerCase().trim();
    if (_sensitiveKeys.contains(normalized)) return true;
    return normalized.contains('token') ||
        normalized.contains('password') ||
        normalized.contains('secret') ||
        normalized.contains('auth') ||
        normalized.contains('cookie');
  }

  static String? _stripUrlQuery(String? url) {
    if (url == null || url.isEmpty) return url;
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    if (!uri.hasQuery && uri.userInfo.isEmpty) return url;
    return uri.replace(query: null, userInfo: '').toString();
  }

  static Map<String, String>? _scrubStringMap(Map<String, String>? map) {
    if (map == null) return null;
    return map.map((key, value) {
      if (isSensitiveKey(key)) {
        return MapEntry(key, redactedValue);
      }
      return MapEntry(key, value);
    });
  }

  static Map<String, dynamic>? _scrubDynamicMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    return map.map((key, value) {
      if (isSensitiveKey(key)) {
        return MapEntry(key, redactedValue);
      }
      return MapEntry(key, _scrubDynamic(value));
    });
  }

  static dynamic _scrubDynamic(dynamic value) {
    if (value is Map<String, dynamic>) {
      return _scrubDynamicMap(value);
    }
    if (value is Map) {
      return value.map((k, v) {
        final keyStr = k.toString();
        if (isSensitiveKey(keyStr)) {
          return MapEntry(keyStr, redactedValue);
        }
        return MapEntry(keyStr, _scrubDynamic(v));
      });
    }
    if (value is List) {
      return value.map(_scrubDynamic).toList();
    }
    return value;
  }
}
