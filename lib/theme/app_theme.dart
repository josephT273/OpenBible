import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme_provider.dart';
import 'package:openbible/theme/theme_presets.dart';
import 'package:provider/provider.dart';

export 'app_theme_data.dart';
export 'app_theme_provider.dart';
export 'app_theme_type.dart';
export 'theme_presets.dart';

extension AppThemeContext on BuildContext {
  AppThemeColors get appThemeColors =>
      Provider.of<AppThemeProvider>(this, listen: false).colors;
  AppThemeProvider get appThemeProvider =>
      Provider.of<AppThemeProvider>(this, listen: false);
}
