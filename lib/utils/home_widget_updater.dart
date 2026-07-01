import 'dart:ui' show Color;
import 'package:home_widget/home_widget.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:flutter/foundation.dart';
import 'package:openbible/theme/theme_presets.dart';

class HomeWidgetUpdater {
  static const String verseTextKey = 'daily_verse_text';
  static const String verseRefKey = 'daily_verse_reference';
  static const String themePrimaryKey = 'widget_theme_primary';
  static const String themeTextPrimaryKey = 'widget_theme_text_primary';
  static const String themeTextSecondaryKey = 'widget_theme_text_secondary';
  static const String themeBackgroundKey = 'widget_theme_background';
  static const String themeDividerKey = 'widget_theme_divider';

  static String _colorToHex(Color c) {
    int r = (c.r * 255).round().clamp(0, 255);
    int g = (c.g * 255).round().clamp(0, 255);
    int b = (c.b * 255).round().clamp(0, 255);
    int a = (c.a * 255).round().clamp(0, 255);
    return '#${a.toRadixString(16).padLeft(2, '0')}${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}';
  }

  static Future<void> update(DailyVerse dailyVerse) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    final verseText = dailyVerse.todayVerse['text'];
    final verseRef = dailyVerse.todayVerse['verse'];

    if (verseText != null && verseRef != null) {
      try {
        await HomeWidget.saveWidgetData<String>(verseTextKey, verseText);
        await HomeWidget.saveWidgetData<String>(verseRefKey, verseRef);
        await HomeWidget.updateWidget(
          name: 'DailyVerseWidgetProvider',
          androidName: 'DailyVerseWidgetProvider',
          iOSName: 'DailyVerseWidget',
        );
      } catch (e) {
        debugPrint('Failed to update home widget: $e');
      }
    }
  }

  static Future<void> updateTheme(AppThemeColors colors) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    try {
      await HomeWidget.saveWidgetData<String>(
        themePrimaryKey, _colorToHex(colors.primary),
      );
      await HomeWidget.saveWidgetData<String>(
        themeTextPrimaryKey, _colorToHex(colors.textPrimary),
      );
      await HomeWidget.saveWidgetData<String>(
        themeTextSecondaryKey, _colorToHex(colors.textSecondary),
      );
      await HomeWidget.saveWidgetData<String>(
        themeBackgroundKey, _colorToHex(colors.background),
      );
      await HomeWidget.saveWidgetData<String>(
        themeDividerKey, _colorToHex(colors.divider),
      );
      await HomeWidget.updateWidget(
        name: 'DailyVerseWidgetProvider',
        androidName: 'DailyVerseWidgetProvider',
        iOSName: 'DailyVerseWidget',
      );
    } catch (e) {
      debugPrint('Failed to update widget theme: $e');
    }
  }
}
