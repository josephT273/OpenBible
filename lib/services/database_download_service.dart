import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/models/database_asset.dart';
import 'package:path/path.dart' as p;

class DownloadProgress {
  final DatabaseAsset asset;
  final double fraction;

  const DownloadProgress({required this.asset, required this.fraction});
}

class DatabaseDownloadService {
  static const _allowedHosts = [
    'github.com',
    'objects.githubusercontent.com',
    'githubusercontent.com',
  ];

  static const _maxRetries = 3;
  static const _baseRetryDelayMs = 1000;

  bool _isAllowedUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return _allowedHosts.any((host) => uri.host.contains(host));
    } catch (_) {
      return false;
    }
  }

  Future<void> download({
    required DatabaseAsset asset,
    required String destDir,
    required void Function(DownloadProgress) onProgress,
    required void Function(String? error) onComplete,
    CancellationToken? cancelToken,
  }) async {
    if (!_isAllowedUrl(asset.url)) {
      onComplete('Security: untrusted download host');
      return;
    }

    final partPath = p.join(destDir, '${asset.name}.part');
    final partFile = File(partPath);

    int retries = 0;

    while (retries <= _maxRetries) {
      if (cancelToken?.cancelled == true) {
        onComplete('Download cancelled');
        return;
      }

      try {
        await _doDownload(
          asset: asset,
          partFile: partFile,
          onProgress: onProgress,
          cancelToken: cancelToken,
        );

        onComplete(null);
        return;
      } catch (e) {
        retries++;
        if (retries > _maxRetries || cancelToken?.cancelled == true) {
          onComplete('Download failed after $_maxRetries retries: $e');
          return;
        }
        final delay = _baseRetryDelayMs * pow(2, retries - 1).toInt();
        debugPrint(
          'Retry $retries/$_maxRetries for ${asset.name} in ${delay}ms',
        );
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }

  Future<void> _doDownload({
    required DatabaseAsset asset,
    required File partFile,
    required void Function(DownloadProgress) onProgress,
    CancellationToken? cancelToken,
  }) async {
    int existingBytes = 0;
    if (await partFile.exists()) {
      existingBytes = await partFile.length();
    }

    final headers = <String, String>{};
    if (existingBytes > 0 && existingBytes < asset.size) {
      headers['Range'] = 'bytes=$existingBytes-';
    }

    final request = http.Request('GET', Uri.parse(asset.url))
      ..headers.addAll(headers);

    final response = await http.Client().send(request);

    if (response.statusCode == 200 || response.statusCode == 206) {
      final isPartial = response.statusCode == 206;
      final totalBytes = asset.size;
      int downloadedBytes = isPartial ? existingBytes : 0;

      final sink = partFile.openWrite(
        mode: isPartial ? FileMode.writeOnlyAppend : FileMode.writeOnly,
      );

      try {
        await for (final chunk in response.stream) {
          if (cancelToken?.cancelled == true) {
            await sink.close();
            throw Exception('Cancelled');
          }

          sink.add(chunk);
          downloadedBytes += chunk.length;
          final fraction = totalBytes > 0
              ? downloadedBytes / totalBytes
              : 0.0;

          onProgress(DownloadProgress(
            asset: asset,
            fraction: fraction.clamp(0.0, 1.0),
          ));
        }
      } catch (e) {
        await sink.close();
        rethrow;
      }

      await sink.close();
    } else {
      throw Exception('HTTP ${response.statusCode}');
    }
  }
}

class CancellationToken {
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;
}
