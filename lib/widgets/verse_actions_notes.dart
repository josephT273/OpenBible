import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:share_plus/share_plus.dart';

class VerseActionsNotes extends StatefulWidget {
  final String verseText;
  final String verseReference;
  final String book;
  final int chapter;
  final String verse;
  final VoidCallback? onBookmarkChanged;

  const VerseActionsNotes({
    super.key,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verse,
    this.onBookmarkChanged,
  });

  @override
  State<VerseActionsNotes> createState() => _VerseActionsNotesState();
}

class _VerseActionsNotesState extends State<VerseActionsNotes> {
  bool _isBookmarked = false;
  late AppDatabase _db;

  @override
  void initState() {
    super.initState();
    _db = AppDatabase.instance;
    _checkBookmark();
  }

  Future<void> _checkBookmark() async {
    final bookmarks = await _db.getAllBookmarks();
    final exists = bookmarks.any(
      (b) => b.verseReference == widget.verseReference,
    );
    if (mounted) {
      setState(() => _isBookmarked = exists);
    }
  }

  Future<void> _toggleBookmark() async {
    if (_isBookmarked) {
      final bookmarks = await _db.getAllBookmarks();
      final bookmark = bookmarks.firstWhere(
        (b) => b.verseReference == widget.verseReference,
      );
      await _db.deleteBookmark(bookmark);
    } else {
      final bookmark = VerseBookmark(
        verseText: widget.verseText,
        verseReference: widget.verseReference,
        book: widget.book,
        chapter: widget.chapter,
        verse: int.tryParse(widget.verse) ?? 1,
        dateAdded: DateTime.now(),
      );
      await _db.addBookmark(bookmark);
    }

    setState(() => _isBookmarked = !_isBookmarked);
    widget.onBookmarkChanged?.call();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isBookmarked ? 'Verse bookmarked' : 'Bookmark removed',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4.0,
      runSpacing: 4.0,
      children: [
        IconButton(
          onPressed: _copyVerse,
          icon: const Icon(Icons.copy),
          tooltip: 'Copy verse',
          style: IconButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        IconButton(
          onPressed: _shareVerse,
          icon: const Icon(Icons.share),
          tooltip: 'Share verse',
          style: IconButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        IconButton(
          onPressed: _toggleBookmark,
          icon: Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border),
          tooltip: _isBookmarked ? 'Remove bookmark' : 'Add bookmark',
          style: IconButton.styleFrom(
            foregroundColor: _isBookmarked
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  void _copyVerse() {
    final text = '${widget.verseText}\n\n${widget.verseReference}';
    Clipboard.setData(ClipboardData(text: text));
    Platform.isAndroid && Platform.isIOS
        ? Fluttertoast.showToast(msg: 'Verse copied to clipboard')
        : null;
  }

  void _shareVerse() {
    final text = '${widget.verseText}\n\n${widget.verseReference}';
    Share.share(text, subject: 'Bible Verse: ${widget.verseReference}');
  }
}
