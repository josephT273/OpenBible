import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/models/update_info.dart';
import 'package:openbible/services/download_security.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class UpdateService {
  static const String apiBaseUrl = 'https://open-bible-mu.vercel.app';
  static const Duration _requestTimeout = Duration(seconds: 20);

  static const Set<String> _allowedUpdateHosts = {
    ...DownloadSecurity.defaultAllowedHosts,
    'open-bible-mu.vercel.app',
  };

  static bool isAllowedUpdateUrl(String url) {
    return DownloadSecurity.isAllowedUrl(
      url,
      allowedHosts: _allowedUpdateHosts,
    );
  }

  static String _deviceArch() {
    if (!Platform.isAndroid) return '';
    try {
      final result = Process.runSync('getprop', ['ro.product.cpu.abi']);
      return result.stdout.toString().trim();
    } catch (_) {
      return '';
    }
  }

  static String get apiUrl {
    final platform = Platform
        .operatingSystem; // 'android', 'ios', 'windows', 'linux', 'macos'
    final arch = _deviceArch();
    return '$apiBaseUrl/api/update?platform=$platform'
        '${arch.isNotEmpty ? '&arch=$arch' : ''}';
  }

  static Future<String> getCurrentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  static bool isNewerVersion(String current, String remote) {
    final curParts = current
        .split('+')
        .first
        .split('.')
        .map(int.parse)
        .toList();
    final remParts = remote.split('+').first.split('.').map(int.parse).toList();
    for (int i = 0; i < max(curParts.length, remParts.length); i++) {
      final c = i < curParts.length ? curParts[i] : 0;
      final r = i < remParts.length ? remParts[i] : 0;
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  static bool isValidUpdateInfo(UpdateInfo info) {
    if (info.version.trim().isEmpty) return false;
    if (!isAllowedUpdateUrl(info.downloadUrl)) return false;
    return true;
  }

  /// Returns null if no update is available (API returns 200 with null body)
  static Future<UpdateInfo?> fetchUpdateInfo({bool? isBeta = false}) async {
    final client = http.Client();
    try {
      final response = await client
          .get(Uri.parse('$apiUrl&isBeta=$isBeta'))
          .timeout(_requestTimeout);
      if (response.statusCode == 200) {
        // API returns null when no update exists for this platform
        if (response.body == 'null' || response.body.isEmpty) {
          return null;
        }
        final info = UpdateInfo.fromJson(jsonDecode(response.body));
        if (!isValidUpdateInfo(info)) {
          debugPrint('Rejected invalid update metadata for ${info.version}');
          return null;
        }
        return info;
      } else {
        debugPrint('API error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
    } finally {
      client.close();
    }
    return null;
  }

  static Future<bool> verifyFileHash(
    String filePath,
    String expectedHash,
  ) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;
      final digest = await sha256.bind(file.openRead()).first;
      final cleanExpected = expectedHash
          .trim()
          .replaceAll(RegExp(r'^sha[-\s]?256[:\s]?', caseSensitive: false), '')
          .trim()
          .toLowerCase();
      final actual = digest.toString().toLowerCase();
      if (actual != cleanExpected) {
        debugPrint(
          'Hash mismatch for $filePath\n'
          '  expected: $cleanExpected\n'
          '  actual:   $actual',
        );
      }
      return actual == cleanExpected;
    } catch (e) {
      debugPrint('Hash verification failed: $e');
      return false;
    }
  }

  static Future<String?> downloadUpdate(
    UpdateInfo info, {
    required Function(double) onProgress,
  }) async {
    if (!isValidUpdateInfo(info)) {
      debugPrint('Security: invalid update metadata or untrusted URL');
      return null;
    }

    final tempDir = await getTemporaryDirectory();
    final uri = Uri.parse(info.downloadUrl);
    final urlPath = uri.path;
    final rawExt = urlPath.contains('.')
        ? urlPath.substring(urlPath.lastIndexOf('.') + 1)
        : 'bin';
    final safeExt = rawExt.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final safeVersion = info.version.replaceAll(
      RegExp(r'[^a-zA-Z0-9._+-]'),
      '_',
    );
    final fileName = 'update_$safeVersion.${safeExt.isEmpty ? 'bin' : safeExt}';
    final localPath = DownloadSecurity.resolveSafePath(tempDir.path, fileName);
    final partPath = '$localPath.part';
    final partFile = File(partPath);
    final finalFile = File(localPath);

    final client = http.Client();
    try {
      final response = await DownloadSecurity.sendWithValidatedRedirects(
        client: client,
        initialUri: uri,
        allowedHosts: _allowedUpdateHosts,
      );

      if (response.statusCode != 200) {
        await response.stream.drain<void>();
        debugPrint('Update download failed: HTTP ${response.statusCode}');
        return null;
      }

      if (!DownloadSecurity.isAllowedContentType(
        response.headers['content-type'],
      )) {
        await response.stream.drain<void>();
        debugPrint(
          'Update download rejected content-type: ${response.headers['content-type']}',
        );
        return null;
      }

      final total = response.contentLength;
      if (total != null && total > DownloadSecurity.maxDownloadBytes) {
        await response.stream.drain<void>();
        debugPrint('Update download exceeds max allowed size ($total bytes)');
        return null;
      }

      int received = 0;
      final sink = partFile.openWrite();
      try {
        await for (final chunk in response.stream) {
          received += chunk.length;
          if (received > DownloadSecurity.maxDownloadBytes) {
            throw const SecurityException('Update exceeded maximum size');
          }
          sink.add(chunk);
          if (total != null && total > 0) {
            onProgress((received / total).clamp(0.0, 1.0));
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (info.fileHash.trim().isNotEmpty) {
        final hashValid = await verifyFileHash(partPath, info.fileHash);
        if (!hashValid) {
          if (await partFile.exists()) await partFile.delete();
          return null;
        }
      }

      if (await finalFile.exists()) {
        await finalFile.delete();
      }
      await partFile.rename(localPath);
      return p.normalize(localPath);
    } catch (e) {
      debugPrint('Download error: $e');
      if (await partFile.exists()) {
        try {
          await partFile.delete();
        } catch (_) {}
      }
      return null;
    } finally {
      client.close();
    }
  }
}
