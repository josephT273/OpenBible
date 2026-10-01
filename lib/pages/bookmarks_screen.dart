import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/app_top_bar.dart';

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
    if (mounted) {
      Navigator.pop(context, {
        'navigateToVerse': true,
        'book': bookmark.book,
        'chapter': bookmark.chapter,
        'verse': bookmark.verse.toString(),
      });
    }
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
    final primary = Theme.of(context).colorScheme.primary;
    final surface = Theme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppTopBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: "Search bookmarks...",
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
                style: TextStyle(
                  fontSize: AppFontSize.bodyLarge,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              )
            : const Text('Bookmarked Verses'),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: primary,
            ),
            tooltip: _isSearching ? 'Close search' : 'Search',
            onPressed: () => setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) {
                _searchController.clear();
                _searchQuery = '';
              }
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _filtered.isEmpty
                ? (_searchQuery.isNotEmpty
                    ? const AppEmptyState(
                        icon: Icons.search,
                        title: 'No results found',
                        subtitle: 'Try a different search term',
                      )
                    : const AppEmptyState(
                        icon: Icons.bookmark_border,
                        title: 'No bookmarks yet',
                        subtitle: 'Long press on a verse to bookmark it',
                      ))
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: _filtered.length,
                    itemBuilder: (context, index) {
                      final bookmark = _filtered[index];
                      final accentColor = bookmark.color != null
                          ? Color(bookmark.color!)
                          : primary;
                      return AppCard(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: EdgeInsets.zero,
                        onTap: () => _navigateToVerse(bookmark),
                        child: Row(
                          children: [
                            Container(
                              width: 5,
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(AppRadius.sm),
                                  bottomLeft: Radius.circular(AppRadius.sm),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: AppSpacing.cardPadding,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.bookmark,
                                          color: accentColor,
                                          size: AppIconSize.medium,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            bookmark.verseReference,
                                            style: TextStyle(
                                              fontSize: AppFontSize.body + 1,
                                              fontWeight: AppFontWeight.semibold,
                                              color: label,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 36,
                                            minHeight: 36,
                                          ),
                                          onPressed: () =>
                                              _deleteBookmark(bookmark),
                                          icon: Icon(
                                            Icons.delete_outline,
                                            color: errorColor,
                                            size: AppIconSize.medium,
                                          ),
                                          tooltip: 'Delete bookmark',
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
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
