import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class DailyVerse {
  static List<Map<String, String>> verses = [];

  static Future<void> loadDailyVerse() async{
    final jsonString = await rootBundle.loadString("assets/verse/amharic_daily_verse.json");
    final List<dynamic> data = json.decode(jsonString);
    verses = data.map((e) => {
      "verse": e["verse"] as String,
      "text": e["text"] as String
    }).toList();
  }

  static Map<String, String> getTodayVerse(){
    final today = DateTime.now();
    final index = today.day % verses.length;
    return verses[index];
  }
}