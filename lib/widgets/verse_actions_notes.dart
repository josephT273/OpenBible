import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/app_theme.dart';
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
  Future<void> _toggleBookmark() async {
    final provider = context.read<VerseBookmarkProvider>();
    final isBookmarked = provider.isBookmarked(widget.verseReference);
    if (isBookmarked) {
      final bookmark = provider.getBookmarkByReference(widget.verseReference);
      if (bookmark != null) {
        await provider.removeBookmark(bookmark);
      }
    } else {
      await provider.addBookmark(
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
    widget.onBookmarkChanged?.call();
    if (mounted) {
      _showToast(isBookmarked ? 'Bookmark removed' : 'Verse bookmarked');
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
    final isBookmarked = context.watch<VerseBookmarkProvider>().isBookmarked(widget.verseReference);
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
            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            color: isBookmarked ? primary : label,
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
