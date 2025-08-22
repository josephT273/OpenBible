import 'package:flutter/material.dart';

class ChooseChapterScreen extends StatelessWidget {
  final String bookName;
  final String bookFile;
  final int chapterCount;

  const ChooseChapterScreen({
    super.key,
    required this.bookName,
    required this.bookFile,
    required this.chapterCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$bookName - Select Chapter")),
      body: ListView.builder(
        itemCount: chapterCount,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.menu_book),
            title: Text("Chapter ${index + 1}"),
            onTap: () {
              Navigator.pop(context, index + 1);
            },
          );
        },
      ),
    );
  }
}
