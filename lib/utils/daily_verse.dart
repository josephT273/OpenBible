import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

class DailyVerse extends ChangeNotifier {
  List<Map<String, String>> _verses = [];
  Map<String, String> _todayVerse = {"verse": "", "text": ""};

  Map<String, String> get todayVerse => _todayVerse;

  Future<void> loadDailyVerse() async {
    final jsonString = await rootBundle.loadString("assets/verse/amharic_daily_verse.json");
    final List<dynamic> data = json.decode(jsonString);
    _verses = data.map((e) => {
      "verse": e["verse"] as String,
      "text": e["text"] as String
    }).toList();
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
  /// Example: "የዮሐንስ ወንጌል 3:16" -> {book: "የዮሐንስ ወንጌል", chapter: 3, verse: 16}
  static Map<String, dynamic> parseVerseReference(String verseRef) {
    try {
      // Remove any extra whitespace
      final cleanRef = verseRef.trim();
      
      // Split by space to separate book name from chapter:verse
      final parts = cleanRef.split(' ');
      if (parts.length < 2) {
        return {
          'book': cleanRef,
          'chapter': 1,
          'verse': 1,
        };
      }
      
      // Get the last part which should contain chapter:verse
      final chapterVersePart = parts.last;
      
      // Split by colon to separate chapter and verse
      final chapterVerse = chapterVersePart.split(':');
      if (chapterVerse.length != 2) {
        return {
          'book': cleanRef,
          'chapter': 1,
          'verse': 1,
        };
      }
      
      // Extract book name (everything except the last part)
      final bookName = parts.sublist(0, parts.length - 1).join(' ');
      
      // Parse chapter and verse numbers
      final chapter = int.tryParse(chapterVerse[0]) ?? 1;
      final verse = int.tryParse(chapterVerse[1]) ?? 1;
      
      return {
        'book': bookName,
        'chapter': chapter,
        'verse': verse,
      };
    } catch (e) {
      // Return default values if parsing fails
      return {
        'book': verseRef,
        'chapter': 1,
        'verse': 1,
      };
    }
  }
}