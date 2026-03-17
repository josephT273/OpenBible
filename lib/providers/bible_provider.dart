import 'package:flutter/foundation.dart';
import 'package:openbible/utils/bible_versions.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:hive_flutter/hive_flutter.dart';

class BibleProvider extends ChangeNotifier {
  List<BibleVersion> _versions = [];
  BibleVersion? _currentVersion;
  bool _isLoading = false;
  String? _error;

  List<BibleVersion> get versions => _versions;
  BibleVersion? get currentVersion => _currentVersion;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadVersions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _versions = await loadBibleVersions();

      final settingsBox = await Hive.openBox("settings");
      final savedVersionId = settingsBox.get("currentVersion") as String?;

      if (savedVersionId != null) {
        _currentVersion = _versions.firstWhere(
          (v) => v.id == savedVersionId,
          orElse: () => _versions.first,
        );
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
}
