import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  final ScrollController _scrollController = ScrollController();
  bool _isVisible = true;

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

    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVisible) setState(() => _isVisible = false);
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_isVisible) setState(() => _isVisible = true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

        return SafeArea(
          child: Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(_isVisible ? kToolbarHeight : 0.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: _isVisible ? kToolbarHeight : 0,
                child: AppBar(
                  title: Text("${book.title} - ${selectedChapter + 1}"),
                  centerTitle: true,
                ),
              ),
            ),
            body: ListView.builder(
              controller: _scrollController,
              itemCount: chapter.verses.length,
              itemBuilder: (context, index) {
                final verseText = chapter.verses[index];
                return ListTile(title: Text("${index + 1} $verseText"));
              },
            ),
            bottomNavigationBar: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _isVisible ? kBottomNavigationBarHeight : 0,
              child: Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.navigate_before),
                      onPressed: selectedChapter > 0
                          ? () => setState(() => selectedChapter--)
                          : null,
                    ),
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          "/books",
                        );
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
                          ? () => setState(() => selectedChapter++)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
