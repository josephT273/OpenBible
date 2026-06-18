import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:openbible/widgets/glass_dialog.dart';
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
    final primary = CupertinoTheme.of(context).primaryColor;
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
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _copy(),
              minimumSize: Size(0, 0),
              child: Icon(CupertinoIcons.doc_on_doc, color: primary, size: 22),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _share(),
              minimumSize: Size(0, 0),
              child: Icon(CupertinoIcons.share, color: primary, size: 22),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () =>
                  _toggleBookmark(context, bookmarkProvider, bookmark),
              minimumSize: Size(0, 0),
              child: Icon(
                isBookmarked
                    ? CupertinoIcons.bookmark_fill
                    : CupertinoIcons.bookmark,
                color: isBookmarked ? primary : secondaryLabel,
                size: 22,
              ),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showMoreOptions(
                context,
                bookmarkProvider,
                bookmark,
                isBookmarked,
              ),
              minimumSize: Size(0, 0),
              child: Icon(
                CupertinoIcons.ellipsis_vertical,
                color: secondaryLabel,
                size: 22,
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
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: isBookmarked && bookmark != null
                ? () {
                    Navigator.pop(ctx);
                    _showNoteDialog(context, provider, bookmark);
                  }
                : () => Navigator.pop(ctx),
            child: Text(bookmark?.note != null ? 'Edit Note' : 'Add Note'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(
                context,
                AppRoutes.crossReference,
                arguments: {
                  'bookId': bookId,
                  'chapter': chapter,
                  'verse': verse,
                  'verseReference': verseReference,
                },
              );
            },
            child: const Text('Cross References'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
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
            child: const Text('Commentary'),
          ),
          CupertinoActionSheetAction(
            onPressed: isBookmarked && bookmark != null
                ? () async {
                    Navigator.pop(ctx);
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
                  }
                : () => Navigator.pop(ctx),
            child: Text(
              bookmark?.isFavorite == true
                  ? 'Remove from Favorites'
                  : 'Add to Favorites',
            ),
          ),
          if (isBookmarked && bookmark != null)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.removeBookmark(bookmark);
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
    VerseBookmarkProvider provider,
    VerseBookmark bookmark,
  ) {
    final controller = TextEditingController(text: bookmark.note ?? '');
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final label = colors.textPrimary;
    final secondaryLabel = colors.textSecondary;
    GlassDialog.show(
      context,
      title: Text('Note for ${bookmark.verseReference}'),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: CupertinoTextField(
          controller: controller,
          maxLines: 3,
          placeholder: 'Add a personal note...',
          style: TextStyle(color: label, decoration: TextDecoration.none),
          placeholderStyle: TextStyle(
            color: secondaryLabel,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      actions: [
        GlassDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        GlassDialogAction(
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
    );
  }
}
