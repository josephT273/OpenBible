import 'package:openbible/models/verse.dart';

class Chapter {
  final int chapter;
  final List<Verse> verses;

  Chapter({required this.chapter, required this.verses});

  factory Chapter.fromJson(String chapterNumber, Map<String, dynamic> json) {
    return Chapter(
      chapter: int.parse(chapterNumber),
      verses: json.entries.map((e) => Verse.fromJson(e.key, e.value)).toList(),
    );
  }
}
