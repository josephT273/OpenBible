import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class VerseActions extends StatelessWidget {
  final String verseText;
  final String verseReference;
  final String book;
  final int chapter;
  final int verse;
  final VoidCallback? onBookmarkChanged;

  const VerseActions({
    super.key,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verse,
    this.onBookmarkChanged,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return Consumer<VerseBookmarkProvider>(
      builder: (context, bookmarkProvider, child) {
        final isBookmarked = bookmarkProvider.isBookmarked(verseReference);
        final bookmark = bookmarkProvider.getBookmarkByReference(verseReference);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              minSize: 0,
              onPressed: () => _copyVerse(context),
              child: Icon(CupertinoIcons.doc_on_doc, color: primary, size: 22),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              minSize: 0,
              onPressed: () => _shareVerse(context),
              child: Icon(CupertinoIcons.share, color: primary, size: 22),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              minSize: 0,
              onPressed: () => _toggleBookmark(context, bookmarkProvider, bookmark),
              child: Icon(
                isBookmarked
                    ? (bookmark?.isFavorite == true
                          ? CupertinoIcons.bookmark_fill
                          : CupertinoIcons.bookmark)
                    : CupertinoIcons.bookmark,
                color: isBookmarked ? primary : onSurfaceVariant,
                size: 22,
              ),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              minSize: 0,
              onPressed: () => _showMoreOptions(context, bookmarkProvider, bookmark, isBookmarked, isDark),
              child: Icon(CupertinoIcons.ellipsis_vertical, color: onSurfaceVariant, size: 22),
            ),
          ],
        );
      },
    );
  }

  void _copyVerse(BuildContext context) {
    final text = '$verseText\n\n$verseReference';
    Clipboard.setData(ClipboardData(text: text));
    if (Platform.isAndroid || Platform.isIOS) {
      Fluttertoast.showToast(msg: 'Verse copied to clipboard');
    }
  }

  void _shareVerse(BuildContext context) {
    final text = '$verseText\n\n$verseReference';
    Share.share(text, subject: 'Bible Verse: $verseReference');
  }

  Future<void> _toggleBookmark(
    BuildContext context,
    VerseBookmarkProvider bookmarkProvider,
    VerseBookmark? existingBookmark,
  ) async {
    if (existingBookmark != null) {
      await bookmarkProvider.removeBookmark(existingBookmark);
      if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
        Fluttertoast.showToast(msg: 'Bookmark removed');
      }
    } else {
      final newBookmark = VerseBookmark(
        verseText: verseText,
        verseReference: verseReference,
        book: book,
        chapter: chapter,
        verse: verse,
        dateAdded: DateTime.now(),
      );
      await bookmarkProvider.addBookmark(newBookmark);
      if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
        Fluttertoast.showToast(msg: 'Verse bookmarked');
      }
    }
    onBookmarkChanged?.call();
  }

  void _showMoreOptions(
    BuildContext context,
    VerseBookmarkProvider bookmarkProvider,
    VerseBookmark? bookmark,
    bool isBookmarked,
    bool isDark,
  ) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: isBookmarked && bookmark != null
                ? () {
                    Navigator.pop(ctx);
                    _showNoteDialog(context, bookmarkProvider, bookmark);
                  }
                : () => Navigator.pop(ctx),
            isDefaultAction: false,
            child: Text(bookmark?.note != null ? 'Edit Note' : 'Add Note'),
          ),
          CupertinoActionSheetAction(
            onPressed: isBookmarked && bookmark != null
                ? () async {
                    Navigator.pop(ctx);
                    await bookmarkProvider.toggleFavorite(bookmark);
                    if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
                      Fluttertoast.showToast(
                        msg: bookmark.isFavorite ? 'Removed from favorites' : 'Added to favorites',
                      );
                    }
                    onBookmarkChanged?.call();
                  }
                : () => Navigator.pop(ctx),
            child: Text(
              bookmark?.isFavorite == true ? 'Remove from Favorites' : 'Add to Favorites',
            ),
          ),
          if (isBookmarked && bookmark != null)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () async {
                Navigator.pop(ctx);
                await bookmarkProvider.removeBookmark(bookmark);
                if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
                  Fluttertoast.showToast(msg: 'Bookmark removed');
                }
                onBookmarkChanged?.call();
              },
              child: const Text('Remove Bookmark'),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _showNoteDialog(
    BuildContext context,
    VerseBookmarkProvider bookmarkProvider,
    VerseBookmark bookmark,
  ) {
    final controller = TextEditingController(text: bookmark.note ?? '');
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Note for ${bookmark.verseReference}'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: CupertinoTextField(
            controller: controller,
            maxLines: 3,
            placeholder: 'Add a personal note...',
            style: TextStyle(
              color: onSurface,
              decoration: TextDecoration.none,
            ),
            placeholderStyle: TextStyle(
              color: onSurfaceVariant,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () async {
              final updatedBookmark = bookmark.copyWith(note: controller.text.trim());
              await bookmarkProvider.updateBookmark(updatedBookmark);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                if (Platform.isAndroid || Platform.isIOS) {
                  Fluttertoast.showToast(msg: 'Note saved');
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
