import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/app_top_bar.dart';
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
  Timer? _debounceTimer;
  int _searchSequence = 0;
  bool _loading = false;
  _Filter _filter = _Filter.all;
  String? _currentBook;
  Map<String, Map<String, dynamic>> _booksData = {};

  String get _effectiveBook =>
      _currentBook ?? _booksData.keys.firstOrNull ?? "Book";

  @override
  void initState() {
    super.initState();
    _loadCurrentBook();
    _loadBooks();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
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
    final primaryContainer = Theme.of(context).colorScheme.primaryContainer;
    final onPrimaryContainer = Theme.of(context).colorScheme.onPrimaryContainer;

    final words = query
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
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
          style: TextStyle(
            backgroundColor: primaryContainer,
            color: onPrimaryContainer,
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

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _filtered = [];
        _loading = false;
      });
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _search(query);
    });
  }

  void _search(String query) async {
    if (query.isEmpty) {
      setState(() {
        _filtered = [];
        _loading = false;
      });
      return;
    }
    final seq = ++_searchSequence;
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
    if (!mounted || seq != _searchSequence) return;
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
    final primary = Theme.of(context).colorScheme.primary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
      backgroundColor: context.appThemeColors.surface,
      resizeToAvoidBottomInset: false,
      appBar: AppTopBar(
        title: SizedBox(
          height: 44,
          child: TextField(
            controller: _controller,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: "Search...",
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _controller.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              filled: true,
            ),
          ),
        ),
      ),
      body: SafeArea(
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
                    FilterChip(
                      label: Text(_effectiveBook),
                      selected: _filter == _Filter.book,
                      onSelected: (_) => _setFilter(_Filter.book),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text("Old"),
                      selected: _filter == _Filter.ot,
                      onSelected: (_) => _setFilter(_Filter.ot),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text("New"),
                      selected: _filter == _Filter.nt,
                      onSelected: (_) => _setFilter(_Filter.nt),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text("All"),
                      selected: _filter == _Filter.all,
                      onSelected: (_) => _setFilter(_Filter.all),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                  ? (_controller.text.isEmpty
                        ? const AppEmptyState(
                            icon: Icons.search,
                            title: 'Type to search verses...',
                          )
                        : AppEmptyState(
                            icon: Icons.search,
                            title: 'No verses found',
                            subtitle: _filterLabel(),
                          ))
                  : ListView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        160,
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
                                Icons.chevron_right,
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
