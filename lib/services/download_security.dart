import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Security helpers for validating download URLs, redirects, and file paths.
class DownloadSecurity {
  DownloadSecurity._();

  static const Set<String> defaultAllowedHosts = {
    'github.com',
    'api.github.com',
    'raw.githubusercontent.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
  };

  static const Set<String> defaultAllowedSubdomainRoots = {
    'github.com',
    'githubusercontent.com',
  };

  /// Maximum allowed download size (512 MiB).
  static const int maxDownloadBytes = 512 * 1024 * 1024;

  /// Maximum number of HTTP redirects to follow.
  static const int maxRedirects = 5;

  static const Set<String> _rejectedContentTypes = {
    'text/html',
    'application/xhtml+xml',
    'text/plain',
    'application/json',
    'application/xml',
    'text/xml',
  };

  /// Validates that [url] uses HTTPS and targets an exact allowed host or subdomain.
  static bool isAllowedUrl(
    String url, {
    Set<String> allowedHosts = defaultAllowedHosts,
    Set<String> allowedSubdomainRoots = defaultAllowedSubdomainRoots,
  }) {
    if (url.trim().isEmpty) return false;
    final Uri? uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return false;
    if (uri.scheme.toLowerCase() != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;

    final host = uri.host.toLowerCase();
    if (host.isEmpty) return false;

    if (allowedHosts.contains(host)) return true;

    for (final root in allowedSubdomainRoots) {
      final normalizedRoot = root.toLowerCase();
      if (host == normalizedRoot || host.endsWith('.$normalizedRoot')) {
        return true;
      }
    }

    return false;
  }

  /// Validates a single-segment filename against path traversal and unsafe characters.
  static String sanitizeFileName(String fileName, {String? requiredExtension}) {
    final trimmed = fileName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('File name cannot be empty.');
    }
    if (trimmed.contains('\x00') ||
        trimmed.contains('/') ||
        trimmed.contains('\\') ||
        trimmed.contains('..')) {
      throw ArgumentError('Unsafe file name: $fileName');
    }
    if (p.basename(trimmed) != trimmed) {
      throw ArgumentError(
        'File name must not contain directory segments: $fileName',
      );
    }
    if (requiredExtension != null &&
        !trimmed.toLowerCase().endsWith(requiredExtension.toLowerCase())) {
      throw ArgumentError(
        'File name "$fileName" must end with $requiredExtension.',
      );
    }
    return trimmed;
  }

  /// Resolves [fileName] inside [destDir] and ensures it stays strictly within [destDir].
  static String resolveSafePath(
    String destDir,
    String fileName, {
    String? requiredExtension,
  }) {
    final safeName = sanitizeFileName(
      fileName,
      requiredExtension: requiredExtension,
    );
    final canonicalDir = p.canonicalize(destDir);
    final candidate = p.canonicalize(p.join(canonicalDir, safeName));
    if (!p.isWithin(canonicalDir, candidate)) {
      throw ArgumentError('Path traversal detected for "$fileName".');
    }
    return candidate;
  }

  /// Returns true if [contentType] is acceptable for a binary database download.
  static bool isAllowedContentType(String? contentType) {
    if (contentType == null || contentType.trim().isEmpty) return true;
    final mediaType = contentType.split(';').first.trim().toLowerCase();
    if (mediaType.isEmpty) return true;
    return !_rejectedContentTypes.contains(mediaType);
  }

  /// Sends a GET request while validating every redirect destination against [isAllowedUrl].
  static Future<http.StreamedResponse> sendWithValidatedRedirects({
    required http.Client client,
    required Uri initialUri,
    Map<String, String> headers = const {},
    int maxHops = maxRedirects,
    Duration timeout = const Duration(seconds: 30),
    Set<String> allowedHosts = defaultAllowedHosts,
    Set<String> allowedSubdomainRoots = defaultAllowedSubdomainRoots,
  }) async {
    Uri currentUri = initialUri;

    for (int hop = 0; hop <= maxHops; hop++) {
      if (!isAllowedUrl(
        currentUri.toString(),
        allowedHosts: allowedHosts,
        allowedSubdomainRoots: allowedSubdomainRoots,
      )) {
        throw SecurityException('Untrusted download host: ${currentUri.host}');
      }

      final request = http.Request('GET', currentUri)
        ..followRedirects = false
        ..headers.addAll(headers);

      final response = await client.send(request).timeout(timeout);

      if (_isRedirectStatus(response.statusCode)) {
        final location = response.headers['location'];
        // Drain redirect body before following or throwing.
        await response.stream.drain<void>();

        if (location == null || location.trim().isEmpty) {
          throw SecurityException(
            'Redirect (${response.statusCode}) missing Location header.',
          );
        }

        final nextUri = currentUri.resolve(location.trim());
        if (!isAllowedUrl(
          nextUri.toString(),
          allowedHosts: allowedHosts,
          allowedSubdomainRoots: allowedSubdomainRoots,
        )) {
          throw SecurityException(
            'Blocked redirect to untrusted URL: ${nextUri.scheme}://${nextUri.host}',
          );
        }

        currentUri = nextUri;
        continue;
      }

      return response;
    }

    throw SecurityException('Too many redirects (>$maxHops).');
  }

  static bool _isRedirectStatus(int statusCode) {
    return statusCode == 301 ||
        statusCode == 302 ||
        statusCode == 303 ||
        statusCode == 307 ||
        statusCode == 308;
  }
}

class SecurityException implements Exception {
  final String message;
  const SecurityException(this.message);

  @override
  String toString() => 'SecurityException: $message';
}
