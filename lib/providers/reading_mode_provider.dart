import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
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

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    _isReadingMode = box.get('readingMode', defaultValue: false);
    _hideStatusBar = box.get('readingModeHideStatusBar', defaultValue: false);
    _hideNavigation = box.get('readingModeHideNavigation', defaultValue: false);
    if (_isReadingMode) {
      await WakelockPlus.enable();
    }
    notifyListeners();
  }

  Future<void> toggleReadingMode() async {
    _isReadingMode = !_isReadingMode;
    final box = await Hive.openBox('settings');
    await box.put('readingMode', _isReadingMode);
    if (_isReadingMode) {
      await WakelockPlus.enable();
    } else {
      await WakelockPlus.disable();
    }
    notifyListeners();
  }

  Future<void> setHideStatusBar(bool value) async {
    _hideStatusBar = value;
    final box = await Hive.openBox('settings');
    await box.put('readingModeHideStatusBar', value);
    notifyListeners();
  }

  Future<void> setHideNavigation(bool value) async {
    _hideNavigation = value;
    final box = await Hive.openBox('settings');
    await box.put('readingModeHideNavigation', value);
    notifyListeners();
  }
}
