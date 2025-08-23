import 'package:flutter/material.dart';
import 'package:openbible/utils/bible_helper.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, String>> _allVerses = [];
  List<Map<String, String>> _filtered = [];
  TextEditingController _controller = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBible();
  }

  void _loadBible() async {
    final verses = await loadWholeBible();
    setState(() {
      _allVerses = verses;
      _filtered = _allVerses;
      _loading = false;
    });
  }

  void _search(String query) {
    setState(() {
      _filtered = _allVerses
          .where(
            (verse) =>
                verse["text"]!.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.search),
        title: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: "Search...",
            border: InputBorder.none,
          ),
          onChanged: _search,
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final verse = _filtered[index];
                return ListTile(
                  title: Text(verse["text"] ?? ""),
                  subtitle: Text(verse["reference"] ?? ""),
                );
              },
            ),
    );
  }
}
