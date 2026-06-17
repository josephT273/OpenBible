import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/theme/tokens.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final List<VerseBookmark> _bookmarks = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    final bookmarks = await AppDatabase.instance.getAllBookmarks();
    // Sort newest first
    bookmarks.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    if (mounted) {
      setState(() {
        _bookmarks
          ..clear()
          ..addAll(bookmarks);
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteBookmark(VerseBookmark bookmark) async {
    await AppDatabase.instance.deleteBookmark(bookmark);
    await _loadBookmarks();
  }

  Future<void> _navigateToVerse(VerseBookmark bookmark) async {
    final box = await Hive.openBox('settings');
    await box.put('lastBook', bookmark.book);
    await box.put('lastChapter', bookmark.chapter);
    await box.put('lastVerse', bookmark.verse.toString());
    if (mounted) Navigator.pop(context, {'navigateToVerse': true});
  }

  List<VerseBookmark> get _filtered {
    if (_searchQuery.isEmpty) return _bookmarks;
    final q = _searchQuery.toLowerCase();
    return _bookmarks
        .where(
          (b) =>
              b.verseReference.toLowerCase().contains(q) ||
              b.verseText.toLowerCase().contains(q),
        )
        .toList();
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date).inDays;
    if (diff == 0) return "Today";
    if (diff == 1) return "Yesterday";
    if (diff < 7) return "$diff days ago";
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: _isSearching
            ? CupertinoTextField(
                controller: _searchController,
                placeholder: "Search bookmarks...",
                decoration: null,
                autofocus: true,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: TextStyle(color: label, decoration: TextDecoration.none),
              )
            : const Text('Bookmarked Verses'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) {
              _searchController.clear();
              _searchQuery = '';
            }
          }),
          child: Icon(
            _isSearching ? CupertinoIcons.xmark : CupertinoIcons.search,
            color: primary,
          ),
        ),
      ),
      child: SafeArea(
        child: _isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : _filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.bookmark,
                        size: AppIconSize.hero + 16,
                        color: secondaryLabel,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No results found'
                            : 'No bookmarks yet',
                        style: TextStyle(
                          fontSize: AppFontSize.title,
                          fontWeight: AppFontWeight.medium,
                          color: label,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      if (_searchQuery.isEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Long press on a verse to bookmark it',
                          style: TextStyle(
                            fontSize: AppFontSize.body,
                            color: secondaryLabel,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ],
                  ),
                )
            : ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final bookmark = _filtered[index];
                  return GestureDetector(
                    onTap: () => _navigateToVerse(bookmark),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: AppRadius.mdBr,
                        border: Border.all(
                          color: bookmark.color != null
                              ? Color(bookmark.color!)
                              : primary,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                CupertinoIcons.bookmark_fill,
                                color: bookmark.color != null
                                    ? Color(bookmark.color!)
                                    : primary,
                                size: AppIconSize.medium,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  bookmark.verseReference,
                                  style: TextStyle(
                                    fontSize: AppFontSize.body + 1,
                                    fontWeight: AppFontWeight.bold,
                                    color: label,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                              CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: () => _deleteBookmark(bookmark),
                                minimumSize: Size(0, 0),
                                child: const Icon(
                                  CupertinoIcons.delete,
                                  color: CupertinoColors.destructiveRed,
                                  size: AppIconSize.medium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            bookmark.verseText,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSize.body,
                              color: label,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _formatDate(bookmark.dateAdded),
                            style: TextStyle(
                              fontSize: AppFontSize.caption + 1,
                              color: secondaryLabel,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
