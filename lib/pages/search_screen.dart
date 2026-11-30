import 'dart:async';
import 'package:flutter/material.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/bible_helper.dart';
import 'package:openbible/utils/book_names.dart';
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
  _Filter _filter = _Filter.book;
  String? _currentBook;
  Map<String, Map<String, dynamic>> _booksData = {};
  String? _lastVersionFile;
  int? _lastBibleBookId;
  String? _lastBibleBookName;
  Map<String, int> _wordOccurrences = {};
  String? _activeChip;
  final Map<String, List<Map<String, dynamic>>> _cachedResults = {};

  String get _effectiveBook =>
      _currentBook ?? _booksData.keys.firstOrNull ?? "Book";

  @override
  void initState() {
    super.initState();
    _loadCurrentBook();
    _loadBooks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bibleProvider = context.watch<BibleProvider>();
    final currentVersionFile = bibleProvider.currentVersion?.file ?? 'KJV.sqlite';
    if (_lastVersionFile != null && _lastVersionFile != currentVersionFile) {
      _lastVersionFile = currentVersionFile;
      _onVersionChanged(currentVersionFile);
    } else {
      _lastVersionFile = currentVersionFile;
    }

    final bibleBookId = bibleProvider.currentBookId;
    final bibleBookName = bibleProvider.currentBookName;
    if (bibleBookName != null &&
        (bibleBookId != _lastBibleBookId ||
            bibleBookName != _lastBibleBookName)) {
      _lastBibleBookId = bibleBookId;
      _lastBibleBookName = bibleBookName;
      _syncBookFromBible(bibleBookId, bibleBookName);
    }
  }

  void _syncBookFromBible(int? bookId, String bookName) {
    String? resolved;
    if (_booksData.isEmpty) {
      resolved = bookName;
    } else if (_booksData.containsKey(bookName)) {
      resolved = bookName;
    } else if (bookId != null) {
      final entry = _booksData.entries.firstWhere(
        (e) => (e.value['id'] as int?) == bookId,
        orElse: () => const MapEntry('', <String, dynamic>{}),
      );
      if (entry.key.isNotEmpty) resolved = entry.key;
    }

    if (resolved != null && resolved != _currentBook) {
      setState(() {
        _currentBook = resolved;
      });
      if (_filter == _Filter.book && _controller.text.trim().isNotEmpty) {
        _search(_controller.text.trim());
      }
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onVersionChanged(String versionFile) async {
    final oldBooksData = _booksData;
    final oldBook = _currentBook;
    int? currentBookId;
    if (oldBook != null && oldBooksData.containsKey(oldBook)) {
      currentBookId = oldBooksData[oldBook]?['id'] as int?;
    } else if (oldBook != null) {
      currentBookId = getCanonicalBookId(oldBook);
    }

    final books = await getBooksList(versionFile);
    if (!mounted) return;

    String? mappedBook;
    if (currentBookId != null) {
      final entry = books.entries.firstWhere(
        (e) => (e.value['id'] as int?) == currentBookId,
        orElse: () => const MapEntry("", <String, dynamic>{}),
      );
      if (entry.key.isNotEmpty) {
        mappedBook = entry.key;
      }
    }

    setState(() {
      _booksData = books;
      if (mappedBook != null) {
        _currentBook = mappedBook;
      } else if (!books.containsKey(_currentBook)) {
        _currentBook = books.keys.firstOrNull;
      }
    });

    if (_controller.text.trim().isNotEmpty) {
      _search(_controller.text.trim());
    }
  }

  Future<void> _loadBooks([String? file]) async {
    final provider = context.read<BibleProvider>();
    final versionFile = file ?? provider.currentVersion?.file ?? 'KJV.sqlite';
    final books = await getBooksList(versionFile);
    if (mounted) {
      setState(() {
        _booksData = books;
        if (_currentBook == null || !_booksData.containsKey(_currentBook)) {
          final val = SettingsService.instance.get("lastBook");
          if (val is int) {
            final entry = books.entries.firstWhere(
              (e) => (e.value['id'] as int?) == val,
              orElse: () => const MapEntry("", <String, dynamic>{}),
            );
            if (entry.key.isNotEmpty) _currentBook = entry.key;
          } else if (val is String) {
            if (books.containsKey(val)) {
              _currentBook = val;
            } else {
              final canonId = getCanonicalBookId(val);
              if (canonId != null) {
                final entry = books.entries.firstWhere(
                  (e) => (e.value['id'] as int?) == canonId,
                  orElse: () => const MapEntry("", <String, dynamic>{}),
                );
                if (entry.key.isNotEmpty) _currentBook = entry.key;
              }
            }
          }
          if (_currentBook == null && books.isNotEmpty) {
            _currentBook = books.keys.first;
          }
        }
      });
    }
  }

  void _loadCurrentBook() {
    final val = SettingsService.instance.get("lastBook");
    if (val is String) _currentBook = val;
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

  List<String> _cleanWords(String query) {
    return query
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w
            .replaceAll(
              RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true),
              '',
            )
            .trim())
        .where((w) => w.isNotEmpty)
        .toSet()
        .toList();
  }

  ({String? bookName, Set<int>? bookIds}) _getBookFilter() {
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
    return (bookName: bookName, bookIds: bookIds);
  }

  void _searchBooks() {
    if (_controller.text.isNotEmpty) _search(_controller.text);
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _filtered = [];
        _wordOccurrences = {};
        _activeChip = null;
        _cachedResults.clear();
        _loading = false;
      });
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _search(query);
    });
  }

  void _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _filtered = [];
        _wordOccurrences = {};
        _activeChip = null;
        _cachedResults.clear();
        _loading = false;
      });
      return;
    }
    final seq = ++_searchSequence;
    setState(() => _loading = true);
    final provider = context.read<BibleProvider>();
    final versionFile = provider.currentVersion?.file ?? 'KJV.sqlite';

    final filter = _getBookFilter();
    final words = _cleanWords(trimmed);

    final futureResults = searchBible(
      trimmed,
      versionFile,
      bookName: filter.bookName,
      bookIds: filter.bookIds,
    );

    final futureOccurrences = countBibleWordOccurrences(
      words,
      versionFile,
      fullQuery: words.length > 1 ? trimmed : null,
      bookName: filter.bookName,
      bookIds: filter.bookIds,
    );

    final responses = await Future.wait([futureResults, futureOccurrences]);
    if (!mounted || seq != _searchSequence) return;

    final results = responses[0] as List<Map<String, dynamic>>;
    final occurrences = responses[1] as Map<String, int>;

    _cachedResults.clear();
    _cachedResults[trimmed] = results;

    setState(() {
      _filtered = results;
      _wordOccurrences = occurrences;
      _activeChip = trimmed;
      _loading = false;
    });
  }

  void _selectChip(String term) async {
    if (_activeChip == term) return;
    setState(() => _activeChip = term);

    if (_cachedResults.containsKey(term)) {
      setState(() => _filtered = _cachedResults[term]!);
      return;
    }

    final seq = ++_searchSequence;
    setState(() => _loading = true);
    final provider = context.read<BibleProvider>();
    final versionFile = provider.currentVersion?.file ?? 'KJV.sqlite';
    final filter = _getBookFilter();

    final results = await searchBible(
      term,
      versionFile,
      bookName: filter.bookName,
      bookIds: filter.bookIds,
    );
    if (!mounted || seq != _searchSequence) return;

    _cachedResults[term] = results;
    setState(() {
      _filtered = results;
      _loading = false;
    });
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  String _formatCount(int count) {
    if (count < 1000) return '$count';
    final s = count.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  List<Widget> _buildOccurrencesChips(BuildContext context) {
    final chips = <Widget>[];
    final fullQuery = _controller.text.trim();
    final words = _cleanWords(fullQuery);

    if (words.length > 1) {
      // Multi-word breakdown: show "God", "man", "hill", and combined "God man hill"
      for (final word in words) {
        final count = _wordOccurrences[word];
        chips.add(
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _buildMiniChip(
              label: _capitalize(word),
              count: count,
              isSelected: _activeChip == word,
              onTap: () => _selectChip(word),
              context: context,
            ),
          ),
        );
      }

      final fullCount = _wordOccurrences[fullQuery];
      chips.add(
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: _buildMiniChip(
            label: _capitalize(fullQuery),
            count: fullCount,
            isSelected: _activeChip == fullQuery,
            onTap: () => _selectChip(fullQuery),
            context: context,
            isCombined: true,
          ),
        ),
      );
    } else if (words.isNotEmpty) {
      // Single word query: "God"
      final word = words.first;
      final count = _wordOccurrences[word] ?? _wordOccurrences[fullQuery];
      chips.add(
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: _buildMiniChip(
            label: _capitalize(word),
            count: count,
            isSelected: true,
            onTap: () => _selectChip(word),
            context: context,
          ),
        ),
      );
    }

    return chips;
  }

  Widget _buildMiniChip({
    required String label,
    required int? count,
    required bool isSelected,
    required VoidCallback onTap,
    required BuildContext context,
    bool isCombined = false,
  }) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected
                ? primary
                : theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? primary
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCombined) ...[
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 13,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : primary,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : context.appThemeColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.onPrimary.withValues(alpha: 0.22)
                      : primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count != null ? _formatCount(count) : '...',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToVerse(Map<String, dynamic> verse) async {
    final book = verse['book'] as String?;
    final chapter = verse['chapter'] as int?;
    if (book == null || chapter == null) return;
    final provider = context.read<BibleProvider>();
    final versionFile = provider.currentVersion?.file ?? "KJV.sqlite";
    final bookId = await getBookId(book, versionFile);
    final settings = SettingsService.instance;
    await settings.put("lastVersion", versionFile);
    await settings.put("lastBook", book);
    await settings.put("lastChapter", chapter);
    await settings.put("lastVerse", verse['verse'] as String?);
    provider.triggerNavigation(bookId ?? 0, chapter, verse['verse'] as String?);
    if (mounted) HomePageState.of(context)?.goToBible();
  }

  void _setFilter(_Filter filter) {
    setState(() => _filter = filter);
    _searchBooks();
  }

  List<String> _getRecentBooks() {
    final recents = <String>[];
    final searchRecents = SettingsService.instance.get('recentSearchBooks');
    if (searchRecents is List) {
      for (final item in searchRecents) {
        final name = item?.toString() ?? '';
        if (name.isNotEmpty &&
            _booksData.containsKey(name) &&
            !recents.contains(name)) {
          recents.add(name);
        }
      }
    }
    final recentVerses = SettingsService.instance.get('recentVerses');
    if (recentVerses is List) {
      for (final item in recentVerses) {
        if (item is Map) {
          final name = item['book']?.toString() ?? '';
          if (name.isNotEmpty &&
              _booksData.containsKey(name) &&
              !recents.contains(name)) {
            recents.add(name);
          }
        }
      }
    }
    return recents.take(8).toList();
  }

  Future<void> _recordRecentSearchBook(String book) async {
    final existing = _getRecentBooks();
    existing.remove(book);
    existing.insert(0, book);
    await SettingsService.instance.put(
      'recentSearchBooks',
      existing.take(8).toList(),
    );
  }

  void _pickBook() {
    if (_booksData.isEmpty) return;
    final searchController = TextEditingController();
    final recentBooks = _getRecentBooks();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final query = searchController.text.trim().toLowerCase();
            final filteredBooks = query.isEmpty
                ? _booksData.keys.toList()
                : _booksData.keys
                    .where((b) => b.toLowerCase().contains(query))
                    .toList();

            void selectBook(String book) {
              Navigator.pop(ctx);
              _recordRecentSearchBook(book);
              setState(() {
                _currentBook = book;
                _filter = _Filter.book;
              });
              _searchBooks();
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.65,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (context, scrollController) {
                return SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.sm,
                        ),
                        child: Text(
                          'Select Book',
                          style: TextStyle(
                            fontSize: AppFontSize.headline,
                            fontWeight: FontWeight.bold,
                            color: context.appThemeColors.textPrimary,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search books...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      searchController.clear();
                                      setSheetState(() {});
                                    },
                                  )
                                : null,
                            isDense: true,
                          ),
                        ),
                      ),
                      Expanded(
                        child: filteredBooks.isEmpty
                            ? Center(
                                child: Text(
                                  'No books found',
                                  style: TextStyle(
                                    color: context.appThemeColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                itemCount: filteredBooks.length,
                                itemBuilder: (context, index) {
                                  final book = filteredBooks[index];
                                  final isSelected = book == _effectiveBook;
                                  return ListTile(
                                    title: Text(
                                      book,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                            : context
                                                .appThemeColors
                                                .textPrimary,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    trailing: isSelected
                                        ? Icon(
                                            Icons.check,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          )
                                        : null,
                                    onTap: () => selectBook(book),
                                  );
                                },
                              ),
                      ),
                      if (recentBooks.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.sm,
                            AppSpacing.md,
                            AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: context.appThemeColors.surface,
                            border: Border(
                              top: BorderSide(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Recents',
                                style: TextStyle(
                                  fontSize: AppFontSize.caption,
                                  fontWeight: AppFontWeight.semibold,
                                  color: context.appThemeColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: recentBooks.map((book) {
                                    final isSelected = book == _effectiveBook;
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        right: AppSpacing.xs,
                                      ),
                                      child: ActionChip(
                                        label: Text(book),
                                        backgroundColor: isSelected
                                            ? Theme.of(context)
                                                .colorScheme
                                                .primaryContainer
                                            : null,
                                        onPressed: () => selectBook(book),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    ).whenComplete(searchController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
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
              filled: false,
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
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_effectiveBook),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_drop_down, size: 18),
                        ],
                      ),
                      selected: _filter == _Filter.book,
                      onSelected: (_) {
                        if (_filter == _Filter.book) {
                          _pickBook();
                        } else {
                          _setFilter(_Filter.book);
                        }
                      },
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
            if (_controller.text.trim().isNotEmpty &&
                (_wordOccurrences.isNotEmpty || _loading)) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _buildOccurrencesChips(context),
                  ),
                ),
              ),
            ],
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
                            title: _activeChip != null &&
                                    _activeChip != _controller.text.trim()
                                ? 'No verses found for "$_activeChip"'
                                : 'No verses found',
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
                                      _activeChip ?? _controller.text,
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
