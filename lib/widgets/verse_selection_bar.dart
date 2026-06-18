import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:provider/provider.dart';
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
    final primary = CupertinoTheme.of(context).primaryColor;
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.xlBr,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color:
                  (isDark
                          ? context.appThemeColors.navBarInactive
                          : context.appThemeColors.cardBackground)
                      .withValues(alpha: 0.30),
              borderRadius: AppRadius.xlBr,
              border: Border.all(
                color: context.appThemeColors.divider.withValues(alpha: 0.15),
              ),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.smBr,
            ),
            child: Icon(
              CupertinoIcons.selection_pin_in_out,
              size: 14,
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
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onExit,
            child: Icon(
              CupertinoIcons.xmark_circle_fill,
              size: AppIconSize.medium + 2,
              color: context.appThemeColors.navBarInactive,
            ),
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
          Row(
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
                      boxShadow: [
                        BoxShadow(
                          color: c.withValues(alpha: GlassTokens.opacity),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _pillBtn(
                context,
                CupertinoIcons.doc_on_doc,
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
                CupertinoIcons.share,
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
                CupertinoIcons.photo,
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
                CupertinoIcons.doc_text,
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
                CupertinoIcons.arrow_right_arrow_left,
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
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _pillBtn(
                context,
                CupertinoIcons.link,
                'References',
                primary,
                () {
                  _haptic();
                  Navigator.pushNamed(
                    context,
                    AppRoutes.crossReference,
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
              _pillBtn(
                context,
                CupertinoIcons.doc_text_fill,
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
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final label = colors.textPrimary;
    final secondaryLabel = colors.textSecondary;
    final primary = CupertinoTheme.of(context).primaryColor;
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final divider = colors.divider;

    showCupertinoModalPopup(
      context: context,
      barrierColor: CupertinoColors.black.withValues(alpha: 0.3),
      builder: (_) => ClipRRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: surface.withValues(alpha: 0.75),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.pop(context),
                          child: Icon(
                            CupertinoIcons.xmark_circle_fill,
                            color: context.appThemeColors.navBarInactive,
                            size: 28,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          reference,
                          style: TextStyle(
                            fontSize: AppFontSize.body,
                            fontWeight: AppFontWeight.semibold,
                            color: label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const Spacer(),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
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
                              fontSize: AppFontSize.body,
                              fontWeight: AppFontWeight.semibold,
                              color: primary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      height: 0.5,
                      color: divider.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      child: CupertinoTextField(
                        controller: controller,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        placeholder: 'Add a personal note...',
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: (isDark
                              ? context.appThemeColors.navBarInactive
                              : surface).withValues(alpha: 0.3),
                          borderRadius: AppRadius.mdBr,
                          border: Border.all(
                            color: divider.withValues(alpha: 0.15),
                          ),
                        ),
                        style: TextStyle(
                          color: label,
                          decoration: TextDecoration.none,
                        ),
                        placeholderStyle: TextStyle(
                          color: secondaryLabel,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
