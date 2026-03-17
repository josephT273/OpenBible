import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, dynamic>> _filtered = [];
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  bool _searchCurrentBookOnly = false;
  String? _currentBook;

  @override
  void initState() {
    super.initState();
    _loadCurrentBook();
  }

  Future<void> _loadCurrentBook() async {
    final bookBox = await Hive.openBox("settings");
    if (mounted) {
      setState(() {
        _currentBook = bookBox.get("lastBook") as String?;
      });
    }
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
      setState(() {
        _filtered = [];
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);

    final provider = context.read<BibleProvider>();
    final versionId = provider.currentVersion?.id ?? 'KJV';

    final results = await searchBible(
      query,
      versionId,
      bookName: _searchCurrentBookOnly ? _currentBook : null,
    );

    if (!mounted) return;
    setState(() {
      _filtered = results;
      _loading = false;
    });
  }

  void _navigateToVerse(Map<String, dynamic> verse) async {
    final book = verse['book'] as String?;
    final chapter = verse['chapter'] as int?;
    final verseNum = verse['verse'] as String?;

    if (book == null || chapter == null) return;

    final settingsBox = await Hive.openBox("settings");
    final provider = context.read<BibleProvider>();
    await settingsBox.put("lastVersion", provider.currentVersion?.id ?? "KJV");
    await settingsBox.put("lastBook", book);
    await settingsBox.put("lastChapter", chapter);
    await settingsBox.put("lastVerse", verseNum);

    if (mounted) {
      HomePageState.of(context)?.goToBible();
    }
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
          if (_currentBook != null)
            FilterChip(
              label: Text(_searchCurrentBookOnly ? _currentBook! : "All Books"),
              selected: _searchCurrentBookOnly,
              onSelected: (selected) {
                setState(() {
                  _searchCurrentBookOnly = selected;
                });
                if (_controller.text.isNotEmpty) {
                  _search(_controller.text);
                }
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    _controller.text.isEmpty
                        ? "Type to search verses..."
                        : "No verses found",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (_searchCurrentBookOnly && _currentBook != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Searching in: $_currentBook",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            )
          : ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final verse = _filtered[index];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: ListTile(
                    title: _highlightText(
                      verse["text"]?.toString() ?? "",
                      _controller.text,
                      context,
                    ),
                    subtitle: Text(verse["reference"]?.toString() ?? ""),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _navigateToVerse(verse),
                  ),
                );
              },
            ),
    );
  }
}
