import 'package:flutter/material.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  late Future<BibleBook> bibleFuture;

  @override
  void initState() {
    super.initState();
    bibleFuture = loadBibleBook("01_ኦሪት ዘፍጥረት.json");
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
          final chapter1 = book.chapters[5];

          return Scaffold(
            appBar: AppBar(
              title: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, "/books");
                },
                child: Text("${book.title} - ${chapter1.chapter}"),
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
              itemCount: chapter1.verses.length,
              itemBuilder: (context, index) {
                final verseText = chapter1.verses[index];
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
