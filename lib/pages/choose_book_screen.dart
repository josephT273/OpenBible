import 'package:flutter/material.dart';
import 'package:openbible/components/choose_chapter.dart';
import 'package:openbible/utils/services.dart';

class ChooseBookScreen extends StatefulWidget {
  const ChooseBookScreen({super.key});

  @override
  State<ChooseBookScreen> createState() => _ChooseBookScreenState();
}

class _ChooseBookScreenState extends State<ChooseBookScreen> {
  bool isOT = true;

  List otBooksAM = [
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
  ];

  List ntBooksAM = [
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select Book"),
        actionsPadding: EdgeInsets.only(right: 20),
        actions: [
          MaterialButton(
            padding: EdgeInsets.all(8),
            onPressed: () {
              setState(() {
                isOT = !isOT;
              });
            },
            child: isOT ? Text("New") : Text("Old"),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: isOT ? otBooksAM.length : ntBooksAM.length,
        itemBuilder: (context, index) {
          final bookName = isOT ? otBooksAM[index][0] : ntBooksAM[index][0];
          final bookFile = isOT ? otBooksAM[index][1] : ntBooksAM[index][1];
          return ListTile(
            leading: Icon(Icons.book_outlined),
            title: Text(bookName),
            style: ListTileStyle.drawer,
            onTap: () async {
              final book = await loadBibleBook(bookFile);

              final selectedChapter = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChooseChapterScreen(
                    bookName: book.title,
                    bookFile: bookFile,
                    chapterCount: book.chapters.length,
                  ),
                ),
              );

              if (selectedChapter != null) {
                Navigator.pop(context, {
                  "bookFile": bookFile,
                  "chapter": selectedChapter,
                });
              }
            },
          );
        },
      ),
    );
  }
}
