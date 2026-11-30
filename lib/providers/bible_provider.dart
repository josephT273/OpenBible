import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:openbible/utils/bible_loader.dart';
import 'package:openbible/utils/bible_versions.dart';
import 'package:openbible/services/settings_service.dart';

class BibleProvider extends ChangeNotifier {
  List<BibleVersion> _versions = [];
  BibleVersion? _currentVersion;
  int? _currentBookId;
  String? _currentBookName;
  bool _isLoading = false;
  String? _error;

  List<BibleVersion> get versions => _versions;
  BibleVersion? get currentVersion => _currentVersion;
  int? get currentBookId => _currentBookId;
  String? get currentBookName => _currentBookName;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setCurrentBook(int bookId, String bookName) {
    if (_currentBookId == bookId && _currentBookName == bookName) return;
    _currentBookId = bookId;
    _currentBookName = bookName;
    notifyListeners();
  }

  bool _hasDownloadedBibles = false;
  VoidCallback? onVersionChanged;
  bool get hasDownloadedBibles => _hasDownloadedBibles;

  Map<String, dynamic>? _pendingNavigation;
  Map<String, dynamic>? get pendingNavigation => _pendingNavigation;

  bool _switchToBibleTab = false;
  bool get switchToBibleTab => _switchToBibleTab;

  void triggerNavigation(int bookId, int chapter, String? verse) {
    _pendingNavigation = {'bookId': bookId, 'chapter': chapter, 'verse': verse};
    _switchToBibleTab = true;
    notifyListeners();
  }

  void navigateToVerse({
    required String book,
    required int chapter,
    String? verse,
  }) {
    _pendingNavigation = {'book': book, 'chapter': chapter, 'verse': verse};
    _switchToBibleTab = true;
    notifyListeners();
  }

  void clearPendingNavigation() {
    _pendingNavigation = null;
    _switchToBibleTab = false;
  }

  BibleVersion _fallbackVersion() {
    return BibleVersion(
      id: 'kjv',
      name: 'King James Version',
      description: 'King James Version',
      language: 'en',
      file: 'KJV.sqlite',
      coverImage: '',
    );
  }

  BibleVersion getDefaultSplitA() {
    if (_currentVersion != null) return _currentVersion!;
    if (_versions.isNotEmpty) return _versions.first;
    return _fallbackVersion();
  }

  BibleVersion getDefaultSplitB() {
    if (_versions.isEmpty) return _fallbackVersion();
    if (_versions.length == 1) return _versions.first;

    final current = _currentVersion ?? _versions.first;
    final others = _versions.where((v) => v.id != current.id).toList();

    return others.isNotEmpty ? others.first : _versions.first;
  }

  Future<void> loadVersions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Copy default bibles from assets on first launch
      await _copyDefaultBibles();

      // Use BibleLoader to get downloaded bibles
      final loader = BibleLoader();
      try {
        _versions = await loader.getDownloadedBibles();
      } finally {
        loader.close();
      }

      final settings = SettingsService.instance;
      final savedVersionId = settings.getString("currentVersion");
      final savedVersionFile = settings.getString("lastVersion");

      _hasDownloadedBibles = _versions.isNotEmpty;

      if (savedVersionId != null &&
          _versions.any((v) => v.id == savedVersionId)) {
        _currentVersion = _versions.firstWhere((v) => v.id == savedVersionId);
      } else if (savedVersionFile != null &&
          _versions.any((v) => v.file == savedVersionFile)) {
        _currentVersion = _versions.firstWhere(
          (v) => v.file == savedVersionFile,
        );
      } else if (_versions.isNotEmpty) {
        _currentVersion = _versions.first;
        await setCurrentVersion(_currentVersion!);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _copyDefaultBibles() async {
    final loader = BibleLoader();
    late final Directory directory;
    try {
      directory = await loader.getBibleDirPublic();
    } finally {
      loader.close();
    }

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    await _copyAsset(
      directory,
      'assets/bible/amharic_daily.sqlite',
      'amharic_daily.sqlite',
    );
    await _copyAsset(directory, 'assets/bible/KJV.sqlite', 'KJV.sqlite');
    await _copyAsset(
      directory,
      'assets/verse/daily_verses.sqlite',
      'daily_verses.sqlite',
    );
  }

  Future<void> _copyAsset(
    Directory dir,
    String assetPath,
    String fileName,
  ) async {
    final targetFile = File('${dir.path}/$fileName');
    if (await targetFile.exists()) return;
    try {
      final byteData = await rootBundle.load(assetPath);
      await targetFile.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
      );
    } catch (e) {
      debugPrint('Error copying $fileName: $e');
    }
  }

  Future<void> setCurrentVersion(BibleVersion version) async {
    _currentVersion = version;

    final settings = SettingsService.instance;
    await settings.put("currentVersion", version.id);
    await settings.put("lastVersion", version.file);

    notifyListeners();

    // Notify listeners that version changed
    onVersionChanged?.call();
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

    // Retain currently selected book and chapter when switching Bible versions
    final settings = SettingsService.instance;
    final currentBook = settings.get("lastBook");
    final currentChapter = settings.getInt("lastChapter", 1);

    if (currentBook != null) {
      await settings.put("lastBook", currentBook);
      await settings.put("lastBook_${version.file}", currentBook);
    }
    await settings.put("lastChapter", currentChapter);
    await settings.put("lastChapter_${version.file}", currentChapter);
    await settings.put("lastVersion", version.file);

    await setCurrentVersion(version);
  }
}
