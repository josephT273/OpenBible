import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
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
    return Consumer<VerseBookmarkProvider>(
      builder: (context, bookmarkProvider, child) {
        final isBookmarked = bookmarkProvider.isBookmarked(verseReference);
        final bookmark = bookmarkProvider.getBookmarkByReference(
          verseReference,
        );

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Copy button
            IconButton(
              onPressed: () => _copyVerse(context),
              icon: const Icon(Icons.copy),
              tooltip: 'Copy verse',
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),

            // Share button
            IconButton(
              onPressed: () => _shareVerse(context),
              icon: const Icon(Icons.share),
              tooltip: 'Share verse',
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),

            // Bookmark button
            IconButton(
              onPressed: () =>
                  _toggleBookmark(context, bookmarkProvider, bookmark),
              icon: Icon(
                isBookmarked
                    ? (bookmark?.isFavorite == true
                          ? Icons.bookmark
                          : Icons.bookmark_border)
                    : Icons.bookmark_add_outlined,
              ),
              tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark verse',
              style: IconButton.styleFrom(
                foregroundColor: isBookmarked
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            // More options button
            PopupMenuButton<String>(
              onSelected: (value) =>
                  _handleMenuAction(context, value, bookmarkProvider, bookmark),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'add_note',
                  enabled: isBookmarked,
                  child: Row(
                    children: [
                      const Icon(Icons.note_add),
                      const SizedBox(width: 8),
                      Text(bookmark?.note != null ? 'Edit Note' : 'Add Note'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'toggle_favorite',
                  enabled: isBookmarked,
                  child: Row(
                    children: [
                      Icon(
                        bookmark?.isFavorite == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        bookmark?.isFavorite == true
                            ? 'Remove from Favorites'
                            : 'Add to Favorites',
                      ),
                    ],
                  ),
                ),
                if (isBookmarked)
                  const PopupMenuItem(
                    value: 'remove_bookmark',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Remove Bookmark',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
              ],
              child: Icon(
                Icons.more_vert,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }

  void _copyVerse(BuildContext context) {
    final text = '$verseText\n\n$verseReference';
    Clipboard.setData(ClipboardData(text: text));

    Platform.isAndroid && Platform.isIOS
        ? Fluttertoast.showToast(msg: 'Verse copied to clipboard')
        : null;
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
      if (context.mounted) {
        Platform.isAndroid && Platform.isIOS
            ? Fluttertoast.showToast(msg: 'Bookmark removed')
            : null;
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
      if (context.mounted) {
        Platform.isAndroid && Platform.isIOS
            ? Fluttertoast.showToast(msg: 'Verse bookmarked')
            : null;
      }
    }

    onBookmarkChanged?.call();
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    String action,
    VerseBookmarkProvider bookmarkProvider,
    VerseBookmark? bookmark,
  ) async {
    switch (action) {
      case 'add_note':
        if (bookmark != null) {
          _showNoteDialog(context, bookmarkProvider, bookmark);
        }
        break;
      case 'toggle_favorite':
        if (bookmark != null) {
          await bookmarkProvider.toggleFavorite(bookmark);
          if (context.mounted) {
            Platform.isAndroid && Platform.isIOS
                ? Fluttertoast.showToast(
                    msg: bookmark.isFavorite
                        ? 'Removed from favorites'
                        : 'Added to favorites',
                  )
                : null;
          }
        }
        break;
      case 'remove_bookmark':
        if (bookmark != null) {
          await bookmarkProvider.removeBookmark(bookmark);
          if (context.mounted) {
            Platform.isAndroid && Platform.isIOS
                ? Fluttertoast.showToast(msg: 'Bookmark removed')
                : null;
          }
        }
        break;
    }

    onBookmarkChanged?.call();
  }

  void _showNoteDialog(
    BuildContext context,
    VerseBookmarkProvider bookmarkProvider,
    VerseBookmark bookmark,
  ) {
    final controller = TextEditingController(text: bookmark.note ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Note for ${bookmark.verseReference}'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add a personal note...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final updatedBookmark = bookmark.copyWith(
                note: controller.text.trim(),
              );
              await bookmarkProvider.updateBookmark(updatedBookmark);
              if (context.mounted) {
                Navigator.pop(context);
                Platform.isAndroid && Platform.isIOS
                    ? Fluttertoast.showToast(msg: 'Note saved')
                    : null;
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
