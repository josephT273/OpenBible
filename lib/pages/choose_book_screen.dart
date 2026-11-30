import 'package:flutter/material.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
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
  String? _expandedBook;
  int _selectedChapter = 1;
  String _searchQuery = '';
  int _testament = 0; // 0 = All, 1 = OT, 2 = NT
  late String _initialVersionFile;
  bool _initializedFromArgs = false;
  int? _initialBookId;
  int? _initialChapter;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initialVersionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';
    _loadBooks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromArgs && _booksData.isNotEmpty) {
      _applyInitialArgs();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _applyInitialArgs() async {
    _initializedFromArgs = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    int? initialBookId;
    int? initialChapter;

    if (args is Map) {
      initialBookId = args['bookFile'] as int?;
      initialChapter = args['chapter'] as int?;
    }

    if (initialBookId == null) {
      final settings = SettingsService.instance;
      final versionFile =
          context.read<BibleProvider>().currentVersion?.file ?? '';
      final rawBook =
          settings.get('lastBook_$versionFile') ?? settings.get('lastBook');
      final rawChapter =
          settings.get('lastChapter_$versionFile') ?? settings.get('lastChapter');
      if (rawBook is int) {
        initialBookId = rawBook;
      } else if (rawBook is String && rawBook.isNotEmpty) {
        initialBookId = await getBookId(rawBook, versionFile);
      }
      if (rawChapter is int && rawChapter > 0) {
        initialChapter = rawChapter;
      }
    }

    _initialBookId = initialBookId;
    _initialChapter = initialChapter;

    if (initialBookId != null && _booksData.isNotEmpty) {
      for (final entry in _booksData.entries) {
        if (entry.value['id'] == initialBookId) {
          if (mounted) {
            setState(() {
              _expandedBook = entry.key;
              _selectedChapter = initialChapter ?? 1;
            });
          }
          break;
        }
      }
    }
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
        if (!_initializedFromArgs) {
          _applyInitialArgs();
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onBookTapped(String bookName) {
    if (_expandedBook == bookName) {
      setState(() => _expandedBook = null);
    } else {
      setState(() {
        _expandedBook = bookName;
      });
    }
  }

  void _navigateToChapter(String bookName, int chapter) {
    final versionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';
    final bookId = _booksData[bookName]?['id'] as int? ?? 0;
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
      title: 'Select Bible Version',
      maxHeight: 420,
      bottom: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.manager);
            },
            icon: const Icon(Icons.cloud_download_outlined, size: 20),
            label: const Text('Download More Bibles'),
          ),
        ),
      ),
      child: Consumer<BibleProvider>(
        builder: (context, provider, _) => ListView(
          shrinkWrap: true,
          children: provider.versions.map((version) {
            final isSelected = version.id == provider.currentVersion?.id;
            final primary = Theme.of(context).colorScheme.primary;
            return ListTile(
              leading: Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isSelected
                    ? primary
                    : context.appThemeColors.textSecondary,
              ),
              title: Text(
                version.name,
                style: TextStyle(
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                  color: context.appThemeColors.textPrimary,
                ),
              ),
              subtitle: Text(
                version.description.replaceAll(
                  RegExp(r'<[^>]*>|&[^;]+;'),
                  '',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.appThemeColors.textSecondary),
              ),
              onTap: () {
                provider.setCurrentVersion(version);
                Navigator.pop(context);
                setState(() {
                  _isLoading = true;
                  _expandedBook = null;
                });
                _loadBooks();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _handleBack() async {
    final currentVersionFile =
        context.read<BibleProvider>().currentVersion?.file ?? '';
    if (currentVersionFile != _initialVersionFile) {
      final bookKey = _initialBookId ?? 1;
      final chapter = _initialChapter ?? _selectedChapter;
      final settings = SettingsService.instance;
      await settings.put("lastVersion", currentVersionFile);
      await settings.put("lastBook", bookKey);
      await settings.put("lastChapter", chapter);
      await settings.put("lastBook_$currentVersionFile", bookKey);
      await settings.put("lastChapter_$currentVersionFile", chapter);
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

    if (_isLoading) {
      return const Scaffold(
        appBar: AppTopBar(titleText: 'Choose Passage'),
        body: Center(child: CircularProgressIndicator()),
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
          titleText: 'Choose Passage',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
          actions: [
            Consumer<BibleProvider>(
              builder: (context, provider, _) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  avatar: Icon(Icons.auto_stories_rounded, size: 16, color: primary),
                  label: Text(
                    provider.currentVersion?.id ?? 'Version',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                  onPressed: _showVersionPicker,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(),
              _buildTestamentSelector(),
              const SizedBox(height: 8),
              Expanded(child: _buildBookList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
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
          fillColor: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withValues(alpha: 0.5),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildTestamentSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('All')),
            ButtonSegment(value: 1, label: Text('Old Testament')),
            ButtonSegment(value: 2, label: Text('New Testament')),
          ],
          selected: {_testament},
          onSelectionChanged: (val) {
            if (val.isNotEmpty) {
              setState(() => _testament = val.first);
            }
          },
        ),
      ),
    );
  }

  Widget _buildBookList() {
    final books = _filteredBooks;
    if (books.isEmpty) {
      return const AppEmptyState(
        icon: Icons.menu_book_rounded,
        title: 'No books found',
        subtitle: 'Try a different search query or testament filter',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: books.length,
      itemBuilder: (context, i) {
        final bookName = books[i];
        final isExpanded = _expandedBook == bookName;
        final isOT = _isOT(bookName);
        final chapters =
            (_booksData[bookName]?['chapters'] as List?)?.cast<String>() ?? [];

        return _BookExpansionCard(
          key: ValueKey(bookName),
          bookName: bookName,
          isOT: isOT,
          chaptersCount: chapters.length,
          isExpanded: isExpanded,
          onTap: () => _onBookTapped(bookName),
          expandedChild: isExpanded
              ? _buildExpandedBookContent(bookName, chapters)
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildExpandedBookContent(String bookName, List<String> chapters) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(
            height: 1,
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 12),
          // Section header: Chapters
          Row(
            children: [
              Text(
                'Select Chapter',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: secondaryLabel,
                ),
              ),
              const Spacer(),
              if (_selectedChapter > 0 && _expandedBook == bookName)
                Text(
                  'Current: Ch $_selectedChapter',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Chapter chips - tapping any chapter directly opens that chapter
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 500
                  ? 8
                  : (constraints.maxWidth > 350 ? 6 : 5);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.1,
                ),
                itemCount: chapters.length,
                itemBuilder: (context, idx) {
                  final chapNum = int.tryParse(chapters[idx]) ?? (idx + 1);
                  final isSelected =
                      _expandedBook == bookName && chapNum == _selectedChapter;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _navigateToChapter(bookName, chapNum),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.outlineVariant.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$chapNum',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? colorScheme.onPrimary
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BookExpansionCard extends StatelessWidget {
  final String bookName;
  final bool isOT;
  final int chaptersCount;
  final bool isExpanded;
  final VoidCallback onTap;
  final Widget expandedChild;

  const _BookExpansionCard({
    super.key,
    required this.bookName,
    required this.isOT,
    required this.chaptersCount,
    required this.isExpanded,
    required this.onTap,
    required this.expandedChild,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    final badgeBg = isOT
        ? colorScheme.primaryContainer.withValues(alpha: 0.6)
        : colorScheme.tertiaryContainer.withValues(alpha: 0.6);
    final badgeColor = isOT
        ? colorScheme.onPrimaryContainer
        : colorScheme.onTertiaryContainer;
    final badgeLabel = isOT ? 'OT' : 'NT';

    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.zero,
      borderRadius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      bookName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isExpanded ? FontWeight.bold : FontWeight.w600,
                        color: isExpanded ? colorScheme.primary : label,
                      ),
                    ),
                  ),
                  Text(
                    '$chaptersCount ch',
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: isExpanded ? colorScheme.primary : secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: expandedChild,
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}
