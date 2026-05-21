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
    const scriptContent = r'''
param($currentExe, $newExe, $launchExe)
Start-Sleep -Seconds 2
while (Get-Process -Name "my_app" -ErrorAction SilentlyContinue) { Start-Sleep -Seconds 1 }
Copy-Item -Path $newExe -Destination $currentExe -Force
Start-Process $launchExe
Remove-Item $newExe -Force
''';
    await File(scriptPath).writeAsString(scriptContent);
    await Process.run('powershell', [
      '-ExecutionPolicy',
      'Bypass',
      '-File',
      scriptPath,
      '-currentExe',
      currentExe,
      '-newExe',
      newExePath,
      '-launchExe',
      currentExe,
    ]);
    exit(0);
  }

  // ---------- Android ----------
  static Future<void> _installAndroid(String apkPath) async {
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
        'file://$apkPath',
        '-t',
        'application/vnd.android.package-archive',
      ]);
    }
  }

  // ---------- Linux ----------
  static Future<void> _installLinux(String zipPath) async {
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
    await Process.start(binPath, []);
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
    final tempDir = await Directory.systemTemp.createTemp();
    final scriptPath = '${tempDir.path}/updater.sh';
    const scriptContent = '''#!/bin/bash
sleep 2
while pgrep -x "MyApp"; do sleep 1; done
rm -rf "/Applications/MyApp.app"
mv "\$1" "/Applications/MyApp.app"
open "/Applications/MyApp.app"''';
    await File(scriptPath).writeAsString(scriptContent);
    await Process.run('chmod', ['+x', scriptPath]);
    await Process.run(scriptPath, [newAppPath]);
    exit(0);
  }
}
