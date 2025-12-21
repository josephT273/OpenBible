import 'package:home_widget/home_widget.dart';
import 'package:openbible/utils/daily_verse.dart';

class HomeWidgetUpdater {
  static const String verseTextKey = 'daily_verse_text';
  static const String verseRefKey = 'daily_verse_reference';

  static Future<void> update(DailyVerse dailyVerse) async {
    final verseText = dailyVerse.todayVerse['text'];
    final verseRef = dailyVerse.todayVerse['verse'];

    if (verseText != null && verseRef != null) {
      await HomeWidget.saveWidgetData<String>(verseTextKey, verseText);
      await HomeWidget.saveWidgetData<String>(verseRefKey, verseRef);
      await HomeWidget.updateWidget(
        name: 'DailyVerseWidgetProvider',
        androidName: 'DailyVerseWidgetProvider',
        iOSName: 'DailyVerseWidget',
      );
    }
  }
}
