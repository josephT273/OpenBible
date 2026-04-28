import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:provider/provider.dart';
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
    final exists = bookmarks.any((b) => b.verseReference == widget.verseReference);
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

    final wasBookmarked = _isBookmarked;
    setState(() => _isBookmarked = !_isBookmarked);
    widget.onBookmarkChanged?.call();

    if (mounted) {
      _showToast(wasBookmarked ? 'Bookmark removed' : 'Verse bookmarked');
    }
  }

  void _showToast(String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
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
              color: isDark ? kDarkSurfaceVariant : kLightSurfaceVariant,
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
                color: isDark ? kDarkOnSurface : kLightOnSurface,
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;

    return Wrap(
      spacing: 4.0,
      runSpacing: 4.0,
      children: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          minSize: 0,
          onPressed: _copyVerse,
          child: Icon(CupertinoIcons.doc_on_doc, color: primary, size: 22),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          minSize: 0,
          onPressed: _shareVerse,
          child: Icon(CupertinoIcons.share, color: primary, size: 22),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          minSize: 0,
          onPressed: _toggleBookmark,
          child: Icon(
            _isBookmarked ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
            color: _isBookmarked ? primary : onSurface,
            size: 22,
          ),
        ),
      ],
    );
  }

  void _copyVerse() {
    final text = '${widget.verseText}\n\n${widget.verseReference}';
    Clipboard.setData(ClipboardData(text: text));
    if (Platform.isAndroid || Platform.isIOS) {
      Fluttertoast.showToast(msg: 'Verse copied to clipboard');
    }
  }

  void _shareVerse() {
    final text = '${widget.verseText}\n\n${widget.verseReference}';
    Share.share(text, subject: 'Bible Verse: ${widget.verseReference}');
  }
}
