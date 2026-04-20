import 'package:flutter/material.dart';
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
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadBookChapters(String bookName) async {
    if (!_booksData.containsKey(bookName)) return;

    setState(() {
      _selectedBook = bookName;
    });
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

  void _showVersionPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer<BibleProvider>(
        builder: (context, provider, _) => ListView.builder(
          shrinkWrap: true,
          itemCount: provider.versions.length,
          itemBuilder: (context, index) {
            final version = provider.versions[index];
            final isSelected = version.id == provider.currentVersion?.id;
            return ListTile(
              leading: Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              title: Text(version.name),
              subtitle: Text(
                version.description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text("Select Book")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Book"),
        actions: [
          Consumer<BibleProvider>(
            builder: (context, provider, _) => TextButton.icon(
              onPressed: _showVersionPicker,
              icon: const Icon(Icons.translate, size: 18),
              label: Text(provider.currentVersion?.id ?? 'Version'),
            ),
          ),
        ],
      ),
      body: _selectedBook == null ? _buildBookList() : _buildChapterGrid(),
    );
  }

  Widget _buildBookList() {
    final books = _booksData.keys.toList();

    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, index) {
        final bookName = books[index];
        final chapterCount = _booksData[bookName]?.length ?? 0;

        return ListTile(
          leading: const Icon(Icons.menu_book),
          title: Text(bookName),
          trailing: Text('$chapterCount chapters'),
          onTap: () => _loadBookChapters(bookName),
        );
      },
    );
  }

  Widget _buildChapterGrid() {
    final chapters = _booksData[_selectedBook] ?? [];

    return Column(
      children: [
        ListTile(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                _selectedBook = null;
              });
            },
          ),
          title: Text(_selectedBook ?? ''),
          subtitle: Text('${chapters.length} chapters'),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final crossAxisCount = screenWidth > 600
                  ? 10
                  : (screenWidth > 400 ? 6 : 5);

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
                  return SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _selectChapter(chapter),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        '$chapter',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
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
