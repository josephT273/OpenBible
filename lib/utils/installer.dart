import 'dart:async';
import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

class InstallException implements Exception {
  final String message;
  InstallException(this.message);
  @override
  String toString() => message;
}

class PlatformInstaller {
  /// Number of seconds to wait before the current process exits,
  /// giving the updater script time to start watching.
  static const int _exitDelaySec = 3;

  static Future<void> installUpdate(String downloadedPath) async {
    final file = File(downloadedPath);
    if (!await file.exists() || await file.length() <= 0) {
      throw InstallException('Update package is missing or empty.');
    }

    if (Platform.isWindows) {
      await _installWindows(downloadedPath);
    } else if (Platform.isAndroid) {
      await _installAndroid(downloadedPath);
    } else if (Platform.isLinux) {
      await _installLinux(downloadedPath);
    } else if (Platform.isMacOS) {
      await _installMacOS(downloadedPath);
    }
  }

  // ---------- Windows ----------
  static Future<void> _installWindows(String setupPath) async {
    // The downloaded file is an installer/setup — just launch it and exit.
    // The installer handles closing the old app, installing, and relaunching.
    await Process.start(setupPath, [], mode: ProcessStartMode.detached);
    await Future.delayed(Duration(seconds: 2));
    exit(0);
  }

  // ---------- Android ----------
  static Future<void> _installAndroid(String apkPath) async {
    // Try system package installer via pm command first
    try {
      final result = await Process.run('pm', ['install', '-r', apkPath]);
      if (result.exitCode == 0) {
        // Success — Android will handle installation in the background
        return;
      }
    } catch (_) {}

    // Fallback: request permission and use OpenFile / intent
    final installGranted = await Permission.requestInstallPackages
        .request()
        .isGranted;
    if (!installGranted) {
      throw InstallException(
        'Install permission denied. Enable "Install unknown apps" in settings.',
      );
    }

    final result = await OpenFile.open(apkPath);
    if (result.type != ResultType.done) {
      await Process.run('am', [
        'start',
        '-a',
        'android.intent.action.VIEW',
        '-d',
        Uri.file(apkPath).toString(),
        '-t',
        'application/vnd.android.package-archive',
      ]);
    }
  }

  // ---------- Linux ----------
  static Future<void> _installLinux(String filePath) async {
    if (_isAppImage(filePath)) {
      await _installLinuxAppImage(filePath);
    } else {
      await _installLinuxZip(filePath);
    }
  }

  /// Detects AppImage by extension or by ELF magic bytes.
  static bool _isAppImage(String path) {
    if (path.endsWith('.AppImage')) return true;
    try {
      final file = File(path);
      if (!file.existsSync() || file.statSync().size < 64) return false;
      final bytes = file.openSync(mode: FileMode.read);
      try {
        final header = bytes.readSync(64);
        return header.length >= 64 &&
            header[0] == 0x7f &&
            header[1] == 0x45 && // E
            header[2] == 0x4c && // L
            header[3] == 0x46; // F
      } finally {
        bytes.close();
      }
    } catch (_) {
      return false;
    }
  }

  static Future<void> _installLinuxAppImage(String appImagePath) async {
    final home = Platform.environment['HOME'] ?? '/tmp';
    final binDir = Directory('$home/.local/bin');
    if (!binDir.existsSync()) binDir.createSync(recursive: true);

    final appsDir = Directory('$home/.local/share/applications');
    if (!appsDir.existsSync()) appsDir.createSync(recursive: true);

    final iconDir = Directory('$home/.local/share/icons/hicolor/256x256/apps');
    if (!iconDir.existsSync()) iconDir.createSync(recursive: true);

    final installPath = '${binDir.path}/OpenBible.AppImage';
    final stagingPath = '$installPath.new';
    final backupPath = '$installPath.old';

    // Stage and validate the new AppImage before replacing the current install.
    await File(appImagePath).copy(stagingPath);
    await Process.run('chmod', ['+x', stagingPath]);

    final tempDir = await Directory.systemTemp.createTemp('openbible_');
    final extractDir = '${tempDir.path}/squashfs-root';

    try {
      final extractResult = await Process.run(stagingPath, [
        '--appimage-extract',
      ], workingDirectory: tempDir.path);
      if (extractResult.exitCode != 0) {
        throw InstallException(
          'Failed to verify AppImage package: ${extractResult.stderr}',
        );
      }

      // Install icon
      final extractedIcon = File('$extractDir/openbible.png');
      final iconDest = '${iconDir.path}/openbible.png';
      if (extractedIcon.existsSync()) {
        await extractedIcon.copy(iconDest);
      }

      // Install .desktop file, ensuring Exec points to the installed AppImage
      final extractedDesktop = File('$extractDir/openbible.desktop');
      String desktopContent;
      if (extractedDesktop.existsSync()) {
        desktopContent = await extractedDesktop.readAsString();
      } else {
        desktopContent =
            '''[Desktop Entry]
Name=OpenBible
Comment=OpenBible – Bible application
Exec=$installPath
Icon=openbible
Terminal=false
Type=Application
Categories=Education;
''';
      }
      desktopContent = desktopContent.replaceAll(
        RegExp(r'^Exec=.*', multiLine: true),
        'Exec=$installPath',
      );
      desktopContent = desktopContent.replaceAll(
        RegExp(r'^Icon=.*', multiLine: true),
        'Icon=openbible',
      );
      await File(
        '${appsDir.path}/openbible.desktop',
      ).writeAsString(desktopContent);
    } catch (e) {
      if (File(stagingPath).existsSync()) {
        File(stagingPath).deleteSync();
      }
      rethrow;
    } finally {
      if (Directory(extractDir).existsSync()) {
        Directory(extractDir).deleteSync(recursive: true);
      }
      await tempDir.delete(recursive: true);
    }

    // Swap old install -> backup, staging -> installPath (with rollback on error)
    final oldFile = File(installPath);
    final backupFile = File(backupPath);
    if (backupFile.existsSync()) {
      backupFile.deleteSync();
    }
    if (oldFile.existsSync()) {
      oldFile.renameSync(backupPath);
    }

    try {
      File(stagingPath).renameSync(installPath);
      if (File(appImagePath).existsSync()) {
        await File(appImagePath).delete();
      }
      await Process.start(installPath, [], mode: ProcessStartMode.detached);
      if (backupFile.existsSync()) {
        backupFile.deleteSync();
      }
    } catch (e) {
      if (File(installPath).existsSync()) {
        File(installPath).deleteSync();
      }
      if (backupFile.existsSync()) {
        backupFile.renameSync(installPath);
      }
      rethrow;
    }

    await Future.delayed(Duration(seconds: _exitDelaySec));
    exit(0);
  }

  static Future<void> _installLinuxZip(String zipPath) async {
    final home = Platform.environment['HOME'] ?? '/tmp';
    final installDir = Directory('$home/.local/share/openbible');
    final stagingDir = Directory('${installDir.path}.staging');
    final backupDir = Directory('${installDir.path}.backup');

    if (stagingDir.existsSync()) {
      stagingDir.deleteSync(recursive: true);
    }
    stagingDir.createSync(recursive: true);

    try {
      // Check zip entries for path traversal (Zip Slip) before extraction.
      final listResult = await Process.run('unzip', ['-Z1', zipPath]);
      if (listResult.exitCode == 0) {
        final entries = listResult.stdout.toString().split('\n');
        final canonStaging = p.canonicalize(stagingDir.path);
        for (final entry in entries) {
          final trimmed = entry.trim();
          if (trimmed.isEmpty) continue;
          if (p.isAbsolute(trimmed) || trimmed.contains('..')) {
            throw InstallException('Unsafe archive entry: $trimmed');
          }
          final target = p.canonicalize(p.join(canonStaging, trimmed));
          if (!p.isWithin(canonStaging, target) && target != canonStaging) {
            throw InstallException('Archive path traversal detected: $trimmed');
          }
        }
      }

      final result = await Process.run('unzip', [
        '-o',
        zipPath,
        '-d',
        stagingDir.path,
      ]);
      if (result.exitCode != 0) {
        throw InstallException('Extraction failed: ${result.stderr}');
      }

      final stagedBin = _findLinuxBinary(stagingDir.path);
      if (stagedBin == null) {
        throw InstallException(
          'Could not find openbible executable after extraction',
        );
      }
      await Process.run('chmod', ['+x', stagedBin]);

      // Swap with rollback support
      if (backupDir.existsSync()) {
        backupDir.deleteSync(recursive: true);
      }
      if (installDir.existsSync()) {
        installDir.renameSync(backupDir.path);
      }

      try {
        stagingDir.renameSync(installDir.path);
        final installedBin = _findLinuxBinary(installDir.path)!;
        await Process.start(installedBin, [], mode: ProcessStartMode.detached);
        if (File(zipPath).existsSync()) {
          File(zipPath).deleteSync();
        }
        if (backupDir.existsSync()) {
          backupDir.deleteSync(recursive: true);
        }
      } catch (e) {
        if (installDir.existsSync()) {
          installDir.deleteSync(recursive: true);
        }
        if (backupDir.existsSync()) {
          backupDir.renameSync(installDir.path);
        }
        rethrow;
      }
    } finally {
      if (stagingDir.existsSync()) {
        stagingDir.deleteSync(recursive: true);
      }
    }

    await Future.delayed(Duration(seconds: _exitDelaySec));
    exit(0);
  }

  static String? _findLinuxBinary(String dir) {
    const candidates = ['openbible', 'bundle/openbible'];
    for (final rel in candidates) {
      final path = '$dir/$rel';
      if (File(path).existsSync()) return path;
    }
    return null;
  }

  // ---------- macOS ----------
  static Future<void> _installMacOS(String newAppPath) async {
    final appName = newAppPath
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll('.app', '');
    final tempDir = await Directory.systemTemp.createTemp();
    final scriptPath = '${tempDir.path}/updater.sh';
    final scriptContent =
        '''#!/bin/bash
sleep 3
while pgrep -x "$appName"; do sleep 1; done
rm -rf "/Applications/$appName.app"
mv "\$1" "/Applications/$appName.app"
open "/Applications/$appName.app"''';
    await File(scriptPath).writeAsString(scriptContent);
    await Process.run('chmod', ['+x', scriptPath]);
    // Launch script detached so it survives our exit
    await Process.start(scriptPath, [
      newAppPath,
    ], mode: ProcessStartMode.detached);
    await Future.delayed(Duration(seconds: _exitDelaySec));
    exit(0);
  }
}
