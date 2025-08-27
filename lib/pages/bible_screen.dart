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
    final bookBox = await Hive.openBox("book");
    final savedFile = bookBox.get("lastBook") as String?;
    final savedChapter = bookBox.get("lastChapter") as int?;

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
    final bookBox = await Hive.openBox("book");
    await bookBox.put("lastBook", fileName);
    await bookBox.put("lastChapter", chapter);
  }

  @override
  void initState() {
    super.initState();
    bibleFuture = loadBibleBook(currentFile);
    loadBibleState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<BibleBook>(
      future: bibleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        final book = snapshot.data!;
        final chapter = book.chapters[selectedChapter];

        return Scaffold(
          bottomNavigationBar: Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.navigate_before),
                  onPressed: selectedChapter > 0
                      ? () {
                          setState(() {
                            selectedChapter--;
                          });
                        }
                      : null,
                ),
                GestureDetector(
                  onTap: () async {
                    final result = await Navigator.pushNamed(context, "/books");
                    if (result != null && result is Map) {
                      final fileName = result["bookFile"] as String;
                      final chap = result["chapter"] as int;
                      setState(() {
                        currentFile = fileName;
                        selectedChapter = chap - 1;
                        bibleFuture = loadBibleBook(fileName);
                      });
                      saveBibleState(fileName, chap);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      book.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.navigate_next),
                  onPressed: selectedChapter < book.chapters.length - 1
                      ? () {
                          setState(() {
                            selectedChapter++;
                          });
                        }
                      : null,
                ),
              ],
            ),
          ),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(book.title),
                floating: true,
                pinned: false,
                centerTitle: true,
                snap: true,
                expandedHeight: 100,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    alignment: Alignment.center,
                    child: Text("Chapter ${selectedChapter + 1}"),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final verseText = chapter.verses[index];
                  return ListTile(
                    leading: Text("${index + 1}"),
                    title: Text(verseText),
                  );
                }, childCount: chapter.verses.length),
              ),
            ],
          ),
        );
      },
    );
  }
}
