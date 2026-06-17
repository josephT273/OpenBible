import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:openbible/utils/services.dart';
import 'package:provider/provider.dart';

enum _Filter { book, ot, nt, all }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, dynamic>> _filtered = [];
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  _Filter _filter = _Filter.all;
  String? _currentBook;
  Map<String, Map<String, dynamic>> _booksData = {};

  String get _effectiveBook => _currentBook ?? _booksData.keys.firstOrNull ?? "Book";

  @override
  void initState() {
    super.initState();
    _loadCurrentBook();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final provider = context.read<BibleProvider>();
    final versionFile = provider.currentVersion?.file ?? 'KJV.sqlite';
    final books = await getBooksList(versionFile);
    if (mounted) {
      setState(() => _booksData = books);
    }
  }

  void _loadCurrentBook() {
    try {
      _currentBook = Hive.box("settings").get("lastBook") as String?;
    } catch (_) {
      _loadCurrentBookAsync();
    }
  }

  Future<void> _loadCurrentBookAsync() async {
    final bookBox = await Hive.openBox("settings");
    if (mounted) {
      setState(() => _currentBook = bookBox.get("lastBook") as String?);
    }
  }

  Widget _highlightText(String text, String query, BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final words = query.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) {
      return Text(text, style: TextStyle(color: label, fontSize: AppFontSize.body + 1, decoration: TextDecoration.none));
    }

    final pattern = RegExp(words.map((w) => RegExp.escape(w)).join('|'), caseSensitive: false);
    final matches = pattern.allMatches(text).toList();
    if (matches.isEmpty) {
      return Text(text, style: TextStyle(color: label, fontSize: AppFontSize.body + 1, decoration: TextDecoration.none));
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start),
            style: TextStyle(color: label, decoration: TextDecoration.none)));
      }
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: const TextStyle(backgroundColor: CupertinoColors.systemYellow,
            fontWeight: FontWeight.bold, decoration: TextDecoration.none),
      ));
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd),
          style: TextStyle(color: label, decoration: TextDecoration.none)));
    }
    return RichText(
      text: TextSpan(style: TextStyle(fontSize: AppFontSize.body + 1, color: label, decoration: TextDecoration.none),
          children: spans),
    );
  }

  void _searchBooks() {
    if (_controller.text.isNotEmpty) _search(_controller.text);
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
    final versionFile = provider.currentVersion?.file ?? 'KJV.sqlite';

    Set<int>? bookIds;
    String? bookName;

    switch (_filter) {
      case _Filter.book:
        bookName = _effectiveBook;
        break;
      case _Filter.ot:
        bookIds = _booksData.values
            .where((b) {
              final id = b['id'] as int;
              return id >= 1 && id <= 39;
            })
            .map((b) => b['id'] as int)
            .toSet();
        break;
      case _Filter.nt:
        bookIds = _booksData.values
            .where((b) {
              final id = b['id'] as int;
              return id >= 40;
            })
            .map((b) => b['id'] as int)
            .toSet();
        break;
      case _Filter.all:
        break;
    }

    final results = await searchBible(
      query,
      versionFile,
      bookName: bookName,
      bookIds: bookIds,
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
    final provider = context.read<BibleProvider>();
    final versionId = provider.currentVersion?.file ?? "KJV";
    final bookId = await getBookId(book, versionId);
    final settingsBox = await Hive.openBox("settings");
    await settingsBox.put(
      "lastVersion",
      provider.currentVersion?.file ?? "KJV.sqlite",
    );
    await settingsBox.put("lastBook", book);
    await settingsBox.put("lastChapter", chapter);
    await settingsBox.put("lastVerse", verse['verse'] as String?);
    provider.triggerNavigation(bookId ?? 0, chapter, verse['verse'] as String?);
    if (mounted) HomePageState.of(context)?.goToBible();
  }

  void _setFilter(_Filter filter) {
    setState(() => _filter = filter);
    _searchBooks();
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
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildChip(
                    label: _effectiveBook,
                    selected: _filter == _Filter.book,
                    onTap: () => _setFilter(_Filter.book),
                    primary: primary,
                    onPrimary: onPrimary,
                    fillColor: fillColor,
                    labelColor: label,
                  ),
                  _buildChip(
                    label: "Old",
                    selected: _filter == _Filter.ot,
                    onTap: () => _setFilter(_Filter.ot),
                    primary: primary,
                    onPrimary: onPrimary,
                    fillColor: fillColor,
                    labelColor: label,
                  ),
                  _buildChip(
                    label: "New",
                    selected: _filter == _Filter.nt,
                    onTap: () => _setFilter(_Filter.nt),
                    primary: primary,
                    onPrimary: onPrimary,
                    fillColor: fillColor,
                    labelColor: label,
                  ),
                  _buildChip(
                    label: "All",
                    selected: _filter == _Filter.all,
                    onTap: () => _setFilter(_Filter.all),
                    primary: primary,
                    onPrimary: onPrimary,
                    fillColor: fillColor,
                    labelColor: label,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CupertinoActivityIndicator())
                    : _filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  CupertinoIcons.search,
                                  size: AppIconSize.hero + 16,
                                  color: secondaryLabel,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  _controller.text.isEmpty
                                      ? "Type to search verses..."
                                      : "No verses found",
                                  style: TextStyle(
                                    fontSize: AppFontSize.title,
                                    fontWeight: AppFontWeight.medium,
                                    color: label,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                if (_filter != _Filter.all) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    _filterLabel(),
                                    style: TextStyle(
                                      fontSize: AppFontSize.caption + 2,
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
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: AppRadius.mdBr,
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
                                          const SizedBox(height: AppSpacing.xs),
                                          Text(
                                            verse["reference"]?.toString() ?? "",
                                            style: TextStyle(
                                              fontSize: AppFontSize.caption + 1,
                                              color: primary,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      CupertinoIcons.chevron_right,
                                      size: AppIconSize.small + 2,
                                      color: secondaryLabel,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    bool disabled = false,
    VoidCallback? onTap,
    required Color primary,
    required Color onPrimary,
    required Color fillColor,
    required Color labelColor,
  }) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? primary : fillColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppFontSize.caption + 2,
            fontWeight: AppFontWeight.semibold,
            color: selected ? onPrimary : labelColor,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  String _filterLabel() {
    switch (_filter) {
      case _Filter.book:
        return "Searching in: $_effectiveBook";
      case _Filter.ot:
        return "Searching in: Old Testament";
      case _Filter.nt:
        return "Searching in: New Testament";
      case _Filter.all:
        return "Searching all books";
    }
  }
}
