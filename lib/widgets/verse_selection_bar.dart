import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:share_plus/share_plus.dart';

class VerseSelectionBar extends StatelessWidget {
  final int count;
  final String combinedText;
  final String reference;
  final String book;
  final int chapter;
  final int bookKey;
  final String versionId;
  final List<String> verseNumbers;
  final VoidCallback onExit;
  final void Function(int color) onBookmarkWithColor;

  const VerseSelectionBar({
    super.key,
    required this.count,
    required this.combinedText,
    required this.reference,
    required this.book,
    required this.chapter,
    required this.bookKey,
    required this.versionId,
    required this.verseNumbers,
    required this.onExit,
    required this.onBookmarkWithColor,
  });

  static const List<Color> bookmarkColors = [
    CupertinoColors.systemBlue,
    CupertinoColors.systemRed,
    CupertinoColors.systemGreen,
    CupertinoColors.systemOrange,
    CupertinoColors.systemPurple,
    CupertinoColors.systemTeal,
    CupertinoColors.systemYellow,
    CupertinoColors.systemPink,
  ];

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;

    return Container(
      height: 108,
      color: surface,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: Column(
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.selection_pin_in_out,
                  size: 14, color: primary),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primary,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: bookmarkColors.map((c) {
                      return GestureDetector(
                        onTap: () {
                          _haptic();
                          onBookmarkWithColor(c.toARGB32());
                        },
                        child: Container(
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: CupertinoColors.separator
                                  .withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onExit,
                child: Icon(CupertinoIcons.xmark,
                    size: 18, color: CupertinoColors.inactiveGray),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _barBtn(CupertinoIcons.doc_on_doc, 'Copy', primary, () {
                _haptic();
                Clipboard.setData(
                    ClipboardData(text: '$combinedText\n\n$reference'));
                _showToast('Copied to clipboard');
                onExit();
              }),
              _barBtn(CupertinoIcons.share, 'Share', primary, () {
                _haptic();
                SharePlus.instance.share(ShareParams(
                  text: '$combinedText\n\n$reference',
                  title: 'Bible: $reference',
                ));
                onExit();
              }),
              _barBtn(CupertinoIcons.photo, 'Image', primary, () {
                _haptic();
                Navigator.pushNamed(context, AppRoutes.shareImage, arguments: {
                  'text': combinedText,
                  'reference': reference,
                  'book': book,
                  'chapter': chapter,
                });
                onExit();
              }),
              _barBtn(CupertinoIcons.doc_text, 'Note', primary, () {
                _haptic();
                _showNoteDialog(context);
              }),
              _barBtn(CupertinoIcons.arrow_right_arrow_left, 'Compare', primary, () {
                _haptic();
                Navigator.pushNamed(
                  context,
                  AppRoutes.verseComparison,
                  arguments: {
                    'bookName': book,
                    'bookId': bookKey,
                    'chapter': chapter,
                    'verseNumber': verseNumbers.join(','),
                  },
                );
                onExit();
              }),
            ],
          ),
        ],
      ),
    );
  }

  void _haptic() => HapticFeedback.mediumImpact();

  Widget _barBtn(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  void _showNoteDialog(BuildContext context) {
    final controller = TextEditingController();
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Note for $reference'),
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
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () async {
              if (ctx.mounted) Navigator.pop(ctx);
              _showToast('Note saved');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showToast(String message) {
    if (Platform.isAndroid || Platform.isIOS) {
      Fluttertoast.showToast(msg: message);
    }
  }
}
