import 'dart:io';
import 'package:flutter/cupertino.dart';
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
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 80,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: CupertinoColors.secondarySystemGroupedBackground
                  .resolveFrom(context),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: CupertinoColors.label.resolveFrom(context),
                fontSize: 14,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), entry.remove);
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    return Wrap(
      spacing: 4,
      children: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _copy,
          minimumSize: Size(0, 0),
          child: Icon(CupertinoIcons.doc_on_doc, color: primary, size: 22),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _share,
          minimumSize: Size(0, 0),
          child: Icon(CupertinoIcons.share, color: primary, size: 22),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _toggleBookmark,
          minimumSize: Size(0, 0),
          child: Icon(
            _isBookmarked
                ? CupertinoIcons.bookmark_fill
                : CupertinoIcons.bookmark,
            color: _isBookmarked ? primary : label,
            size: 22,
          ),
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
