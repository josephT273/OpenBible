import 'package:flutter/cupertino.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:provider/provider.dart';

class ChooseBookScreen extends StatefulWidget {
  const ChooseBookScreen({super.key});

  @override
  State<ChooseBookScreen> createState() => _ChooseBookScreenState();
}

class _ChooseBookScreenState extends State<ChooseBookScreen> {
  Map<String, Map<String, dynamic>> _booksData = {};
  bool _isLoading = true;
  String? _selectedBook;
  String _searchQuery = '';
  int _testament = 0;

  // handle sent data from another page
  // Args {bookFile: 1, chapter: 8, versionId: EN-English_asv.sqlite}
  // Args {bookFile: 1, chapter: 8, versionId: Amharic.sqlite}
  dynamic bookFileArg;
  int? chapterArg;
  bool _hasChanges = false;
  int? _incomingBookId;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    final versionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';

    try {
      final books = await getBooksList(versionFile);
      if (mounted) {
        setState(() {
          _booksData = books;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments as Map?;

    if (args != null && _incomingBookId == null) {
      bookFileArg = args["bookFile"];
      chapterArg = args["chapter"];

      final currentBooks = _booksData;
      _incomingBookId = currentBooks[bookFileArg]?['id'];
    }
  }

  void _selectChapter(int chapter) {
    final versionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';
    final bookId = _booksData[_selectedBook]?['id'] as int? ?? 0;
    Navigator.pop(context, {
      "bookFile": bookId,
      "chapter": chapter,
      "versionId": versionFile,
    });
  }

  bool _isOT(String bookName) {
    final id = _booksData[bookName]?['id'] as int? ?? 0;
    return id >= 1 && id <= 39;
  }

  List<String> get _filteredBooks {
    return _booksData.keys.where((name) {
      final matchSearch =
          _searchQuery.isEmpty ||
          name.toLowerCase().contains(_searchQuery.toLowerCase());
      final id = _booksData[name]?['id'] as int? ?? 0;
      final matchTestament =
          _testament == 0 ||
          (_testament == 1 && id >= 1 && id <= 39) ||
          (_testament == 2 && id >= 40);
      return matchSearch && matchTestament;
    }).toList();
  }

  void _showVersionPicker() {
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Consumer<BibleProvider>(
        builder: (context, provider, _) => Container(
          color: surface,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Select Version',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: label,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                Container(height: 0.5, color: CupertinoColors.separator),
                ...provider.versions.map((version) {
                  final isSelected = version.id == provider.currentVersion?.id;
                  return GestureDetector(
                    onTap: () {
                      provider.setCurrentVersion(version);
                      Navigator.pop(ctx);
                      setState(() {
                        _isLoading = true;
                        _selectedBook = null;
                        _hasChanges = true;
                      });
                      _loadBooks();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? CupertinoIcons.checkmark_circle_fill
                                : CupertinoIcons.circle,
                            color: isSelected ? primary : secondaryLabel,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  version.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: label,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                Text(
                                  version.description.replaceAll(
                                    RegExp(r'<[^>]*>|&[^;]+;'),
                                    '',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: secondaryLabel,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                Container(height: 0.5, color: CupertinoColors.separator),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, AppRoutes.manager);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.cloud_download,
                          color: primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Download More Bibles',
                          style: TextStyle(
                            fontSize: 16,
                            color: primary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final fillColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);

    if (_isLoading) {
      return const CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text("Select Book")),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleBack();
      },
      child: CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          middle: const Text("Select Book"),
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _handleBack,
            child: const Icon(CupertinoIcons.back, size: 22),
          ),
          trailing: Consumer<BibleProvider>(
            builder: (context, provider, _) => CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _showVersionPicker,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(CupertinoIcons.globe, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    provider.currentVersion?.id ?? 'Version',
                    style: TextStyle(
                      fontSize: 14,
                      color: primary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: SafeArea(
          child: _selectedBook == null
              ? _buildBookList(label, secondaryLabel, primary, fillColor)
              : _buildChapterGrid(
                  label,
                  secondaryLabel,
                  primary,
                  surface,
                  fillColor,
                ),
        ),
      ),
    );
  }

  Widget _buildBookList(
    Color label,
    Color secondaryLabel,
    Color primary,
    Color fillColor,
  ) {
    final books = _filteredBooks;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: CupertinoSearchTextField(
            controller: _searchController,
            placeholder: 'Search books...',
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: CupertinoSlidingSegmentedControl<int>(
            groupValue: _testament,
            onValueChanged: (v) => setState(() => _testament = v ?? 0),
            children: const {
              0: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('All'),
              ),
              1: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('OT'),
              ),
              2: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('NT'),
              ),
            },
          ),
        ),
        Expanded(
          child: books.isEmpty
              ? Center(
                  child: Text(
                    'No books found',
                    style: TextStyle(
                      color: secondaryLabel,
                      decoration: TextDecoration.none,
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (_, i) {
                    final bookName = books[i];
                    final isOT = _isOT(bookName);
                    final otColor = CupertinoColors.systemBlue;
                    final ntColor = CupertinoColors.systemGreen;
                    final badgeColor = isOT ? otColor : ntColor;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedBook = bookName),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: CupertinoColors.separator,
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                isOT ? 'OT' : 'NT',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: badgeColor,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                bookName,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: label,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            Text(
                              '${(_booksData[bookName]?['chapters'] as List?)?.length ?? 0} ch',
                              style: TextStyle(
                                fontSize: 13,
                                color: secondaryLabel,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(width: 8),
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
      ],
    );
  }

  void _handleBack() {
    final versionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';

    int resolvedBook;

    if (_selectedBook != null) {
      resolvedBook = _booksData[_selectedBook]?['id'] as int? ?? 0;
    } else if (_hasChanges) {
      resolvedBook = _incomingBookId ?? 0;
    } else if (bookFileArg != null) {
      resolvedBook = bookFileArg is int
          ? bookFileArg!
          : (_booksData[bookFileArg]?['id'] as int? ?? 0);
    } else {
      resolvedBook = 0;
    }

    Navigator.pop(context, {
      "bookFile": resolvedBook,
      "chapter": chapterArg,
      "versionId": versionFile,
    });
  }

  Widget _buildChapterGrid(
    Color label,
    Color secondaryLabel,
    Color primary,
    Color surface,
    Color fillColor,
  ) {
    final chapters =
        (_booksData[_selectedBook]?['chapters'] as List?)?.cast<String>() ?? [];
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _selectedBook = null),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: CupertinoColors.separator,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(CupertinoIcons.chevron_left, color: primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _selectedBook ?? '',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: label,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                Text(
                  '${chapters.length} chapters',
                  style: TextStyle(
                    fontSize: 14,
                    color: secondaryLabel,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, constraints) {
              final cols = constraints.maxWidth > 600
                  ? 10
                  : (constraints.maxWidth > 400 ? 6 : 5);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: chapters.length,
                itemBuilder: (_, i) {
                  final chapter = int.tryParse(chapters[i]) ?? (i + 1);
                  return GestureDetector(
                    onTap: () => _selectChapter(chapter),
                    child: Container(
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$chapter',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
