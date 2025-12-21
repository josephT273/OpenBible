import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/utils/bible_helper.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, String>> _filtered = [];
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  bool isAM = true;

  @override
  void initState() {
    super.initState();
    _loadLanguagePreference();
  }

  void _loadLanguagePreference() async {
    final bookBox = await Hive.openBox("settings");
    if (mounted) {
      setState(() {
        isAM = bookBox.get("isAM") as bool? ?? true;
      });
    }
  }

  void _saveLanguagePreference(bool value) async {
    final bookBox = await Hive.openBox("settings");
    await bookBox.put("isAM", value);
  }

  Widget _highlightText(String text, String query, BuildContext context) {
    if (query.isEmpty) return Text(text);

    final matches = RegExp(
      RegExp.escape(query),
      caseSensitive: false,
    ).allMatches(text);

    if (matches.isEmpty) return Text(text);

    List<TextSpan> spans = [];
    int lastMatchEnd = 0;

    for (final match in matches) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, match.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: const TextStyle(
            backgroundColor: Colors.yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 16,
          color: Theme.of(context).textTheme.bodyMedium?.color,
        ),
        children: spans,
      ),
    );
  }

  void _search(String query) async {
    if (query.isEmpty) {
      // clear results when input is deleted
      setState(() {
        _filtered = [];
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);

    final results = await searchBible(query, isAM);

    if (!mounted) return; // prevent setState after dispose
    setState(() {
      _filtered = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.search),
        title: TextField(
          controller: _controller,
          decoration: const InputDecoration(
            hintText: "Search...",
            border: InputBorder.none,
          ),
          onChanged: _search,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Text(isAM ? "AM" : "KJV"),
                Switch(
                  value: isAM,
                  onChanged: (value) {
                    setState(() {
                      isAM = value;
                      // Re-run search with the new language
                      if (_controller.text.isNotEmpty) {
                        _search(_controller.text);
                      }
                    });
                    _saveLanguagePreference(value);
                  },
                ),
              ],
            ),
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
              ? const Center(child: Text("Type to search verses..."))
              : ListView.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    final verse = _filtered[index];
                    return ListTile(
                      title: _highlightText(
                        verse["text"] ?? "",
                        _controller.text,
                        context,
                      ),
                      subtitle: Text(verse["reference"] ?? ""),
                    );
                  },
                ),
    );
  }
}
