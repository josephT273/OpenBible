import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:openbible/utils/bible_class.dart';

Future<BibleBook> loadBibleBook(String fileName, String folder) async {
  String jsonString = await rootBundle.loadString(
    'assets/bible/${folder}/$fileName',
  );
  final Map<String, dynamic> data = jsonDecode(jsonString);
  return BibleBook.fromJson(data);
}
