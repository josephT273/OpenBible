import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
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

  Widget _highlightText(String text, String query, bool isDark) {
    if (query.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          color: isDark ? kDarkOnSurface : kLightOnSurface,
          fontSize: 16,
          decoration: TextDecoration.none,
        ),
      );
    }

    final matches = RegExp(RegExp.escape(query), caseSensitive: false).allMatches(text);
    if (matches.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          color: isDark ? kDarkOnSurface : kLightOnSurface,
          fontSize: 16,
          decoration: TextDecoration.none,
        ),
      );
    }

    List<TextSpan> spans = [];
    int lastMatchEnd = 0;
    final baseColor = isDark ? kDarkOnSurface : kLightOnSurface;

    for (final match in matches) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: TextStyle(color: baseColor, decoration: TextDecoration.none),
        ));
      }
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: const TextStyle(
          backgroundColor: CupertinoColors.systemYellow,
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.none,
        ),
      ));
      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: TextStyle(color: baseColor, decoration: TextDecoration.none),
      ));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 16, color: baseColor, decoration: TextDecoration.none),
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: const Icon(CupertinoIcons.search),
        middle: CupertinoTextField(
          controller: _controller,
          placeholder: "Search...",
          decoration: null,
          onChanged: _search,
          style: TextStyle(
            color: onSurface,
            decoration: TextDecoration.none,
          ),
        ),
        trailing: _currentBook != null
            ? GestureDetector(
                onTap: () {
                  setState(() {
                    _searchCurrentBookOnly = !_searchCurrentBookOnly;
                  });
                  if (_controller.text.isNotEmpty) {
                    _search(_controller.text);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _searchCurrentBookOnly ? primary : surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _searchCurrentBookOnly ? _currentBook! : "All Books",
                    style: TextStyle(
                      fontSize: 12,
                      color: _searchCurrentBookOnly ? (isDark ? kDarkOnPrimary : kLightOnPrimary) : onSurfaceVariant,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              )
            : null,
      ),
      child: SafeArea(
        child: _loading
            ? const Center(child: CupertinoActivityIndicator())
            : _filtered.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.search, size: 64, color: onSurfaceVariant),
                    const SizedBox(height: 16),
                    Text(
                      _controller.text.isEmpty
                          ? "Type to search verses..."
                          : "No verses found",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: onSurface,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    if (_searchCurrentBookOnly && _currentBook != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        "Searching in: $_currentBook",
                        style: TextStyle(
                          fontSize: 14,
                          color: onSurfaceVariant,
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
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: CupertinoColors.separator.withValues(alpha: 0.5),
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
                                  isDark,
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
                            color: onSurfaceVariant,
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
