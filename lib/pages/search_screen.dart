import 'package:flutter/cupertino.dart';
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
      setState(() => _currentBook = bookBox.get("lastBook") as String?);
    }
  }

  Widget _highlightText(String text, String query, BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    if (query.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          color: label,
          fontSize: 16,
          decoration: TextDecoration.none,
        ),
      );
    }

    final matches = RegExp(
      RegExp.escape(query),
      caseSensitive: false,
    ).allMatches(text);
    if (matches.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          color: label,
          fontSize: 16,
          decoration: TextDecoration.none,
        ),
      );
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: text.substring(lastEnd, match.start),
            style: TextStyle(color: label, decoration: TextDecoration.none),
          ),
        );
      }
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: const TextStyle(
            backgroundColor: CupertinoColors.systemYellow,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.none,
          ),
        ),
      );
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(lastEnd),
          style: TextStyle(color: label, decoration: TextDecoration.none),
        ),
      );
    }
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 16,
          color: label,
          decoration: TextDecoration.none,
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
    // Use file (e.g. "kjv.sqlite") — searchBible strips .sqlite internally
    final versionFile = provider.currentVersion?.file ?? 'KJV.sqlite';
    final results = await searchBible(
      query,
      versionFile,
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
    if (book == null || chapter == null) return;
    final settingsBox = await Hive.openBox("settings");
    final provider = context.read<BibleProvider>();
    await settingsBox.put(
      "lastVersion",
      provider.currentVersion?.file ?? "KJV.sqlite",
    );
    await settingsBox.put("lastBook", book);
    await settingsBox.put("lastChapter", chapter);
    await settingsBox.put("lastVerse", verse['verse'] as String?);
    if (mounted) HomePageState.of(context)?.goToBible();
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final onPrimary = CupertinoTheme.of(context).primaryContrastingColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final fillColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      navigationBar: CupertinoNavigationBar(
        leading: const Icon(CupertinoIcons.search),
        middle: CupertinoTextField(
          controller: _controller,
          placeholder: "Search...",
          decoration: null,
          onChanged: _search,
          style: TextStyle(color: label, decoration: TextDecoration.none),
        ),
        trailing: _currentBook != null
            ? GestureDetector(
                onTap: () {
                  setState(
                    () => _searchCurrentBookOnly = !_searchCurrentBookOnly,
                  );
                  if (_controller.text.isNotEmpty) _search(_controller.text);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _searchCurrentBookOnly ? primary : fillColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _searchCurrentBookOnly ? _currentBook! : "All Books",
                    style: TextStyle(
                      fontSize: 12,
                      color: _searchCurrentBookOnly
                          ? onPrimary
                          : secondaryLabel,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: _loading
            ? const Center(child: CupertinoActivityIndicator())
            : _filtered.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.search,
                      size: 64,
                      color: secondaryLabel,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _controller.text.isEmpty
                          ? "Type to search verses..."
                          : "No verses found",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    if (_searchCurrentBookOnly && _currentBook != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        "Searching in: $_currentBook",
                        style: TextStyle(
                          fontSize: 14,
                          color: secondaryLabel,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ],
                ),
              )
            : ListView.builder(
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final verse = _filtered[index];
                  return GestureDetector(
                    onTap: () => _navigateToVerse(verse),
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: CupertinoColors.separator.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _highlightText(
                                  verse["text"]?.toString() ?? "",
                                  _controller.text,
                                  context,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  verse["reference"]?.toString() ?? "",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: primary,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 16,
                            color: secondaryLabel,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
