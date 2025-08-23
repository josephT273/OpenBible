import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:openbible/utils/bible_class.dart';

List<String> allBibleFiles = [
  // Old Testament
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

  // New Testament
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
List<String> bibleFiles = allBibleFiles
    .map((f) => "assets/bible/AM/$f")
    .toList();

Future<List<Map<String, String>>> loadWholeBible() async {
  List<Map<String, String>> allVerses = [];

  for (var file in bibleFiles) {
    final jsonStr = await rootBundle.loadString(file);
    final jsonData = jsonDecode(jsonStr);
    final book = BibleBook.fromJson(jsonData);

    for (var chapter in book.chapters) {
      for (int i = 0; i < chapter.verses.length; i++) {
        allVerses.add({
          "reference": "${book.title} ${chapter.chapter}:${i + 1}",
          "text": chapter.verses[i],
        });
      }
    }
  }

  return allVerses;
}
