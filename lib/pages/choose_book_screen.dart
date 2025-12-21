import 'package:flutter/material.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';

class ChooseBookScreen extends StatefulWidget {
  const ChooseBookScreen({super.key});

  @override
  State<ChooseBookScreen> createState() => _ChooseBookScreenState();
}

class _ChooseBookScreenState extends State<ChooseBookScreen> {
  bool isAM = true;
  bool _didInit = false;
  Map<String, BibleBook?> loadedBooks = {};

  List en_books = [
    ["Genesis", "Genesis.json"],
    ["Exodus", "Exodus.json"],
    ["Leviticus", "Leviticus.json"],
    ["Numbers", "Numbers.json"],
    ["Deuteronomy", "Deuteronomy.json"],
    ["Joshua", "Joshua.json"],
    ["Judges", "Judges.json"],
    ["Ruth", "Ruth.json"],
    ["1 Samuel", "1Samuel.json"],
    ["2 Samuel", "2Samuel.json"],
    ["1 Kings", "1Kings.json"],
    ["2 Kings", "2Kings.json"],
    ["1 Chronicles", "1Chronicles.json"],
    ["2 Chronicles", "2Chronicles.json"],
    ["Ezra", "Ezra.json"],
    ["Nehemiah", "Nehemiah.json"],
    ["Esther", "Esther.json"],
    ["Job", "Job.json"],
    ["Psalms", "Psalms.json"],
    ["Proverbs", "Proverbs.json"],
    ["Ecclesiastes", "Ecclesiastes.json"],
    ["Song of Solomon", "SongofSolomon.json"],
    ["Isaiah", "Isaiah.json"],
    ["Jeremiah", "Jeremiah.json"],
    ["Lamentations", "Lamentations.json"],
    ["Ezekiel", "Ezekiel.json"],
    ["Daniel", "Daniel.json"],
    ["Hosea", "Hosea.json"],
    ["Joel", "Joel.json"],
    ["Amos", "Amos.json"],
    ["Obadiah", "Obadiah.json"],
    ["Jonah", "Jonah.json"],
    ["Micah", "Micah.json"],
    ["Nahum", "Nahum.json"],
    ["Habakkuk", "Habakkuk.json"],
    ["Zephaniah", "Zephaniah.json"],
    ["Haggai", "Haggai.json"],
    ["Zechariah", "Zechariah.json"],
    ["Malachi", "Malachi.json"],
    ["Matthew", "Matthew.json"],
    ["Mark", "Mark.json"],
    ["Luke", "Luke.json"],
    ["John", "John.json"],
    ["Acts", "Acts.json"],
    ["Romans", "Romans.json"],
    ["1 Corinthians", "1Corinthians.json"],
    ["2 Corinthians", "2Corinthians.json"],
    ["Galatians", "Galatians.json"],
    ["Ephesians", "Ephesians.json"],
    ["Philippians", "Philippians.json"],
    ["Colossians", "Colossians.json"],
    ["1 Thessalonians", "1Thessalonians.json"],
    ["2 Thessalonians", "2Thessalonians.json"],
    ["1 Timothy", "1Timothy.json"],
    ["2 Timothy", "2Timothy.json"],
    ["Titus", "Titus.json"],
    ["Philemon", "Philemon.json"],
    ["Hebrews", "Hebrews.json"],
    ["James", "James.json"],
    ["1 Peter", "1Peter.json"],
    ["2 Peter", "2Peter.json"],
    ["1 John", "1John.json"],
    ["2 John", "2John.json"],
    ["3 John", "3John.json"],
    ["Jude", "Jude.json"],
    ["Revelation", "Revelation.json"],
  ];

  List am_books = [
    ["ኦሪት ዘፍጥረት", "01_ኦሪት ዘፍጥረት.json"],
    ["ኦሪት ዘጸአት", "02_ኦሪት ዘጸአት.json"],
    ["ኦሪት ዘሌዋውያን", "03_ኦሪት ዘሌዋውያን.json"],
    ["ኦሪት ዘኍልቍ", "04_ኦሪት ዘኍልቍ.json"],
    ["ኦሪት ዘዳግም", "05_ኦሪት ዘዳግም.json"],
    ["መጽሐፈ ኢያሱ ወልደ ነዌ", "06_መጽሐፈ ኢያሱ ወልደ ነዌ.json"],
    ["መጽሐፈ መሣፍንት", "07_መጽሐፈ መሣፍንት.json"],
    ["መጽሐፈ ሩት", "08_መጽሐፈ ሩት.json"],
    ["መጽሐፈ ሳሙኤል ቀዳማዊ", "09_መጽሐፈ ሳሙኤል ቀዳማዊ.json"],
    ["መጽሐፈ ሳሙኤል ካል", "10_መጽሐፈ ሳሙኤል ካል.json"],
    ["መጽሐፈ ነገሥት ቀዳማዊ", "11_መጽሐፈ ነገሥት ቀዳማዊ.json"],
    ["መጽሐፈ ነገሥት ካልዕ", "12_መጽሐፈ ነገሥት ካልዕ.json"],
    ["መጽሐፈ ዜና መዋዕል ቀዳማዊ", "13_መጽሐፈ ዜና መዋዕል ቀዳማዊ.json"],
    ["መጽሐፈ ዜና መዋዕል ካልዕ", "14_መጽሐፈ ዜና መዋዕል ካልዕ.json"],
    ["መጽሐፈ ዕዝራ", "15_መጽሐፈ ዕዝራ.json"],
    ["መጽሐፈ ነህምያ", "16_መጽሐፈ ነህምያ.json"],
    ["መጽሐፈ አስቴር", "17_መጽሐፈ አስቴር.json"],
    ["መጽሐፈ ኢዮብ", "18_መጽሐፈ ኢዮብ.json"],
    ["መዝሙረ ዳዊት", "19_መዝሙረ ዳዊት.json"],
    ["መጽሐፈ ምሳሌ", "20_መጽሐፈ ምሳሌ.json"],
    ["መጽሐፈ መክብብ", "21_መጽሐፈ መክብብ.json"],
    ["መኃልየ መኃልይ ዘሰሎሞን", "22_መኃልየ መኃልይ ዘሰሎሞን.json"],
    ["ትንቢተ ኢሳይያስ", "23_ትንቢተ ኢሳይያስ.json"],
    ["ትንቢተ ኤርምያስ", "24_ትንቢተ ኤርምያስ.json"],
    ["ሰቆቃው ኤርምያስ", "25_ሰቆቃው ኤርምያስ.json"],
    ["ትንቢተ ሕዝቅኤል", "26_ትንቢተ ሕዝቅኤል.json"],
    ["ትንቢተ ዳንኤል", "27_ትንቢተ ዳንኤል.json"],
    ["ትንቢተ ሆሴዕ", "28_ትንቢተ ሆሴዕ.json"],
    ["ትንቢተ ኢዮኤል", "29_ትንቢተ ኢዮኤል.json"],
    ["ትንቢተ አሞጽ", "30_ትንቢተ አሞጽ.json"],
    ["ትንቢተ አብድዩ", "31_ትንቢተ አብድዩ.json"],
    ["ትንቢተ ዮናስ", "32_ትንቢተ ዮናስ.json"],
    ["ትንቢተ ሚክያስ", "33_ትንቢተ ሚክያስ.json"],
    ["ትንቢተ ናሆም", "34_ትንቢተ ናሆም.json"],
    ["ትንቢተ ዕንባቆም", "35_ትንቢተ ዕንባቆም.json"],
    ["ትንቢተ ሶፎንያስ", "36_ትንቢተ ሶፎንያስ.json"],
    ["ትንቢተ ሐጌ", "37_ትንቢተ ሐጌ.json"],
    ["ትንቢተ ዘካርያስ", "38_ትንቢተ ዘካርያስ.json"],
    ["ትንቢተ ሚልክያ", "39_ትንቢተ ሚልክያ.json"],
    ["የማቴዎስ ወንጌል", "40_የማቴዎስ ወንጌል.json"],
    ["የማርቆስ ወንጌል", "41_የማርቆስ ወንጌል.json"],
    ["የሉቃስ ወንጌል", "42_የሉቃስ ወንጌል.json"],
    ["የዮሐንስ ወንጌል", "43_የዮሐንስ ወንጌል.json"],
    ["የሐዋርያት ሥራ", "44_የሐዋርያት ሥራ.json"],
    ["ወደ ሮሜ ሰዎች", "45_ወደ ሮሜ ሰዎች.json"],
    ["1ኛ ወደ ቆሮንቶስ ሰዎች", "46_1ኛ ወደ ቆሮንቶስ ሰዎች.json"],
    ["2ኛ ወደ ቆሮንቶስ ሰዎች", "47_2ኛ ወደ ቆሮንቶስ ሰዎች.json"],
    ["ወደ ገላትያ ሰዎች", "48_ወደ ገላትያ ሰዎች.json"],
    ["ወደ ኤፌሶን ሰዎች", "49_ወደ ኤፌሶን ሰዎች.json"],
    ["ወደ ፊልጵስዩስ ሰዎች", "50_ወደ ፊልጵስዩስ ሰዎች.json"],
    ["ወደ ቆላስይስ ሰዎች", "51_ወደ ቆላስይስ ሰዎች.json"],
    ["1ኛ ወደ ተሰሎንቄ ሰዎች", "52_1ኛ ወደ ተሰሎንቄ ሰዎች.json"],
    ["2ኛ ወደ ተሰሎንቄ ሰዎች", "53_2ኛ ወደ ተሰሎንቄ ሰዎች.json"],
    ["1ኛ ወደ ጢሞቴዎስ", "54_1ኛ ወደ ጢሞቴዎስ.json"],
    ["2ኛ ወደ ጢሞቴዎስ", "55_2ኛ ወደ ጢሞቴዎስ.json"],
    ["ወደ ቲቶ", "56_ወደ ቲቶ.json"],
    ["ወደ ፊልሞና", "57_ወደ ፊልሞና.json"],
    ["ወደ ዕብራውያን", "58_ወደ ዕብራውያን.json"],
    ["የያዕቆብ መልእክት", "59_የያዕቆብ መልእክት.json"],
    ["1ኛ የጴጥሮስ መልእክት", "60_1ኛ የጴጥሮስ መልእክት.json"],
    ["2ኛ የጴጥሮስ መልእክት", "61_2ኛ የጴጥሮስ መልእክት.json"],
    ["1ኛ የዮሐንስ መልእክት", "62_1ኛ የዮሐንስ መልእክት.json"],
    ["2ኛ የዮሐንስ መልእክት", "63_2ኛ የዮሐንስ መልእክት.json"],
    ["3ኛ የዮሐንስ መልእክት", "64_3ኛ የዮሐንስ መልእክት.json"],
    ["የይሁዳ መልእክት", "65_የይሁዳ መልእክት.json"],
    ["የዮሐንስ ራእይ", "66_የዮሐንስ ራእይ.json"],
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      final args = ModalRoute.of(context)!.settings.arguments as Map?;
      if (args != null && args.containsKey('isAM')) {
        setState(() {
          isAM = args['isAM'] as bool;
        });
      }
      _didInit = true;
    }
  }

  Future<void> _loadBook(String file, String folder) async {
    if (!loadedBooks.containsKey(file)) {
      final book = await loadBibleBook(file, folder);
      if (mounted) {
        setState(() {
          loadedBooks[file] = book;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentBookList = isAM ? am_books : en_books;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Book"),
        actionsPadding: const EdgeInsets.only(right: 20),
        actions: [
          MaterialButton(
            onPressed: () {
              setState(() {
                isAM = !isAM;
                loadedBooks.clear();
              });
            },
            child: Text(isAM ? "KJV" : "አማ"),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: currentBookList.length,
        itemBuilder: (context, index) {
          final bookName = currentBookList[index][0];
          final bookFile = currentBookList[index][1];
          final bibleBook = loadedBooks[bookFile];

          return ExpansionTile(
            leading: const Icon(Icons.menu_book),
            title: Text(bookName),
            onExpansionChanged: (expanded) {
              if (expanded) _loadBook(bookFile, isAM ? "AM" : "kjv");
            },
            children: bibleBook == null
                ? [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    ),
                  ]
                : [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              (MediaQuery.of(context).size.width ~/ 80)
                                  .clamp(3, 10),
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                          childAspectRatio: 1,
                        ),
                        itemCount: bibleBook.chapters.length,
                        itemBuilder: (context, chapterIndex) {
                          final chapter = chapterIndex + 1;
                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(context, {
                                "bookFile": bookFile,
                                "chapter": chapter,
                                "isAM": isAM,
                              });
                            },
                            child: Card(
                              elevation: 1,
                              child: Center(
                                child: Text(
                                  "$chapter",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
          );
        },
      ),
    );
  }
}
