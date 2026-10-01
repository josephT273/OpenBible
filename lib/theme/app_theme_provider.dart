import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoThemeData;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/theme/app_theme_data.dart';
import 'package:openbible/theme/app_theme_type.dart';
import 'package:openbible/theme/theme_presets.dart';

class AppThemeProvider extends ChangeNotifier {
  AppThemeType _type = AppThemeType.classicDark;
  late Box _settings;

  AppThemeType get type => _type;
  AppThemeColors get colors => kThemePresets[_type]!;
  ThemeData get themeData => buildThemeData(colors);
  CupertinoThemeData get cupertinoThemeData => buildCupertinoThemeData(colors);

  AppThemeProvider() {
    _init();
  }

  Future<void> _init() async {
    _settings = await Hive.openBox('settings');
    final saved = _settings.get('appTheme');
    if (saved is String) {
      _type = AppThemeType.values.firstWhere(
        (t) => t.name == saved,
        orElse: () => AppThemeType.classicDark,
      );
    }
    notifyListeners();
  }

  void setTheme(AppThemeType type) {
    _type = type;
    _settings.put('appTheme', type.name);
    notifyListeners();
  }
}
