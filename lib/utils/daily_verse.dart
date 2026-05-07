import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:openbible/utils/daily_verse_io.dart'
    if (dart.library.html) 'package:openbible/utils/daily_verse_web_stub.dart';

class DailyVerse extends ChangeNotifier {
  List<Map<String, String>> _verses = [];
  Map<String, dynamic> _todayVerse = {
    "verse": "",
    "text": "",
    "activeVersionText": null,
  };
  DateTime? _lastLoadDate;
  Timer? _refreshTimer;

  Map<String, dynamic> get todayVerse => _todayVerse;

  DailyVerse() {
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    // Check every minute whether the day rolled over
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkDayChange(),
    );
  }

  void _checkDayChange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_lastLoadDate != null && today != _lastLoadDate) {
      loadDailyVerse();
    }
  }

  Future<void> loadDailyVerse() async {
    final dbVerse = await loadDailyVerseFromDatabase();
    if (dbVerse != null) {
      _todayVerse = dbVerse;
      _lastLoadDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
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
    _lastLoadDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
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

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
