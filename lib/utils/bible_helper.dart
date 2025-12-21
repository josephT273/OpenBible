import 'package:openbible/utils/services.dart';

List<String> amBibleFiles = [
  "01_ኦሪት ዘፍጥረት.json",
  "02_ኦሪት ዘጸአት.json",
  "03_ኦሪት ዘሌዋውያን.json",
  "04_ኦሪት ዘኍልቍ.json",
  "05_ኦሪት ዘዳግም.json",
  "06_መጽሐፈ ኢያሱ ወልደ ነዌ.json",
  "07_መጽሐፈ መሣፍንት.json",
  "08_መጽሐፈ ሩት.json",
  "09_መጽሐፈ ሳሙኤል ቀዳማዊ.json",
  "10_መጽሐፈ ሳሙኤል ካል.json",
  "11_መጽሐፈ ነገሥት ቀዳማዊ.json",
  "12_መጽሐፈ ነገሥት ካልዕ.json",
  "13_መጽሐፈ ዜና መዋዕል ቀዳማዊ.json",
  "14_መጽሐፈ ዜና መዋዕል ካልዕ.json",
  "15_መጽሐፈ ዕዝራ.json",
  "16_መጽሐፈ ነህምያ.json",
  "17_መጽሐፈ አስቴር.json",
  "18_መጽሐፈ ኢዮብ.json",
  "19_መዝሙረ ዳዊት.json",
  "20_መጽሐፈ ምሳሌ.json",
  "21_መጽሐፈ መክብብ.json",
  "22_መኃልየ መኃልይ ዘሰሎሞን.json",
  "23_ትንቢተ ኢሳይያስ.json",
  "24_ትንቢተ ኤርምያስ.json",
  "25_ሰቆቃው ኤርምያስ.json",
  "26_ትንቢተ ሕዝቅኤል.json",
  "27_ትንቢተ ዳንኤል.json",
  "28_ትንቢተ ሆሴዕ.json",
  "29_ትንቢተ ኢዮኤል.json",
  "30_ትንቢተ አሞጽ.json",
  "31_ትንቢተ አብድዩ.json",
  "32_ትንቢተ ዮናስ.json",
  "33_ትንቢተ ሚክያስ.json",
  "34_ትንቢተ ናሆም.json",
  "35_ትንቢተ ዕንባቆም.json",
  "36_ትንቢተ ሶፎንያስ.json",
  "37_ትንቢተ ሐጌ.json",
  "38_ትንቢተ ዘካርያስ.json",
  "39_ትንቢተ ሚልክያ.json",

  "40_የማቴዎስ ወንጌል.json",
  "41_የማርቆስ ወንጌል.json",
  "42_የሉቃስ ወንጌል.json",
  "43_የዮሐንስ ወንጌል.json",
  "44_የሐዋርያት ሥራ.json",
  "45_ወደ ሮሜ ሰዎች.json",
  "46_1ኛ ወደ ቆሮንቶስ ሰዎች.json",
  "47_2ኛ ወደ ቆሮንቶስ ሰዎች.json",
  "48_ወደ ገላትያ ሰዎች.json",
  "49_ወደ ኤፌሶን ሰዎች.json",
  "50_ወደ ፊልጵስዩስ ሰዎች.json",
  "51_ወደ ቆላስይስ ሰዎች.json",
  "52_1ኛ ወደ ተሰሎንቄ ሰዎች.json",
  "53_2ኛ ወደ ተሰሎንቄ ሰዎች.json",
  "54_1ኛ ወደ ጢሞቴዎስ.json",
  "55_2ኛ ወደ ጢሞቴዎስ.json",
  "56_ወደ ቲቶ.json",
  "57_ወደ ፊልሞና.json",
  "58_ወደ ዕብራውያን.json",
  "59_የያዕቆብ መልእክት.json",
  "60_1ኛ የጴጥሮስ መልእክት.json",
  "61_2ኛ የጴጥሮስ መልእክት.json",
  "62_1ኛ የዮሐንስ መልእክት.json",
  "63_2ኛ የዮሐንስ መልእክት.json",
  "64_3ኛ የዮሐንስ መልእክት.json",
  "65_የይሁዳ መልእክት.json",
  "66_የዮሐንስ ራእይ.json",
];

List<String> kjvBibleFiles = [
  "Genesis.json", "Exodus.json", "Leviticus.json", "Numbers.json", "Deuteronomy.json",
  "Joshua.json", "Judges.json", "Ruth.json", "1Samuel.json", "2Samuel.json",
  "1Kings.json", "2Kings.json", "1Chronicles.json", "2Chronicles.json", "Ezra.json",
  "Nehemiah.json", "Esther.json", "Job.json", "Psalms.json", "Proverbs.json",
  "Ecclesiastes.json", "SongofSolomon.json", "Isaiah.json", "Jeremiah.json", "Lamentations.json",
  "Ezekiel.json", "Daniel.json", "Hosea.json", "Joel.json", "Amos.json",
  "Obadiah.json", "Jonah.json", "Micah.json", "Nahum.json", "Habakkuk.json",
  "Zephaniah.json", "Haggai.json", "Zechariah.json", "Malachi.json", "Matthew.json",
  "Mark.json", "Luke.json", "John.json", "Acts.json", "Romans.json",
  "1Corinthians.json", "2Corinthians.json", "Galatians.json", "Ephesians.json", "Philippians.json",
  "Colossians.json", "1Thessalonians.json", "2Thessalonians.json", "1Timothy.json", "2Timothy.json",
  "Titus.json", "Philemon.json", "Hebrews.json", "James.json", "1Peter.json",
  "2Peter.json", "1John.json", "2John.json", "3John.json", "Jude.json",
  "Revelation.json"
];

Future<List<Map<String, String>>> searchBible(String query, bool isAM) async {
  List<Map<String, String>> results = [];
  
  final booksToSearch = isAM ? amBibleFiles : kjvBibleFiles;
  final folder = isAM ? "AM" : "kjv";

  for (final bookFile in booksToSearch) {
    final book = await loadBibleBook(bookFile, folder);
    for (final chapter in book.chapters) {
      for (final verse in chapter.verses) {
        if (verse.text.toLowerCase().contains(query.toLowerCase())) {
          results.add({
            "text": verse.text,
            "reference": "${book.title} ${chapter.chapter}:${verse.verse}",
          });
        }
      }
    }
  }

  return results;
}
