class BibleBook {
  final String title;
  final String abbv;
  final List<BibleChapter> chapters;

  BibleBook({required this.title, required this.abbv, required this.chapters});

  factory BibleBook.fromJson(Map<String, dynamic> json) {
    var chaptersJson = json['chapters'] as List;
    return BibleBook(
      title: json['title'] ?? '',
      abbv: json['abbv'] ?? '',
      chapters: chaptersJson.map((c) => BibleChapter.fromJson(c)).toList(),
    );
  }
}

class BibleChapter {
  final String chapter;
  final String title;
  final List<String> verses;

  BibleChapter({required this.chapter, required this.title, required this.verses});

  factory BibleChapter.fromJson(Map<String, dynamic> json) {
    var versesJson = json['verses'] as List;
    return BibleChapter(
      chapter: json['chapter'] ?? '',
      title: json['title'] ?? '',
      verses: versesJson.map((v) => v.toString()).toList(),
    );
  }
}
