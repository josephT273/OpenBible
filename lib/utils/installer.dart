import 'dart:async';
import 'dart:io';
import 'package:open_file/open_file.dart';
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
  static Future<void> _installWindows(String newExePath) async {
    final currentExe = Platform.resolvedExecutable;
    final tempDir = await Directory.systemTemp.createTemp();
    final scriptPath = '${tempDir.path}/updater.ps1';
    // Use the actual executable name (without path) for process detection
    final exeName = currentExe.split(RegExp(r'[/\\]')).last.replaceAll('.exe', '');
    final scriptContent = r'''
param($currentExe, $newExe, $launchExe, $exeName)
Start-Sleep -Seconds 3
while (Get-Process -Name $exeName -ErrorAction SilentlyContinue) { Start-Sleep -Seconds 1 }
Copy-Item -Path $newExe -Destination $currentExe -Force
Start-Process $launchExe
Remove-Item $newExe -Force
Remove-Item $launchExe -Force
''';
    await File(scriptPath).writeAsString(scriptContent);
    // Launch script detached so it survives our exit
    await Process.start('powershell', [
      '-ExecutionPolicy',
      'Bypass',
      '-WindowStyle', 'Hidden',
      '-File',
      scriptPath,
      '-currentExe', currentExe,
      '-newExe', newExePath,
      '-launchExe', currentExe,
      '-exeName', exeName,
    ]);
    await Future.delayed(Duration(seconds: _exitDelaySec));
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
    final installGranted =
        await Permission.requestInstallPackages.request().isGranted;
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
            header[3] == 0x46;  // F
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

    // Make executable
    await Process.run('chmod', ['+x', appImagePath]);

    // Rename old install out of the way first (avoids ETXTBUSY since it's running)
    final oldFile = File(installPath);
    if (oldFile.existsSync()) {
      oldFile.renameSync(installPath + '.old');
    }

    // Copy new AppImage to install location (path is now free)
    await File(appImagePath).copy(installPath);

    // Remove downloaded file
    await File(appImagePath).delete();

    // Clean up old backup
    final backup = File(installPath + '.old');
    if (backup.existsSync()) {
      backup.deleteSync();
    }

    // Extract icon + .desktop from the AppImage into a temp directory
    final tempDir = await Directory.systemTemp.createTemp('openbible_');
    final extractDir = '${tempDir.path}/squashfs-root';

    try {
      await Process.run(
        installPath,
        ['--appimage-extract'],
        workingDirectory: tempDir.path,
      );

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
        desktopContent = '''[Desktop Entry]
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
      await File('${appsDir.path}/openbible.desktop').writeAsString(desktopContent);
    } finally {
      // Clean up extracted files
      if (Directory(extractDir).existsSync()) {
        Directory(extractDir).deleteSync(recursive: true);
      }
      await tempDir.delete(recursive: true);
    }

    // Launch new version
    await Process.start(installPath, [], mode: ProcessStartMode.detached);
    await Future.delayed(Duration(seconds: _exitDelaySec));
    exit(0);
  }

  static Future<void> _installLinuxZip(String zipPath) async {
    final home = Platform.environment['HOME'] ?? '/tmp';
    final installDir = Directory('$home/.local/share/openbible');

    if (!installDir.existsSync()) {
      installDir.createSync(recursive: true);
    }

    // Wipe old contents
    for (final entry in installDir.listSync()) {
      if (entry is Directory) {
        entry.deleteSync(recursive: true);
      } else {
        entry.deleteSync();
      }
    }

    // Extract zip into install dir
    final result = await Process.run('unzip', ['-o', zipPath, '-d', installDir.path]);
    if (result.exitCode != 0) {
      throw Exception('Extraction failed: ${result.stderr}');
    }

    // Clean up downloaded zip
    File(zipPath).deleteSync();

    // Locate binary (try flat layout first, then bundle/ subdir)
    final binPath = _findLinuxBinary(installDir.path);
    if (binPath == null) {
      throw Exception('Could not find openbible executable after extraction');
    }

    await Process.run('chmod', ['+x', binPath]);
    // Start new process detached so it survives our exit
    await Process.start(binPath, [], mode: ProcessStartMode.detached);
    await Future.delayed(Duration(seconds: _exitDelaySec));
    exit(0);
  }

  static String? _findLinuxBinary(String dir) {
    const candidates = [
      'openbible',
      'bundle/openbible',
    ];
    for (final rel in candidates) {
      final path = '$dir/$rel';
      if (File(path).existsSync()) return path;
    }
    return null;
  }

  // ---------- macOS ----------
  static Future<void> _installMacOS(String newAppPath) async {
    final appName = newAppPath.split(RegExp(r'[/\\]')).last.replaceAll('.app', '');
    final tempDir = await Directory.systemTemp.createTemp();
    final scriptPath = '${tempDir.path}/updater.sh';
    final scriptContent = '''#!/bin/bash
sleep 3
while pgrep -x "$appName"; do sleep 1; done
rm -rf "/Applications/$appName.app"
mv "\$1" "/Applications/$appName.app"
open "/Applications/$appName.app"''';
    await File(scriptPath).writeAsString(scriptContent);
    await Process.run('chmod', ['+x', scriptPath]);
    // Launch script detached so it survives our exit
    await Process.start(scriptPath, [newAppPath], mode: ProcessStartMode.detached);
    await Future.delayed(Duration(seconds: _exitDelaySec));
    exit(0);
  }
}
