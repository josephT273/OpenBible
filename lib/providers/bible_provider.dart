import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:openbible/utils/bible_versions.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/pages/bible_manager_screen.dart';
import 'package:path/path.dart' as p;

class BibleProvider extends ChangeNotifier {
  List<BibleVersion> _versions = [];
  BibleVersion? _currentVersion;
  bool _isLoading = false;
  String? _error;

  List<BibleVersion> get versions => _versions;
  BibleVersion? get currentVersion => _currentVersion;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool _hasDownloadedBibles = false;
  bool get hasDownloadedBibles => _hasDownloadedBibles;

  Future<void> loadVersions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Copy default bibles from assets on first launch
      await _copyDefaultBibles();

      _versions = await loadBibleVersions();

      final settingsBox = await Hive.openBox("settings");
      final savedVersionId = settingsBox.get("currentVersion") as String?;

      // Check which ones are downloaded
      final repo = BibleRepository();
      List<BibleVersion> downloadedVersions = [];
      for (var v in _versions) {
        if (await repo.isBibleDownloaded(v.file)) {
          downloadedVersions.add(v);
        }
      }

      _hasDownloadedBibles = downloadedVersions.isNotEmpty;

      if (savedVersionId != null && downloadedVersions.any((v) => v.id == savedVersionId)) {
        _currentVersion = downloadedVersions.firstWhere((v) => v.id == savedVersionId);
      } else if (downloadedVersions.isNotEmpty) {
        // Prioritize AMH.sqlite as default
        final amhVersion = downloadedVersions.where((v) => v.file == 'AMH.sqlite').toList();
        if (amhVersion.isNotEmpty) {
          _currentVersion = amhVersion.first;
        } else {
          _currentVersion = downloadedVersions.first;
        }
        await setCurrentVersion(_currentVersion!);
      } else if (_versions.isNotEmpty) {
        _currentVersion = _versions.first;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _copyDefaultBibles() async {
    final directory = Directory(p.join(
      Platform.environment['HOME'] ?? 
          Platform.environment['USERPROFILE'] ?? 
          '.',
      '.openbible',
    ));

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final defaultBibles = [
      {'asset': 'assets/bible/AMH.sqlite', 'file': 'AMH.sqlite'},
      {'asset': 'assets/bible/amharic_daily.sqlite', 'file': 'amharic_daily.sqlite'},
    ];

    for (final bible in defaultBibles) {
      final targetPath = p.join(directory.path, bible['file']!);
      final targetFile = File(targetPath);

      if (!await targetFile.exists()) {
        try {
          final byteData = await rootBundle.load(bible['asset']!);
          await targetFile.writeAsBytes(byteData.buffer.asUint8List());
        } catch (e) {
          debugPrint('Error copying ${bible['file']}: $e');
        }
      }
    }
  }

  Future<void> setCurrentVersion(BibleVersion version) async {
    _currentVersion = version;

    final settingsBox = await Hive.openBox("settings");
    await settingsBox.put("currentVersion", version.id);

    notifyListeners();
  }

  BibleVersion? getVersionById(String id) {
    try {
      return _versions.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> changeBibleVersion(String file) async {
    BibleVersion? version;
    try {
      version = _versions.firstWhere((v) => v.file == file);
    } catch (e) {
      version = BibleVersion(
        id: file.replaceAll('.sqlite', ''),
        name: file.replaceAll('.sqlite', '').toUpperCase(),
        description: '',
        language: '',
        file: file,
        coverImage: '',
      );
    }
    
    // Initialize reading progress for this new version if not already set
    final settingsBox = await Hive.openBox("settings");
    if (!settingsBox.containsKey("lastBook_${version.file}")) {
      await settingsBox.put("lastBook_${version.file}", "");
    }
    
    // Always update the global pointers to this version's last known state
    String lastBook = settingsBox.get("lastBook_${version.file}") as String? ?? "";
    await settingsBox.put("lastBook", lastBook);
    await settingsBox.put("lastChapter", 1); // We can default chapter to 1 or load if we saved it per version. For now, chapter 1.
    await settingsBox.put("lastVersion", version.file);
    
    await setCurrentVersion(version);
  }
}
