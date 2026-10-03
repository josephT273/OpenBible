import 'package:flutter/widgets.dart';
import 'package:openbible/theme/app_theme_provider.dart';
import 'package:openbible/theme/app_theme_type.dart';
import 'package:openbible/theme/theme_presets.dart';
import 'package:provider/provider.dart';

export 'app_theme_data.dart';
export 'app_theme_provider.dart';
export 'app_theme_type.dart';
export 'theme_presets.dart';

extension AppThemeContext on BuildContext {
  AppThemeColors get appThemeColors {
    try {
      return Provider.of<AppThemeProvider>(this, listen: true).colors;
    } catch (_) {
      try {
        return Provider.of<AppThemeProvider>(this, listen: false).colors;
      } catch (_) {
        return kThemePresets[AppThemeType.classicDark]!;
      }
    }
  }

  AppThemeProvider get appThemeProvider {
    try {
      return Provider.of<AppThemeProvider>(this, listen: false);
    } catch (_) {
      return AppThemeProvider();
    }
  }
}
