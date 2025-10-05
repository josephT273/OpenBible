import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/services/sync_service.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final supabase = Supabase.instance.client;
  late SyncService _syncService;
  List<Note> _bookmarks = [];
  bool _isLoading = true;
  String _searchQuery = '';
  User? user;

  @override
  void initState() {
    super.initState();
    _syncService = SyncService();
    _syncService.addListener(_onSyncServiceChanged);
    _initialize();
  }

  @override
  void dispose() {
    _syncService.removeListener(_onSyncServiceChanged);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh bookmarks when screen becomes visible
    _loadBookmarks();
  }

  void _onSyncServiceChanged() {
    // Refresh bookmarks when sync service changes
    if (mounted) {
      _loadBookmarks();
    }
  }

  Future<void> _initialize() async {
    user = supabase.auth.currentUser;
    if (user != null) {
      await _syncService.initialize();
      _loadBookmarks();
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _loadBookmarks() {
    final allNotes = _syncService.getNotes();
    print('BookmarksScreen: Loaded ${allNotes.length} total notes');
    
    // Debug: Print all notes to see their properties
    for (int i = 0; i < allNotes.length; i++) {
      final note = allNotes[i];
      print('Note $i: title="${note.title}", isBookmark=${note.isBookmark}, verseReference="${note.verseReference}"');
    }
    
    final bookmarkNotes = allNotes.where((note) => note.isBookmark).toList();
    print('BookmarksScreen: Bookmarked notes: ${bookmarkNotes.length}');
    
    if (mounted) {
      setState(() {
        _bookmarks = bookmarkNotes;
        _bookmarks.sort((a, b) => b.date.compareTo(a.date));
        print('BookmarksScreen: Final bookmarks count: ${_bookmarks.length}');
      });
    }
  }

  List<Note> get _filteredBookmarks {
    if (_searchQuery.isEmpty) return _bookmarks;
    
    return _bookmarks.where((bookmark) {
      final query = _searchQuery.toLowerCase();
      return bookmark.verseReference?.toLowerCase().contains(query) == true ||
             bookmark.content.toLowerCase().contains(query) ||
             bookmark.title.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _deleteBookmark(Note bookmark) async {
    if (user == null) return;
    
    await _syncService.deleteNote(bookmark.id);
    if (mounted) {
      _loadBookmarks();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bookmark removed'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    
    return ChangeNotifierProvider.value(
      value: _syncService,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bookmarked Verses'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                showSearch(
                  context: context,
                  delegate: BookmarkSearchDelegate(_bookmarks),
                );
              },
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _bookmarks.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: () async {
                      await _syncService.forceSync();
                      _loadBookmarks();
                    },
                    child: _buildBookmarksList(fontSettings),
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No bookmarked verses yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bookmark verses while reading to see them here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarksList(FontSettingsProvider fontSettings) {
    final filteredBookmarks = _filteredBookmarks;
    
    return Column(
      children: [
        if (_searchQuery.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${filteredBookmarks.length} bookmark${filteredBookmarks.length == 1 ? '' : 's'} found',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: filteredBookmarks.length,
            itemBuilder: (context, index) {
              final bookmark = filteredBookmarks[index];
              return _buildBookmarkCard(bookmark, fontSettings);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookmarkCard(Note bookmark, FontSettingsProvider fontSettings) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bookmark,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    bookmark.verseReference ?? 'Unknown Verse',
                    style: TextStyle(
                      fontFamily: fontSettings.fontFamily,
                      fontSize: fontSettings.fontSize,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') {
                      _deleteBookmark(bookmark);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Remove Bookmark', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (bookmark.verse != null && bookmark.verse!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  bookmark.verse!,
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize - 1,
                    height: 1.4,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            if (bookmark.content.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                bookmark.content,
                style: TextStyle(
                  fontFamily: fontSettings.fontFamily,
                  fontSize: fontSettings.fontSize - 2,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _formatDate(bookmark.date),
              style: TextStyle(
                fontFamily: fontSettings.fontFamily,
                fontSize: fontSettings.fontSize - 3,
                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return "Today";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return "${difference.inDays} days ago";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }
}

class BookmarkSearchDelegate extends SearchDelegate {
  final List<Note> bookmarks;

  BookmarkSearchDelegate(this.bookmarks);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    final filteredBookmarks = bookmarks.where((bookmark) {
      final queryLower = query.toLowerCase();
      return bookmark.verseReference?.toLowerCase().contains(queryLower) == true ||
             bookmark.content.toLowerCase().contains(queryLower) ||
             bookmark.title.toLowerCase().contains(queryLower);
    }).toList();

    return ListView.builder(
      itemCount: filteredBookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = filteredBookmarks[index];
        return ListTile(
          leading: const Icon(Icons.bookmark),
          title: Text(bookmark.verseReference ?? 'Unknown Verse'),
          subtitle: Text(bookmark.content),
          onTap: () {
            close(context, bookmark);
          },
        );
      },
    );
  }
}
