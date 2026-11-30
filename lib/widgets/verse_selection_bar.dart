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
  final bool hasBookmarkedSelection;
  final VoidCallback? onRemoveBookmarks;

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
    this.hasBookmarkedSelection = false,
    this.onRemoveBookmarks,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: 1.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context, primary),
            Divider(
              height: 1,
              thickness: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
            _buildActions(context, primary),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    final theme = Theme.of(context);
    final label = context.appThemeColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              reference,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: label,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: AppIconSize.medium),
            tooltip: 'Clear selection',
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
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: InkWell(
                      onTap: () {
                        _haptic();
                        onBookmarkWithColor(c.toARGB32());
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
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
              _pillBtn(context, Icons.copy, 'Copy', primary, () {
                _haptic();
                Clipboard.setData(
                  ClipboardData(text: '$combinedText\n\n$reference'),
                );
                _showToast('Copied');
                onExit();
              }, labelColor: secondaryLabel),
              _pillBtn(context, Icons.share, 'Share', primary, () {
                _haptic();
                SharePlus.instance.share(
                  ShareParams(
                    text: '$combinedText\n\n$reference',
                    title: 'Bible: $reference',
                  ),
                );
                onExit();
              }, labelColor: secondaryLabel),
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
              if (hasBookmarkedSelection && onRemoveBookmarks != null)
                _pillBtn(
                  context,
                  Icons.bookmark_remove_outlined,
                  'Remove',
                  Theme.of(context).colorScheme.error,
                  () {
                    _haptic();
                    onRemoveBookmarks!();
                  },
                  labelColor: Theme.of(context).colorScheme.error,
                  iconContainerColor: Theme.of(
                    context,
                  ).colorScheme.errorContainer.withValues(alpha: 0.6),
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
    Color? iconContainerColor,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    iconContainerColor ??
                    theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: AppFontSize.caption - 1,
                fontWeight: AppFontWeight.medium,
                color: labelColor ?? theme.colorScheme.onSurfaceVariant,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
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
            style: TextStyle(fontWeight: FontWeight.bold, color: primary),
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
