import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_chip.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/theme/app_theme.dart';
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
      setState(() {
        _booksData = books;
        if (_currentBook == null) {
          final val = Hive.box("settings").get("lastBook");
          if (val is int) {
            final entry = books.entries.firstWhere(
              (e) => (e.value['id'] as int?) == val,
              orElse: () => MapEntry("", <String, dynamic>{}),
            );
            if (entry.key.isNotEmpty) _currentBook = entry.key;
          }
        }
      });
    }
  }

  void _loadCurrentBook() {
    try {
      final val = Hive.box("settings").get("lastBook");
      if (val is String) _currentBook = val;
    } catch (_) {
      _loadCurrentBookAsync();
    }
  }

  Future<void> _loadCurrentBookAsync() async {
    final bookBox = await Hive.openBox("settings");
    if (mounted) {
      final val = bookBox.get("lastBook");
      if (val is String) {
        setState(() => _currentBook = val);
      }
    }
  }

  Widget _highlightText(String text, String query, BuildContext context) {
    final label = context.appThemeColors.textPrimary;
    final words = query.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          fontSize: AppFontSize.body + 1,
          color: label,
          decoration: TextDecoration.none,
        ),
      );
    }

    final pattern = RegExp(
      words.map((w) => RegExp.escape(w)).join('|'),
      caseSensitive: false,
    );
    final matches = pattern.allMatches(text).toList();
    if (matches.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          fontSize: AppFontSize.body + 1,
          color: label,
          decoration: TextDecoration.none,
        ),
      );
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: TextStyle(color: label, decoration: TextDecoration.none),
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
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: TextStyle(color: label, decoration: TextDecoration.none),
      ));
    }
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: AppFontSize.body + 1,
          color: label,
          decoration: TextDecoration.none,
        ),
        children: spans,
      ),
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
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return CupertinoPageScaffold(
      backgroundColor: context.appThemeColors.background,
      resizeToAvoidBottomInset: false,
      navigationBar: CupertinoNavigationBar(
        leading: const Icon(CupertinoIcons.search),
        middle: Container(
          height: 36,
          decoration: BoxDecoration(
            color: context.appThemeColors.cardBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: context.appThemeColors.divider.withValues(alpha: 0.3),
            ),
          ),
          child: CupertinoTextField(
            controller: _controller,
            placeholder: "Search...",
            placeholderStyle: TextStyle(
              fontSize: AppFontSize.bodyLarge,
              color: context.appThemeColors.textSecondary.withValues(alpha: 0.7),
              decoration: TextDecoration.none,
            ),
            decoration: null,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            onChanged: _search,
            style: TextStyle(
              fontSize: AppFontSize.bodyLarge,
              color: label,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AppChip(
                      label: _effectiveBook,
                      isSelected: _filter == _Filter.book,
                      onTap: () => _setFilter(_Filter.book),
                      selectedColor: primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppChip(
                      label: "Old",
                      isSelected: _filter == _Filter.ot,
                      onTap: () => _setFilter(_Filter.ot),
                      selectedColor: primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppChip(
                      label: "New",
                      isSelected: _filter == _Filter.nt,
                      onTap: () => _setFilter(_Filter.nt),
                      selectedColor: primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppChip(
                      label: "All",
                      isSelected: _filter == _Filter.all,
                      onTap: () => _setFilter(_Filter.all),
                      selectedColor: primary,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CupertinoActivityIndicator())
                  : _filtered.isEmpty
                      ? (_controller.text.isEmpty
                          ? AppEmptyState(
                              icon: CupertinoIcons.search,
                              title: 'Type to search verses...',
                            )
                          : AppEmptyState(
                              icon: CupertinoIcons.search,
                              title: 'No verses found',
                              subtitle: _filterLabel(),
                            ))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md, AppSpacing.sm, AppSpacing.md, 160,
                          ),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final verse = _filtered[index];
                            return AppCard(
                              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                              onTap: () => _navigateToVerse(verse),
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
                                        const SizedBox(height: AppSpacing.xs + 2),
                                        Text(
                                          verse["reference"]?.toString() ?? "",
                                          style: TextStyle(
                                            fontSize: AppFontSize.caption + 1,
                                            fontWeight: AppFontWeight.semibold,
                                            color: primary,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Icon(
                                    CupertinoIcons.chevron_right,
                                    size: AppIconSize.small + 2,
                                    color: secondaryLabel,
                                  ),
                                ],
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

  String _filterLabel() {
    switch (_filter) {
      case _Filter.book:
        return "Searching in: $_effectiveBook";
      case _Filter.ot:
        return "Searching in: Old Testament";
      case _Filter.nt:
        return "Searching in: New Testament";
      case _Filter.all:
        return "";
    }
  }
}
