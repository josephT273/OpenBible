import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';

class VerseActionsNotes extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4.0, // gap between adjacent chips
      runSpacing: 4.0, // gap between lines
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

        // More options button
      ],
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
}
