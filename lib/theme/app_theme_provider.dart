import 'package:flutter/material.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/theme/app_theme_data.dart';
import 'package:openbible/theme/app_theme_type.dart';
import 'package:openbible/theme/theme_presets.dart';

class AppThemeProvider extends ChangeNotifier {
  AppThemeType _type = AppThemeType.classicDark;

  AppThemeType get type => _type;
  AppThemeColors get colors => kThemePresets[_type]!;
  ThemeData get themeData => buildThemeData(colors);

  SettingsService get _settings => SettingsService.instance;

  AppThemeProvider() {
    _init();
  }

  void _init() {
    final saved = _settings.getString('appTheme');
    if (saved != null) {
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
