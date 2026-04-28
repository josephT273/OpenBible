import 'package:flutter/cupertino.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:provider/provider.dart';

class ChooseBookScreen extends StatefulWidget {
  const ChooseBookScreen({super.key});

  @override
  State<ChooseBookScreen> createState() => _ChooseBookScreenState();
}

class _ChooseBookScreenState extends State<ChooseBookScreen> {
  Map<String, List<String>> _booksData = {};
  bool _isLoading = true;
  String? _selectedBook;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final bibleProvider = context.read<BibleProvider>();
    final versionFile = bibleProvider.currentVersion?.file ?? '';
    try {
      final books = await getBooksList(versionFile);
      if (mounted) {
        setState(() {
          _booksData = books;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _selectChapter(int chapter) {
    final bibleProvider = context.read<BibleProvider>();
    final versionFile = bibleProvider.currentVersion?.file ?? '';
    Navigator.pop(context, {
      "bookFile": _selectedBook,
      "chapter": chapter,
      "versionId": versionFile,
    });
  }

  void _showVersionPicker(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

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
                      color: onSurface,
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
                      });
                      _loadBooks();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Icon(
                            isSelected ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                            color: isSelected ? primary : onSurfaceVariant,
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
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    color: onSurface,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                Text(
                                  version.description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: onSurfaceVariant,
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;

    if (_isLoading) {
      return const CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text("Select Book")),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text("Select Book"),
        trailing: Consumer<BibleProvider>(
          builder: (context, provider, _) => CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => _showVersionPicker(context),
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
            ? _buildBookList(onSurface, onSurfaceVariant, primary)
            : _buildChapterGrid(onSurface, onSurfaceVariant, primary, surface, surfaceVariant),
      ),
    );
  }

  Widget _buildBookList(Color onSurface, Color onSurfaceVariant, Color primary) {
    final books = _booksData.keys.toList();
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, index) {
        final bookName = books[index];
        final chapterCount = _booksData[bookName]?.length ?? 0;
        return GestureDetector(
          onTap: () => setState(() => _selectedBook = bookName),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: CupertinoColors.separator, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(CupertinoIcons.book, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    bookName,
                    style: TextStyle(
                      fontSize: 16,
                      color: onSurface,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                Text(
                  '$chapterCount chapters',
                  style: TextStyle(
                    fontSize: 14,
                    color: onSurfaceVariant,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(CupertinoIcons.chevron_right, size: 16, color: onSurfaceVariant),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChapterGrid(
    Color onSurface,
    Color onSurfaceVariant,
    Color primary,
    Color surface,
    Color surfaceVariant,
  ) {
    final chapters = _booksData[_selectedBook] ?? [];
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _selectedBook = null),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: CupertinoColors.separator, width: 0.5),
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
                      color: onSurface,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                Text(
                  '${chapters.length} chapters',
                  style: TextStyle(
                    fontSize: 14,
                    color: onSurfaceVariant,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final crossAxisCount = screenWidth > 600 ? 10 : (screenWidth > 400 ? 6 : 5);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final chapter = int.tryParse(chapters[index]) ?? (index + 1);
                  return GestureDetector(
                    onTap: () => _selectChapter(chapter),
                    child: Container(
                      decoration: BoxDecoration(
                        color: surfaceVariant,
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
