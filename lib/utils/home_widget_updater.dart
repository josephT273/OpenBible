import 'package:home_widget/home_widget.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class HomeWidgetUpdater {
  static const String verseTextKey = 'daily_verse_text';
  static const String verseRefKey = 'daily_verse_reference';

  static Future<void> update(DailyVerse dailyVerse) async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return; // home_widget only supports Android and iOS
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
}
