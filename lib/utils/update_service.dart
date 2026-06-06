import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/models/update_info.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class UpdateService {
  static const String apiBaseUrl = 'https://open-bible-mu.vercel.app';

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

  /// Returns null if no update is available (API returns 200 with null body)
  static Future<UpdateInfo?> fetchUpdateInfo({bool? isBeta = false}) async {
    try {
      final response = await http.get(Uri.parse('$apiUrl&isBeta=$isBeta'));
      if (response.statusCode == 200) {
        // API returns null when no update exists for this platform
        if (response.body == 'null' || response.body.isEmpty) {
          return null;
        }
        return UpdateInfo.fromJson(jsonDecode(response.body));
      } else {
        debugPrint('API error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
    }
    return null;
  }

  static Future<bool> verifyFileHash(
    String filePath,
    String expectedHash,
  ) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final digest = sha256.convert(bytes);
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
    final tempDir = await getTemporaryDirectory();
    final uri = Uri.parse(info.downloadUrl);
    final urlPath = uri.path;
    final fileExt = urlPath.contains('.')
        ? urlPath.substring(urlPath.lastIndexOf('.') + 1)
        : 'bin';
    final localPath = '${tempDir.path}/update_${info.version}.$fileExt';

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(info.downloadUrl));
      final response = await client.send(request);
      final total = response.contentLength;
      int received = 0;
      final file = File(localPath);
      final sink = file.openWrite();
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (total != null) onProgress(received / total);
        }
      } finally {
        await sink.close();
      }
      return localPath;
    } catch (e) {
      debugPrint('Download error: $e');
      return null;
    } finally {
      client.close();
    }
  }
}
