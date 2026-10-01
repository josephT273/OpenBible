import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/app_top_bar.dart';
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
  late String _initialVersionFile;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initialVersionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';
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
    AppBottomSheet.show(
      context,
      title: 'Select Version',
      maxHeight: 380,
      actions: [
        ListTile(
          leading: Icon(
            Icons.cloud_download_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(
            'Download More Bibles',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, AppRoutes.manager);
          },
        ),
      ],
      child: Consumer<BibleProvider>(
        builder: (context, provider, _) => ListView(
          shrinkWrap: true,
          children: [
            ...provider.versions.map((version) {
              final isSelected = version.id == provider.currentVersion?.id;
              final primary = Theme.of(context).colorScheme.primary;
              return ListTile(
                leading: Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: isSelected ? primary : context.appThemeColors.textSecondary,
                ),
                title: Text(
                  version.name,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: context.appThemeColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  version.description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.appThemeColors.textSecondary),
                ),
                onTap: () {
                  provider.setCurrentVersion(version);
                  Navigator.pop(context);
                  setState(() {
                    _isLoading = true;
                    _selectedBook = null;
                  });
                  _loadBooks();
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _handleBack() async {
    final currentVersionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';
    if (currentVersionFile != _initialVersionFile) {
      final bookBox = await Hive.openBox("settings");
      final storedBook = bookBox.get("lastBook_$currentVersionFile");
      final storedChapter =
          bookBox.get("lastChapter_$currentVersionFile") ??
          bookBox.get("lastChapter");
      final bookKey = storedBook is int
          ? storedBook
          : (storedBook is String && storedBook.isNotEmpty
              ? (await getBookId(storedBook, currentVersionFile) ?? 1)
              : 1);
      final chapter = storedChapter is int ? storedChapter : 1;
      if (mounted) {
        Navigator.pop(context, {
          "bookFile": bookKey,
          "chapter": chapter,
          "versionId": currentVersionFile,
        });
      }
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final surface = context.appThemeColors.surface;

    if (_isLoading) {
      return Scaffold(
        appBar: const AppTopBar(titleText: 'Select Book'),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        appBar: AppTopBar(
          titleText: 'Select Book',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
          actions: [
            Consumer<BibleProvider>(
              builder: (context, provider, _) => TextButton.icon(
                icon: Icon(Icons.language_rounded, size: 18, color: primary),
                label: Text(
                  provider.currentVersion?.id ?? 'Version',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
                onPressed: _showVersionPicker,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: _selectedBook == null
              ? _buildBookList(label, secondaryLabel, primary)
              : _buildChapterGrid(label, secondaryLabel, primary, surface),
        ),
      ),
    );
  }

  Widget _buildBookList(Color label, Color secondaryLabel, Color primary) {
    final books = _filteredBooks;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search books...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('All')),
                ButtonSegment(value: 1, label: Text('OT')),
                ButtonSegment(value: 2, label: Text('NT')),
              ],
              selected: {_testament},
              onSelectionChanged: (val) {
                if (val.isNotEmpty) {
                  setState(() => _testament = val.first);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: books.isEmpty
              ? const AppEmptyState(
                  icon: Icons.menu_book_rounded,
                  title: 'No books found',
                  subtitle: 'Try a different search or filter',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: books.length,
                  itemBuilder: (_, i) {
                    final bookName = books[i];
                    final isOT = _isOT(bookName);
                    final badgeColor = isOT ? Colors.blue : Colors.green;
                    final badgeLabel = isOT ? 'OT' : 'NT';
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      borderRadius: 12,
                      onTap: () => setState(() => _selectedBook = bookName),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              badgeLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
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
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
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
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: secondaryLabel,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildChapterGrid(
    Color label,
    Color secondaryLabel,
    Color primary,
    Color surface,
  ) {
    final chapters =
        (_booksData[_selectedBook]?['chapters'] as List?)?.cast<String>() ?? [];
    final bookName = _selectedBook ?? '';
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _selectedBook = null),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: context.appThemeColors.divider.withValues(alpha: 0.3),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: label,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      Text(
                        '${chapters.length} chapters',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryLabel,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.view_module_rounded,
                  size: 22,
                  color: secondaryLabel.withValues(alpha: 0.5),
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
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.0,
                ),
                itemCount: chapters.length,
                itemBuilder: (_, i) {
                  final chapter = int.tryParse(chapters[i]) ?? (i + 1);
                  return AppCard(
                    padding: EdgeInsets.zero,
                    borderRadius: 12,
                    onTap: () => _selectChapter(chapter),
                    child: Center(
                      child: Text(
                        '$chapter',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
