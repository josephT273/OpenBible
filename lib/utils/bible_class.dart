class BibleBook {
  final String title;
  final String abbv;
  final List<BibleChapter> chapters;

  BibleBook({required this.title, required this.abbv, required this.chapters});

  factory BibleBook.fromJson(Map<String, dynamic> json) {
    var chaptersJson = json['chapters'] as List;
    return BibleBook(
      title: json['title'] ?? json['book'] ?? '',
      abbv: json['abbv'] ?? '',
      chapters: chaptersJson.map((c) => BibleChapter.fromJson(c)).toList(),
    );
  }
  List<Verse> getAllVerses() {
    List<Verse> verses = [];
    for (var chapter in chapters) {
      verses.addAll(chapter.verses);
    }
    return verses;
  }
}

class BibleChapter {
  final String chapter;
  final String title;
  final List<Verse> verses;

  BibleChapter({
    required this.chapter,
    required this.title,
    required this.verses,
  });

  factory BibleChapter.fromJson(Map<String, dynamic> json) {
    var versesJson = json['verses'] as List;
    return BibleChapter(
      chapter: json['chapter'] ?? '',
      title: json['title'] ?? '',
      verses: versesJson.map((v) => Verse.fromJson(v)).toList(),
    );
  }
}

class Verse {
  final String text;
  final String verse;
  final String? title;

  Verse({required this.text, required this.verse, this.title});

  factory Verse.fromJson(dynamic value, {String? verseNum}) {
    if (value is String) {
      return Verse(text: value, verse: verseNum ?? '');
    } else if (value is Map<String, dynamic>) {
      return Verse(
        text: value['text'] ?? '',
        verse: verseNum ?? value['verse']?.toString() ?? '',
        title: value['title']?.toString(),
      );
    }
    return Verse(text: value.toString(), verse: verseNum ?? '');
  }
}
