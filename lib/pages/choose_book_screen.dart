import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/glass_bottom_sheet.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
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
    GlassBottomSheet.show(
      context,
      title: 'Select Version',
      maxHeight: 360,
      bottom: GestureDetector(
        onTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.manager);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md + 2,
          ),
          child: Row(
            children: [
              Icon(
                CupertinoIcons.cloud_download,
                color: CupertinoTheme.of(context).primaryColor,
                size: AppIconSize.medium,
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Text(
                'Download More Bibles',
                style: TextStyle(
                  fontSize: AppFontSize.bodyLarge,
                  color: CupertinoTheme.of(context).primaryColor,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
      child: Consumer<BibleProvider>(
        builder: (context, provider, _) => ListView(
          children: [
            ...provider.versions.map((version) {
              final isSelected = version.id == provider.currentVersion?.id;
              return GestureDetector(
                onTap: () {
                  provider.setCurrentVersion(version);
                  Navigator.pop(context);
                  setState(() {
                    _isLoading = true;
                    _selectedBook = null;
                  });
                  _loadBooks();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md + 2,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: context.appThemeColors.divider.withValues(
                          alpha: 0.3,
                        ),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.circle,
                        color: isSelected
                            ? CupertinoTheme.of(context).primaryColor
                            : context.appThemeColors.textSecondary,
                        size: AppIconSize.medium,
                      ),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              version.name,
                              style: TextStyle(
                                fontSize: AppFontSize.bodyLarge,
                                fontWeight: isSelected
                                    ? AppFontWeight.semibold
                                    : AppFontWeight.regular,
                                color: context.appThemeColors.textPrimary,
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
                                fontSize: AppFontSize.caption + 1,
                                color: context.appThemeColors.textSecondary,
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;

    if (_isLoading) {
      return CupertinoPageScaffold(
        backgroundColor: surface,
        navigationBar: GlassNavigationBar(middle: Text('Select Book')),
        child: const Center(child: CupertinoActivityIndicator()),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleBack();
      },
      child: CupertinoPageScaffold(
        backgroundColor: surface,
        navigationBar: GlassNavigationBar(
          middle: const Text('Select Book'),
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _handleBack,
            child: const Icon(
              CupertinoIcons.back,
              size: AppIconSize.medium + 2,
            ),
          ),
          trailing: Consumer<BibleProvider>(
            builder: (context, provider, _) => CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _showVersionPicker,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.globe,
                    size: AppIconSize.small + 2,
                    color: primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    provider.currentVersion?.id ?? 'Version',
                    style: TextStyle(
                      fontSize: AppFontSize.caption + 2,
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
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: CupertinoSearchTextField(
            controller: _searchController,
            placeholder: 'Search books...',
            onChanged: (v) => setState(() => _searchQuery = v),
            style: TextStyle(
              fontSize: AppFontSize.bodyLarge,
              color: label,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs + 2,
          ),
          child: CupertinoSlidingSegmentedControl<int>(
            groupValue: _testament,
            onValueChanged: (v) => setState(() => _testament = v ?? 0),
            children: const {
              0: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2),
                child: Text('All'),
              ),
              1: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2),
                child: Text('OT'),
              ),
              2: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2),
                child: Text('NT'),
              ),
            },
          ),
        ),
        Expanded(
          child: books.isEmpty
              ? AppEmptyState(
                  icon: CupertinoIcons.book,
                  title: 'No books found',
                  subtitle: 'Try a different search or filter',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: books.length,
                  itemBuilder: (_, i) {
                    final bookName = books[i];
                    final isOT = _isOT(bookName);
                    final badgeColor = isOT
                        ? CupertinoColors.systemBlue
                        : CupertinoColors.systemGreen;
                    final badgeLabel = isOT ? 'OT' : 'NT';
                    return GlassCard(
                      margin: EdgeInsets.only(bottom: AppSpacing.sm),
                      onTap: () => setState(() => _selectedBook = bookName),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: AppRadius.smBr,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              badgeLabel,
                              style: TextStyle(
                                fontSize: AppFontSize.micro,
                                fontWeight: AppFontWeight.bold,
                                color: badgeColor,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 4),
                          Expanded(
                            child: Text(
                              bookName,
                              style: TextStyle(
                                fontSize: AppFontSize.bodyLarge,
                                color: label,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                          Text(
                            '${(_booksData[bookName]?['chapters'] as List?)?.length ?? 0} ch',
                            style: TextStyle(
                              fontSize: AppFontSize.caption + 1,
                              color: secondaryLabel,
                              decoration: TextDecoration.none,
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
        GestureDetector(
          onTap: () => setState(() => _selectedBook = null),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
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
                    borderRadius: AppRadius.smBr,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    CupertinoIcons.chevron_left,
                    color: primary,
                    size: AppIconSize.medium,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookName,
                        style: TextStyle(
                          fontSize: AppFontSize.title,
                          fontWeight: AppFontWeight.semibold,
                          color: label,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      Text(
                        '${chapters.length} chapters',
                        style: TextStyle(
                          fontSize: AppFontSize.caption + 1,
                          color: secondaryLabel,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  CupertinoIcons.text_alignleft,
                  size: AppIconSize.medium,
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
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg + 40,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: AppSpacing.sm + 2,
                  mainAxisSpacing: AppSpacing.sm + 2,
                  childAspectRatio: 1.0,
                ),
                itemCount: chapters.length,
                itemBuilder: (_, i) {
                  final chapter = int.tryParse(chapters[i]) ?? (i + 1);
                  return GestureDetector(
                    onTap: () => _selectChapter(chapter),
                    child: Container(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: AppRadius.mdBr,
                        border: Border.all(
                          color: context.appThemeColors.divider.withValues(
                            alpha: 0.25,
                          ),
                          width: 0.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: CupertinoColors.black.withValues(
                              alpha: 0.04,
                            ),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$chapter',
                        style: TextStyle(
                          fontSize: AppFontSize.bodyLarge,
                          fontWeight: AppFontWeight.semibold,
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
