import 'package:flutter/cupertino.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/providers/bible_provider.dart';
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
    Navigator.pop(context, {
      "bookFile": _selectedBook,
      "chapter": chapter,
      "versionId": versionFile,
    });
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
                const SizedBox(height: 8),
                Container(height: 0.5, color: CupertinoColors.separator),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/manager');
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

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text("Select Book"),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.pop(context),
              child: const Icon(CupertinoIcons.back, size: 22),
            ),
          ],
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
            ? _buildBookList(label, secondaryLabel, primary)
            : _buildChapterGrid(
                label,
                secondaryLabel,
                primary,
                surface,
                fillColor,
              ),
      ),
    );
  }

  Widget _buildBookList(Color label, Color secondaryLabel, Color primary) {
    final books = _booksData.keys.toList();
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (_, i) {
        final bookName = books[i];
        return GestureDetector(
          onTap: () => setState(() => _selectedBook = bookName),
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
                const Icon(CupertinoIcons.book, size: 20),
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
                  '${_booksData[bookName]?.length ?? 0} chapters',
                  style: TextStyle(
                    fontSize: 14,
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
    );
  }

  Widget _buildChapterGrid(
    Color label,
    Color secondaryLabel,
    Color primary,
    Color surface,
    Color fillColor,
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
              final w = constraints.maxWidth;
              final cols = w > 600 ? 10 : (w > 400 ? 6 : 5);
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
