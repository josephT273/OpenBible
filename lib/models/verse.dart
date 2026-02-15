class Verse {
  final int verse;
  final String text;

  Verse({required this.verse, required this.text});

  factory Verse.fromJson(String verseNumber, String text) {
    return Verse(verse: int.parse(verseNumber), text: text);
  }
}
