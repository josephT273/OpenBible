import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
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

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: context.appThemeColors.surface,
          borderRadius: AppRadius.xlBr,
          border: Border.all(
            color: context.appThemeColors.divider.withValues(alpha: 0.3),
          ),
          boxShadow: AppShadows.lg(Colors.black),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, primary),
            Container(
              height: 0.5,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              color: context.appThemeColors.divider.withValues(alpha: 0.2),
            ),
            _buildActions(context, primary),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.smBr,
            ),
            child: Icon(
              Icons.check_box_outlined,
              size: 18,
              color: primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$count selected',
            style: TextStyle(
              fontSize: AppFontSize.caption + 2,
              fontWeight: AppFontWeight.semibold,
              color: label,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              reference,
              style: TextStyle(
                fontSize: AppFontSize.caption,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: AppIconSize.medium,
              color: context.appThemeColors.navBarInactive,
            ),
            onPressed: onExit,
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, Color primary) {
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm + 2,
        AppSpacing.sm,
        AppSpacing.sm + 2,
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.sm),
                ...kAvailableBookmarkColors.map(
                  (c) => GestureDetector(
                    onTap: () {
                      _haptic();
                      onBookmarkWithColor(c.toARGB32());
                    },
                    child: Container(
                      width: 35,
                      height: 35,
                      margin: const EdgeInsets.only(right: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.appThemeColors.divider.withValues(
                            alpha: 0.2,
                          ),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _pillBtn(
                context,
                Icons.copy,
                'Copy',
                primary,
                () {
                  _haptic();
                  Clipboard.setData(
                    ClipboardData(text: '$combinedText\n\n$reference'),
                  );
                  _showToast('Copied');
                  onExit();
                },
                labelColor: secondaryLabel,
              ),
              _pillBtn(
                context,
                Icons.share,
                'Share',
                primary,
                () {
                  _haptic();
                  SharePlus.instance.share(
                    ShareParams(
                      text: '$combinedText\n\n$reference',
                      title: 'Bible: $reference',
                    ),
                  );
                  onExit();
                },
                labelColor: secondaryLabel,
              ),
              _pillBtn(
                context,
                Icons.image_outlined,
                'Image',
                primary,
                () {
                  _haptic();
                  Navigator.pushNamed(
                    context,
                    AppRoutes.shareImage,
                    arguments: {
                      'text': combinedText,
                      'reference': reference,
                      'book': book,
                      'chapter': chapter,
                    },
                  );
                  onExit();
                },
                labelColor: secondaryLabel,
              ),
              _pillBtn(
                context,
                Icons.note_add_outlined,
                'Note',
                primary,
                () {
                  _haptic();
                  _showNoteDialog(context);
                },
                labelColor: secondaryLabel,
              ),
              _pillBtn(
                context,
                Icons.compare_arrows,
                'Compare',
                primary,
                () {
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
                },
                labelColor: secondaryLabel,
              ),
              _pillBtn(
                context,
                Icons.menu_book_outlined,
                'Commentary',
                primary,
                () {
                  _haptic();
                  Navigator.pushNamed(
                    context,
                    AppRoutes.commentary,
                    arguments: {
                      'bookId': bookKey,
                      'chapter': chapter,
                      'verse': int.tryParse(verseNumbers.first) ?? 1,
                      'verseReference': reference,
                    },
                  );
                  onExit();
                },
                labelColor: secondaryLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _haptic() => HapticFeedback.mediumImpact();

  Widget _pillBtn(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap, {
    Color? labelColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(icon, size: AppIconSize.medium, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: AppFontSize.caption - 1,
              fontWeight: AppFontWeight.medium,
              color: labelColor ?? context.appThemeColors.navBarInactive,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  void _showNoteDialog(BuildContext context) {
    final controller = TextEditingController();
    final primary = Theme.of(context).colorScheme.primary;

    AppBottomSheet.show(
      context,
      title: reference,
      actions: [
        TextButton(
          onPressed: () async {
            final noteText = controller.text.trim();
            if (noteText.isEmpty) return;
            final now = DateTime.now();
            await NoteDatabase().addNote(
              Note(
                title: reference,
                content: noteText,
                verse: combinedText,
                verseReference: reference,
                book: book,
                chapter: chapter,
                verseNumber: verseNumbers.join(', '),
                date: now,
                isBookmark: false,
                isLocalOnly: true,
              ),
            );
            if (context.mounted) Navigator.pop(context);
            _showToast('Note saved');
          },
          child: Text(
            'Save',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: TextField(
          controller: controller,
          maxLines: 8,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Add a personal note...',
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  void _showToast(String message) {
    if (Platform.isAndroid || Platform.isIOS) {
      Fluttertoast.showToast(msg: message);
    }
  }
}
