import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:openbible/utils/bible_helper.dart';

class DailyVerse extends ChangeNotifier {
  List<Map<String, String>> _verses = [];
  Map<String, String> _todayVerse = {"verse": "", "text": ""};

  Map<String, String> get todayVerse => _todayVerse;

  Future<void> loadDailyVerse() async {
    final dbVerse = await _loadDailyVerseFromDatabase();
    if (dbVerse != null) {
      _todayVerse = dbVerse;
      notifyListeners();
      return;
    }

    final jsonString = await rootBundle.loadString("assets/verse/amharic_daily_verse.json");
    final List<dynamic> data = json.decode(jsonString);
    _verses = data
        .map((e) => {
              "verse": e["verse"] as String,
              "text": e["text"] as String,
            })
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

  Future<Map<String, String>?> _loadDailyVerseFromDatabase() async {
    if (kIsWeb) return null;

    final dbPath = await _resolveActiveDatabasePath();
    if (dbPath == null) return null;

    sqlite3.Database? db;
    try {
      db = sqlite3.sqlite3.open(dbPath);

      final countResult = db.select('SELECT COUNT(*) as count FROM verses');
      if (countResult.isEmpty) return null;

      final total = int.tryParse(countResult.first['count'].toString()) ?? 0;
      if (total <= 0) return null;

      final today = DateTime.now();
      final dayOfYear = today.difference(DateTime(today.year, 1, 1)).inDays + 1;
      final index = dayOfYear % total;

      final result = db.select(
        '''
        SELECT b.name as bookTitle,
               v.chapter as chapterNum,
               v.verse as verseNum,
               v.text as verseText
        FROM verses v
        JOIN books b ON v.book_id = b.id
        LIMIT 1 OFFSET ?
      ''',
        [index],
      );

      if (result.isEmpty) return null;

      final row = result.first;
      final bookTitle = row['bookTitle'].toString();
      final chapterNum = row['chapterNum'].toString();
      final verseNum = row['verseNum'].toString();
      final verseText = row['verseText']
          .toString()
          .replaceAll(RegExp(r'\{[HG]\d+\}'), '')
          .trim();

      if (verseText.isEmpty) return null;

      return {
        'verse': '$bookTitle $chapterNum:$verseNum',
        'text': verseText,
      };
    } catch (_) {
      return null;
    } finally {
      db?.dispose();
    }
  }

  Future<String?> _resolveActiveDatabasePath() async {
    final directory = await getApplicationDocumentsDirectory();
    if (!await directory.exists()) return null;

    final settingsBox = await Hive.openBox('settings');
    final lastVersion = settingsBox.get('lastVersion') as String?;
    if (lastVersion != null && lastVersion.isNotEmpty) {
      final dbName = lastVersion.endsWith('.sqlite')
          ? lastVersion
          : '$lastVersion.sqlite';
      final dbPath = p.join(directory.path, dbName);
      if (await File(dbPath).exists()) return dbPath;
    }

    final currentVersionId = settingsBox.get('currentVersion') as String?;
    if (currentVersionId != null && currentVersionId.isNotEmpty) {
      final versions = await loadBibleVersions();
      final match = versions.where((v) => v.id == currentVersionId).toList();
      if (match.isNotEmpty) {
        final dbPath = p.join(directory.path, match.first.file);
        if (await File(dbPath).exists()) return dbPath;
      }
    }

    final files = directory.listSync();
    for (final file in files) {
      if (file is File && file.path.endsWith('.sqlite')) {
        final fileName = p.basename(file.path);
        if (fileName == 'db.sqlite') continue;
        return file.path;
      }
    }

    return null;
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
