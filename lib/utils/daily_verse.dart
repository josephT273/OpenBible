import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/utils/bible_helper.dart';

import 'package:openbible/utils/daily_verse_io.dart'
    if (dart.library.html) 'package:openbible/utils/daily_verse_web_stub.dart';

class DailyVerse extends ChangeNotifier {
  List<Map<String, String>> _verses = [];
  Map<String, String> _todayVerse = {"verse": "", "text": ""};

  Map<String, String> get todayVerse => _todayVerse;

  Future<void> loadDailyVerse() async {
    final dbVerse = await loadDailyVerseFromDatabase();
    if (dbVerse != null) {
      _todayVerse = dbVerse;
      notifyListeners();
      return;
    }

    final jsonString = await rootBundle.loadString(
      "assets/verse/amharic_daily_verse.json",
    );
    final List<dynamic> data = json.decode(jsonString);
    _verses = data
        .map(
          (e) => {"verse": e["verse"] as String, "text": e["text"] as String},
        )
        .toList();
    _updateTodayVerse();
    notifyListeners();
  }

  void _updateTodayVerse() {
    if (_verses.isNotEmpty) {
      final today = DateTime.now();
      final index = today.day % _verses.length;
      _todayVerse = _verses[index];
    }
  }

  /// Parse verse reference to extract book, chapter, and verse information
  static Map<String, dynamic> parseVerseReference(String verseRef) {
    try {
      final cleanRef = verseRef.trim();
      final parts = cleanRef.split(' ');
      if (parts.length < 2) {
        return {'book': cleanRef, 'chapter': 1, 'verse': 1};
      }
      final chapterVersePart = parts.last;
      final chapterVerse = chapterVersePart.split(':');
      if (chapterVerse.length != 2) {
        return {'book': cleanRef, 'chapter': 1, 'verse': 1};
      }
      final bookName = parts.sublist(0, parts.length - 1).join(' ');
      final chapter = int.tryParse(chapterVerse[0]) ?? 1;
      final verse = int.tryParse(chapterVerse[1]) ?? 1;
      return {'book': bookName, 'chapter': chapter, 'verse': verse};
    } catch (e) {
      return {'book': verseRef, 'chapter': 1, 'verse': 1};
    }
  }
}
