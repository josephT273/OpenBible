import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class VerseActionPanel extends StatefulWidget {
  final List<String> verseTexts;
  final List<String> verseNumbers;
  final String book;
  final int chapter;
  final int bookKey;
  final String versionId;
  final VoidCallback onDismiss;
  final VoidCallback? onBookmarkChanged;

  const VerseActionPanel({
    super.key,
    required this.verseTexts,
    required this.verseNumbers,
    required this.book,
    required this.chapter,
    required this.bookKey,
    required this.versionId,
    required this.onDismiss,
    this.onBookmarkChanged,
  });

  @override
  State<VerseActionPanel> createState() => _VerseActionPanelState();
}

class _VerseActionPanelState extends State<VerseActionPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  String get _combinedText => widget.verseTexts.join(' ');
  String get _firstRef =>
      '${widget.book} ${widget.chapter}:${widget.verseNumbers.first}';
  String get _lastRef =>
      '${widget.book} ${widget.chapter}:${widget.verseNumbers.last}';
  String get _ref =>
      _firstRef == _lastRef ? _firstRef : '$_firstRef-${widget.verseNumbers.last}';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _dismiss() {
    _animController.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  void _haptic() => HapticFeedback.mediumImpact();

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: _dismiss,
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, _) {
          return Container(
            color: CupertinoColors.black
                .withValues(alpha: 0.25 * _fadeAnimation.value),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Spacer(),
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      child: _buildPanel(primary, label, isDark),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPanel(Color primary, Color label, bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: CupertinoColors.systemBackground
                .resolveFrom(context)
                .withValues(alpha: 0.82),
            border: Border.all(
              color: CupertinoColors.separator.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(primary, label),
              _buildDivider(),
              _buildActionGrid(primary, label),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color primary, Color label) {
    final secondaryLabel =
        CupertinoColors.secondaryLabel.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(CupertinoIcons.selection_pin_in_out,
                size: 16, color: primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.verseTexts.length} verse${widget.verseTexts.length > 1 ? 's' : ''} selected',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
                Text(
                  _ref,
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryLabel,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _dismiss,
            child: Icon(CupertinoIcons.xmark_circle_fill,
                size: 24, color: CupertinoColors.inactiveGray),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 0.5,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: CupertinoColors.separator.withValues(alpha: 0.4),
    );
  }

  Widget _buildActionGrid(Color primary, Color label) {
    final bookmarkProvider = context.watch<VerseBookmarkProvider>();
    final allBookmarked =
        widget.verseTexts.every((t) => bookmarkProvider.isBookmarked(
              '${widget.book} ${widget.chapter}:${widget.verseNumbers[widget.verseTexts.indexOf(t)]}',
            ));

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _actionItem(
                CupertinoIcons.doc_on_doc,
                'Copy',
                primary,
                () {
                  _haptic();
                  Clipboard.setData(
                      ClipboardData(text: '$_combinedText\n\n$_ref'));
                  _showToast('Copied to clipboard');
                  _dismiss();
                },
              ),
              _actionItem(
                CupertinoIcons.share,
                'Share',
                primary,
                () {
                  _haptic();
                  SharePlus.instance.share(ShareParams(
                    text: '$_combinedText\n\n$_ref',
                    title: 'Bible: $_ref',
                  ));
                  _dismiss();
                },
              ),
              _actionItem(
                CupertinoIcons.photo,
                'Image',
                primary,
                () {
                  _haptic();
                  Navigator.pushNamed(context, AppRoutes.shareImage, arguments: {
                    'text': _combinedText,
                    'reference': _ref,
                    'book': widget.book,
                    'chapter': widget.chapter,
                  });
                  _dismiss();
                },
              ),
              _actionItem(
                allBookmarked
                    ? CupertinoIcons.bookmark_fill
                    : CupertinoIcons.bookmark,
                'Bookmark',
                allBookmarked
                    ? CupertinoColors.systemYellow
                    : primary,
                () async {
                  _haptic();
                  await _toggleAllBookmarks(bookmarkProvider);
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _actionItem(
                CupertinoIcons.doc_text,
                'Note',
                primary,
                () {
                  _haptic();
                  _showNoteDialog();
                },
              ),
              _actionItem(
                CupertinoIcons.arrow_right_arrow_left,
                'Compare',
                primary,
                () {
                  _haptic();
                  Navigator.pushNamed(
                    context,
                    AppRoutes.verseComparison,
                    arguments: {
                      'bookName': widget.book,
                      'bookId': widget.bookKey,
                      'chapter': widget.chapter,
                      'verseNumber': widget.verseNumbers.join(','),
                    },
                  );
                  _dismiss();
                },
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          _buildColorRow(primary, bookmarkProvider),
        ],
      ),
    );
  }

  Widget _actionItem(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
                decoration: TextDecoration.none,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  static const List<Color> _bookmarkColors = [
    CupertinoColors.systemBlue,
    CupertinoColors.systemRed,
    CupertinoColors.systemGreen,
    CupertinoColors.systemOrange,
    CupertinoColors.systemPurple,
    CupertinoColors.systemTeal,
    CupertinoColors.systemYellow,
    CupertinoColors.systemPink,
  ];

  Widget _buildColorRow(Color primary, VerseBookmarkProvider bookmarkProvider) {
    final secondaryLabel =
        CupertinoColors.secondaryLabel.resolveFrom(context);
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            'Color',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ..._bookmarkColors.map((c) {
          final argb = c.toARGB32();
          return GestureDetector(
            onTap: () async {
              _haptic();
              await _toggleAllBookmarks(bookmarkProvider, selectedColor: argb);
              _dismiss();
            },
            child: Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: CupertinoColors.separator.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _toggleAllBookmarks(
      VerseBookmarkProvider bookmarkProvider, {int? selectedColor}) async {
    for (int i = 0; i < widget.verseTexts.length; i++) {
      final ref =
          '${widget.book} ${widget.chapter}:${widget.verseNumbers[i]}';
      if (bookmarkProvider.isBookmarked(ref)) {
        final existing = bookmarkProvider.getBookmarkByReference(ref);
        if (selectedColor != null && existing != null) {
          await bookmarkProvider.updateBookmark(
            existing.copyWith(color: selectedColor),
          );
        } else if (existing != null) {
          await bookmarkProvider.removeBookmark(existing);
        } else {
          await bookmarkProvider.addBookmark(
            VerseBookmark(
              verseText: widget.verseTexts[i],
              verseReference: ref,
              book: widget.book,
              chapter: widget.chapter,
              verse: int.tryParse(widget.verseNumbers[i]) ?? 0,
              dateAdded: DateTime.now(),
              color: selectedColor,
            ),
          );
        }
      } else {
        await bookmarkProvider.addBookmark(
          VerseBookmark(
            verseText: widget.verseTexts[i],
            verseReference: ref,
            book: widget.book,
            chapter: widget.chapter,
            verse: int.tryParse(widget.verseNumbers[i]) ?? 0,
            dateAdded: DateTime.now(),
            color: selectedColor,
          ),
        );
      }
    }
    _showToast('Bookmarks updated');
    widget.onBookmarkChanged?.call();
  }

  void _showNoteDialog() {
    final controller = TextEditingController();
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Note for $_ref'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: CupertinoTextField(
            controller: controller,
            maxLines: 3,
            placeholder: 'Add a personal note...',
            style:
                TextStyle(color: label, decoration: TextDecoration.none),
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
              final provider = context.read<VerseBookmarkProvider>();
              for (int i = 0; i < widget.verseTexts.length; i++) {
                final ref =
                    '${widget.book} ${widget.chapter}:${widget.verseNumbers[i]}';
                var existing = provider.getBookmarkByReference(ref);
                if (existing == null) {
                  await provider.addBookmark(
                    VerseBookmark(
                      verseText: widget.verseTexts[i],
                      verseReference: ref,
                      book: widget.book,
                      chapter: widget.chapter,
                      verse: int.tryParse(widget.verseNumbers[i]) ?? 0,
                      dateAdded: DateTime.now(),
                      note: controller.text.trim(),
                    ),
                  );
                } else {
                  await provider.updateBookmark(
                    existing.copyWith(note: controller.text.trim()),
                  );
                }
              }
              if (ctx.mounted) Navigator.pop(ctx);
              _showToast('Note saved');
              widget.onBookmarkChanged?.call();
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
