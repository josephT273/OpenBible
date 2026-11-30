import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/models/database_asset.dart';
import 'package:openbible/services/database_verification_service.dart';
import 'package:openbible/services/download_security.dart';

class DownloadProgress {
  final DatabaseAsset asset;
  final double fraction;

  const DownloadProgress({required this.asset, required this.fraction});
}

class DatabaseDownloadService {
  static const _maxRetries = 3;
  static const _baseRetryDelayMs = 1000;

  final DatabaseVerificationService _verificationService;
  final http.Client Function()? _clientFactory;

  DatabaseDownloadService({
    DatabaseVerificationService? verificationService,
    http.Client Function()? clientFactory,
  }) : _verificationService =
           verificationService ?? DatabaseVerificationService(),
       _clientFactory = clientFactory;

  bool isAllowedUrl(String url) => DownloadSecurity.isAllowedUrl(url);

  Future<void> download({
    required DatabaseAsset asset,
    required String destDir,
    required void Function(DownloadProgress) onProgress,
    required void Function(String? error) onComplete,
    CancellationToken? cancelToken,
    bool verifyAndInstall = true,
    List<String> requiredTables = const [],
  }) async {
    if (!isAllowedUrl(asset.url)) {
      onComplete('Security: untrusted download host');
      return;
    }

    if (asset.size < 0 || asset.size > DownloadSecurity.maxDownloadBytes) {
      onComplete('Security: asset size exceeds allowed limit');
      return;
    }

    late final String finalPath;
    late final String partPath;
    try {
      finalPath = DownloadSecurity.resolveSafePath(destDir, asset.name);
      partPath = DownloadSecurity.resolveSafePath(
        destDir,
        '${asset.name}.part',
      );
    } on ArgumentError catch (e) {
      onComplete('Security: invalid destination path (${e.message})');
      return;
    }

    final partFile = File(partPath);
    await Directory(destDir).create(recursive: true);

    int retries = 0;

    while (retries <= _maxRetries) {
      if (cancelToken?.cancelled == true) {
        await _cleanupPartFile(partFile);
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

        if (cancelToken?.cancelled == true) {
          await _cleanupPartFile(partFile);
          onComplete('Download cancelled');
          return;
        }

        if (verifyAndInstall) {
          final verification = await _verificationService.verifyFile(
            name: asset.name,
            path: partPath,
            expectedSize: asset.size > 0 ? asset.size : null,
            expectedSha256: asset.sha256,
            requiredTables: requiredTables,
          );

          if (!verification.isValid) {
            await _cleanupPartFile(partFile);
            onComplete(verification.error ?? 'Verification failed');
            return;
          }

          await _atomicInstall(partFile, File(finalPath));
        }

        onComplete(null);
        return;
      } on SecurityException catch (e) {
        await _cleanupPartFile(partFile);
        onComplete(e.toString());
        return;
      } catch (e) {
        if (cancelToken?.cancelled == true) {
          await _cleanupPartFile(partFile);
          onComplete('Download cancelled');
          return;
        }

        retries++;
        if (retries > _maxRetries) {
          await _cleanupPartFile(partFile);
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
      if (asset.size > 0 && existingBytes > asset.size) {
        await _cleanupPartFile(partFile);
        existingBytes = 0;
      }
    }

    final headers = <String, String>{};
    if (existingBytes > 0 && (asset.size == 0 || existingBytes < asset.size)) {
      headers['Range'] = 'bytes=$existingBytes-';
    }

    final client = _clientFactory?.call() ?? http.Client();
    cancelToken?._attachClient(client);

    try {
      final response = await DownloadSecurity.sendWithValidatedRedirects(
        client: client,
        initialUri: Uri.parse(asset.url),
        headers: headers,
      );

      if (response.statusCode != 200 && response.statusCode != 206) {
        await response.stream.drain<void>();
        throw HttpException(
          'Unexpected HTTP status ${response.statusCode}',
          uri: Uri.parse(asset.url),
        );
      }

      final contentType = response.headers['content-type'];
      if (!DownloadSecurity.isAllowedContentType(contentType)) {
        await response.stream.drain<void>();
        throw FormatException('Unexpected content type: $contentType');
      }

      final contentLength = response.contentLength;
      if (contentLength != null &&
          contentLength > DownloadSecurity.maxDownloadBytes) {
        await response.stream.drain<void>();
        throw SecurityException(
          'Response size ($contentLength bytes) exceeds limit.',
        );
      }

      final isPartial = response.statusCode == 206 && existingBytes > 0;
      final totalBytes = asset.size > 0
          ? asset.size
          : (contentLength != null
                ? (isPartial ? existingBytes + contentLength : contentLength)
                : 0);
      int downloadedBytes = isPartial ? existingBytes : 0;

      final sink = partFile.openWrite(
        mode: isPartial ? FileMode.writeOnlyAppend : FileMode.writeOnly,
      );

      try {
        await for (final chunk in response.stream) {
          if (cancelToken?.cancelled == true) {
            throw Exception('Cancelled');
          }

          downloadedBytes += chunk.length;
          if (downloadedBytes > DownloadSecurity.maxDownloadBytes) {
            throw const SecurityException(
              'Download exceeded maximum allowed size.',
            );
          }

          sink.add(chunk);

          if (totalBytes > 0) {
            final fraction = downloadedBytes / totalBytes;
            onProgress(
              DownloadProgress(
                asset: asset,
                fraction: fraction.clamp(0.0, 1.0),
              ),
            );
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
    } finally {
      cancelToken?._detachClient(client);
      client.close();
    }
  }

  Future<void> _atomicInstall(File partFile, File destFile) async {
    try {
      await partFile.rename(destFile.path);
    } on FileSystemException {
      // Fallback for cross-device or Windows locked-target rename edge cases.
      final tempDest = File('${destFile.path}.installing');
      try {
        await partFile.copy(tempDest.path);
        if (await destFile.exists()) {
          await destFile.delete();
        }
        await tempDest.rename(destFile.path);
        await _cleanupPartFile(partFile);
      } catch (_) {
        if (await tempDest.exists()) {
          await tempDest.delete();
        }
        rethrow;
      }
    }
  }

  Future<void> _cleanupPartFile(File partFile) async {
    try {
      if (await partFile.exists()) {
        await partFile.delete();
      }
    } catch (_) {}
  }
}

class CancellationToken {
  bool _cancelled = false;
  final Set<http.Client> _activeClients = {};

  bool get cancelled => _cancelled;

  void _attachClient(http.Client client) {
    if (_cancelled) {
      client.close();
      return;
    }
    _activeClients.add(client);
  }

  void _detachClient(http.Client client) {
    _activeClients.remove(client);
  }

  void cancel() {
    _cancelled = true;
    for (final client in List<http.Client>.from(_activeClients)) {
      try {
        client.close();
      } catch (_) {}
    }
    _activeClients.clear();
  }
}
