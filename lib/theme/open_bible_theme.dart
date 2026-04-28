import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/theme/colors.dart';

class OpenBibleTheme {
  static CupertinoThemeData getTheme({required bool isDarkMode}) {
    return CupertinoThemeData(
      brightness: isDarkMode ? Brightness.dark : Brightness.light,
      primaryColor: isDarkMode ? kDarkPrimary : kLightPrimary,
      primaryContrastingColor: isDarkMode ? kDarkOnPrimary : kLightOnPrimary,
      scaffoldBackgroundColor: isDarkMode ? kDarkSurface : kLightSurface,
      barBackgroundColor: isDarkMode ? kDarkSurface : kLightSurface,
      textTheme: CupertinoTextThemeData(
        primaryColor: isDarkMode ? kDarkPrimary : kLightPrimary,
        textStyle: TextStyle(
          inherit: false,
          color: isDarkMode ? kDarkOnSurface : kLightOnSurface,
          fontSize: 16,
          decoration: TextDecoration.none,
        ),
        navTitleTextStyle: TextStyle(
          inherit: false,
          color: isDarkMode ? kDarkOnSurface : kLightOnSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.none,
        ),
        navLargeTitleTextStyle: TextStyle(
          inherit: false,
          color: isDarkMode ? kDarkOnSurface : kLightOnSurface,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
        ),
        actionTextStyle: TextStyle(
          inherit: false,
          color: isDarkMode ? kDarkPrimary : kLightPrimary,
          fontSize: 16,
          decoration: TextDecoration.none,
        ),
        tabLabelTextStyle: TextStyle(
          inherit: false,
          color: isDarkMode ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant,
          fontSize: 10,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

class ThemeProvider extends ChangeNotifier {
  bool isDarkMode = true;
  late Box settings;

  ThemeProvider() {
    initialize();
  }

  Future<void> initialize() async {
    settings = await Hive.openBox('settings');
    isDarkMode = settings.get("dark", defaultValue: true);
    notifyListeners();
  }

  void toggleTheme(bool isOn) {
    isDarkMode = isOn;
    settings.put("dark", isOn);
    notifyListeners();
  }
}
