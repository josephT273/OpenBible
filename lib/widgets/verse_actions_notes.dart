import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/theme/app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    _checkBookmark();
  }

  Future<void> _checkBookmark() async {
    final bookmarks = await AppDatabase.instance.getAllBookmarks();
    if (mounted) {
      setState(
        () => _isBookmarked = bookmarks.any(
          (b) => b.verseReference == widget.verseReference,
        ),
      );
    }
  }

  Future<void> _toggleBookmark() async {
    if (_isBookmarked) {
      final bookmarks = await AppDatabase.instance.getAllBookmarks();
      final bookmark = bookmarks.firstWhere(
        (b) => b.verseReference == widget.verseReference,
      );
      await AppDatabase.instance.deleteBookmark(bookmark);
    } else {
      await AppDatabase.instance.addBookmark(
        VerseBookmark(
          verseText: widget.verseText,
          verseReference: widget.verseReference,
          book: widget.book,
          chapter: widget.chapter,
          verse: int.tryParse(widget.verse) ?? 1,
          dateAdded: DateTime.now(),
        ),
      );
    }
    final wasBookmarked = _isBookmarked;
    setState(() => _isBookmarked = !_isBookmarked);
    widget.onBookmarkChanged?.call();
    if (mounted) {
      _showToast(wasBookmarked ? 'Bookmark removed' : 'Verse bookmarked');
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    return Wrap(
      spacing: 4,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: Icon(Icons.copy, color: primary, size: 20),
          tooltip: 'Copy',
          onPressed: _copy,
        ),
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: Icon(Icons.share, color: primary, size: 20),
          tooltip: 'Share',
          onPressed: _share,
        ),
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: Icon(
            _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            color: _isBookmarked ? primary : label,
            size: 20,
          ),
          tooltip: 'Bookmark',
          onPressed: _toggleBookmark,
        ),
      ],
    );
  }

  void _copy() {
    Clipboard.setData(
      ClipboardData(text: '${widget.verseText}\n\n${widget.verseReference}'),
    );
    if (Platform.isAndroid || Platform.isIOS) {
      Fluttertoast.showToast(msg: 'Verse copied to clipboard');
    }
  }

  void _shareVerse() => SharePlus.instance.share(
    ShareParams(
      text: '${widget.verseText}\n\n${widget.verseReference}',
      title: 'Bible Verse: ${widget.verseReference}',
    ),
  );
  void _share() => _shareVerse();
}
