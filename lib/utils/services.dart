import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:openbible/utils/bible_class.dart';

Future<BibleBook> loadBibleBook(String fileName) async {
  String jsonString = await rootBundle.loadString(
    'assets/bible/AM/$fileName.json',
  );
  final Map<String, dynamic> data = jsonDecode(jsonString);
  return BibleBook.fromJson(data);
}
