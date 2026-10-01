import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class VerseActions extends StatelessWidget {
  final String verseText;
  final String verseReference;
  final String book;
  final int bookId;
  final int chapter;
  final int verse;
  final VoidCallback? onBookmarkChanged;

  const VerseActions({
    super.key,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.bookId,
    required this.chapter,
    required this.verse,
    this.onBookmarkChanged,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Consumer<VerseBookmarkProvider>(
      builder: (context, bookmarkProvider, _) {
        final isBookmarked = bookmarkProvider.isBookmarked(verseReference);
        final bookmark = bookmarkProvider.getBookmarkByReference(
          verseReference,
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              icon: Icon(Icons.copy, color: primary, size: 20),
              tooltip: 'Copy',
              onPressed: () => _copy(),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              icon: Icon(Icons.share, color: primary, size: 20),
              tooltip: 'Share',
              onPressed: () => _share(),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              icon: Icon(
                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: isBookmarked ? primary : secondaryLabel,
                size: 20,
              ),
              tooltip: 'Bookmark',
              onPressed: () =>
                  _toggleBookmark(context, bookmarkProvider, bookmark),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              icon: Icon(
                Icons.more_vert,
                color: secondaryLabel,
                size: 20,
              ),
              tooltip: 'More options',
              onPressed: () => _showMoreOptions(
                context,
                bookmarkProvider,
                bookmark,
                isBookmarked,
              ),
            ),
          ],
        );
      },
    );
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: '$verseText\n\n$verseReference'));
    if (Platform.isAndroid || Platform.isIOS) {
      Fluttertoast.showToast(msg: 'Verse copied to clipboard');
    }
  }

  void _share() => SharePlus.instance.share(
    ShareParams(
      text: '$verseText\n\n$verseReference',
      title: 'Bible Verse: $verseReference',
    ),
  );

  Future<void> _toggleBookmark(
    BuildContext context,
    VerseBookmarkProvider provider,
    VerseBookmark? existing,
  ) async {
    if (existing != null) {
      await provider.removeBookmark(existing);
      if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
        Fluttertoast.showToast(msg: 'Bookmark removed');
      }
    } else {
      await provider.addBookmark(
        VerseBookmark(
          verseText: verseText,
          verseReference: verseReference,
          book: book,
          chapter: chapter,
          verse: verse,
          dateAdded: DateTime.now(),
        ),
      );
      if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
        Fluttertoast.showToast(msg: 'Verse bookmarked');
      }
    }
    onBookmarkChanged?.call();
  }

  void _showMoreOptions(
    BuildContext context,
    VerseBookmarkProvider provider,
    VerseBookmark? bookmark,
    bool isBookmarked,
  ) {
    AppBottomSheet.show(
      context,
      title: verseReference,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isBookmarked && bookmark != null)
            ListTile(
              leading: const Icon(Icons.note_alt_outlined),
              title: Text(bookmark.note != null ? 'Edit Note' : 'Add Note'),
              onTap: () {
                Navigator.pop(context);
                _showNoteDialog(context, provider, bookmark);
              },
            ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Commentary'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(
                context,
                AppRoutes.commentary,
                arguments: {
                  'bookId': bookId,
                  'chapter': chapter,
                  'verse': verse,
                  'verseReference': verseReference,
                },
              );
            },
          ),
          if (isBookmarked && bookmark != null)
            ListTile(
              leading: Icon(
                bookmark.isFavorite ? Icons.star : Icons.star_border,
              ),
              title: Text(
                bookmark.isFavorite
                    ? 'Remove from Favorites'
                    : 'Add to Favorites',
              ),
              onTap: () async {
                Navigator.pop(context);
                await provider.toggleFavorite(bookmark);
                if (context.mounted &&
                    (Platform.isAndroid || Platform.isIOS)) {
                  Fluttertoast.showToast(
                    msg: bookmark.isFavorite
                        ? 'Removed from favorites'
                        : 'Added to favorites',
                  );
                }
                onBookmarkChanged?.call();
              },
            ),
          if (isBookmarked && bookmark != null)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                'Remove Bookmark',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                Navigator.pop(context);
                await provider.removeBookmark(bookmark);
                if (context.mounted && (Platform.isAndroid || Platform.isIOS)) {
                  Fluttertoast.showToast(msg: 'Bookmark removed');
                }
                onBookmarkChanged?.call();
              },
            ),
        ],
      ),
    );
  }

  void _showNoteDialog(
    BuildContext context,
    VerseBookmarkProvider provider,
    VerseBookmark bookmark,
  ) {
    final controller = TextEditingController(text: bookmark.note ?? '');
    showDialog(
      context: context,
      builder: (_) => AppDialog(
        title: Text('Note for ${bookmark.verseReference}'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Add a personal note...',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          AppDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          AppDialogAction(
            isDefaultAction: true,
            onPressed: () async {
              await provider.updateBookmark(
                bookmark.copyWith(note: controller.text.trim()),
              );
              if (context.mounted) {
                Navigator.pop(context);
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
