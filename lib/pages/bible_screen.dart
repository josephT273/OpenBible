import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  late Future<BibleBook> bibleFuture;
  String currentFile = "01_ኦሪት ዘፍጥረት.json";
  int selectedChapter = 0;

  void loadBibleState() async {
    final book = await Hive.openBox("book");
    final savedFile = await book.get("lastBook") as String?;
    final savedChapter = await book.get("lastChapter") as int?;

    if (savedFile != null && savedChapter != null) {
      setState(() {
        currentFile = savedFile;
        selectedChapter = savedChapter - 1;
        bibleFuture = loadBibleBook(currentFile);
      });
    } else {
      bibleFuture = loadBibleBook(currentFile);
    }
  }

  void saveBibleState(String fileName, int chapter) async {
    Box book = await Hive.openBox("book");
    await book.put("lastBook", fileName);
    await book.put("lastChapter", chapter);
  }

  @override
  void initState() {
    super.initState();
    bibleFuture = loadBibleBook(currentFile);
    loadBibleState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: bibleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else {
          final book = snapshot.data!;
          final chapter = book.chapters[selectedChapter];
          return Scaffold(
            appBar: AppBar(
              title: GestureDetector(
                onTap: () async {
                  final result = await Navigator.pushNamed(context, "/books");

                  if (result != null && result is Map) {
                    final fileName = result["bookFile"] as String;
                    final chapter = result["chapter"] as int;
                    setState(() {
                      currentFile = fileName;
                      selectedChapter = chapter - 1;
                      bibleFuture = loadBibleBook(fileName);
                    });
                    saveBibleState(fileName, chapter);
                  }
                },
                child: Text("${book.title} - ${selectedChapter + 1}"),
              ),
              centerTitle: true,
              actions: [
                ElevatedButton.icon(
                  onPressed: () {},
                  label: Text("AM"),
                  icon: Icon(Icons.change_circle),
                ),
              ],
            ),
            body: ListView.builder(
              itemCount: chapter.verses.length,
              itemBuilder: (context, index) {
                final verseText = chapter.verses[index];
                return ListTile(
                  leading: Text("${index + 1}"),
                  title: Text(verseText),
                );
              },
            ),
          );
        }
      },
    );
  }
}
