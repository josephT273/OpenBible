import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/font_settings_provider.dart';

class OpenBibileTheme {
  static ThemeData getTheme({
    required bool isDarkMode,
    required FontSettingsProvider fontSettings,
  }) {
    final colorScheme = isDarkMode ? darkColorScheme : lightColorScheme;
    
    return ThemeData(
      brightness: isDarkMode ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      useMaterial3: true,
      textTheme: _buildTextTheme(colorScheme, fontSettings),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontSettings.fontFamily,
          fontSize: fontSettings.fontSize + 2,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary.withValues(alpha: 0.3);
          }
          return colorScheme.surfaceContainerHighest;
        }),
      ),
    );
  }
  
  static TextTheme _buildTextTheme(ColorScheme colorScheme, FontSettingsProvider fontSettings) {
    final baseTextStyle = TextStyle(
      fontFamily: fontSettings.fontFamily,
      fontSize: fontSettings.fontSize,
      fontWeight: fontSettings.fontWeight,
      color: colorScheme.onSurface,
    );
    
    return TextTheme(
      displayLarge: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 20,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.5,
      ),
      displayMedium: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      displaySmall: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
      headlineLarge: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      headlineMedium: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 8,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      headlineSmall: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 6,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleLarge: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 4,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
      ),
      titleMedium: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
      ),
      titleSmall: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      bodyLarge: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize + 1,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
      ),
      bodyMedium: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
      ),
      bodySmall: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize - 2,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
      ),
      labelLarge: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize - 1,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      labelMedium: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize - 2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
      labelSmall: baseTextStyle.copyWith(
        fontSize: fontSettings.fontSize - 3,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );
  }
}

class ThemeProvider extends ChangeNotifier {
  late bool isDarkMode = true;
  late Box settings;

  ThemeProvider() {
    initialize();
  }

  Future<void> initialize() async {
    settings = await Hive.openBox('settings');
    isDarkMode = settings.get("dark", defaultValue: true);
    notifyListeners();
  }

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme(bool isOn) {
    isDarkMode = isOn;
    settings.put("dark", isOn);
    notifyListeners();
  }
}
