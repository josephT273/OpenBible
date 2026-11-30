import 'package:flutter/foundation.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class ReadingModeProvider extends ChangeNotifier {
  bool _isReadingMode = false;
  bool _hideStatusBar = false;
  bool _hideNavigation = false;

  bool get isReadingMode => _isReadingMode;
  bool get hideStatusBar => _hideStatusBar;
  bool get hideNavigation => _hideNavigation;

  ReadingModeProvider() {
    _loadSettings();
  }

  SettingsService get _settings => SettingsService.instance;

  Future<void> _loadSettings() async {
    _isReadingMode = _settings.getBool('readingMode', false);
    _hideStatusBar = _settings.getBool('readingModeHideStatusBar', false);
    _hideNavigation = _settings.getBool('readingModeHideNavigation', false);
    if (_isReadingMode) {
      await WakelockPlus.enable();
    }
    notifyListeners();
  }

  Future<void> toggleReadingMode() async {
    _isReadingMode = !_isReadingMode;
    await _settings.put('readingMode', _isReadingMode);
    if (_isReadingMode) {
      await WakelockPlus.enable();
    } else {
      await WakelockPlus.disable();
    }
    notifyListeners();
  }

  Future<void> setHideStatusBar(bool value) async {
    _hideStatusBar = value;
    await _settings.put('readingModeHideStatusBar', value);
    notifyListeners();
  }

  Future<void> setHideNavigation(bool value) async {
    _hideNavigation = value;
    await _settings.put('readingModeHideNavigation', value);
    notifyListeners();
  }
}
