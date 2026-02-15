import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final List<Note> _bookmarks = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      body: const Center(child: CircularProgressIndicator()),
    );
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
      return bookmark.verseReference?.toLowerCase().contains(queryLower) ==
              true ||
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
