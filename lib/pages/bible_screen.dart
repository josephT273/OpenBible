import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/pages/bookmarks_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> with WidgetsBindingObserver {
  late Future<BibleBook> bibleFuture;
  String currentBookKey = "";
  String currentVersionId = "KJV";
  int selectedChapter = 0;

  final ScrollController _scrollController = ScrollController();
  bool _isVisible = true;
  List<VerseBookmark> _bookmarks = [];
  late AppDatabase _db;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _db = AppDatabase.instance;
    _loadBookmarks();
    final provider = context.read<BibleProvider>();
    currentVersionId = provider.currentVersion?.file ?? "KJV";
    bibleFuture = loadBibleBook(currentBookKey, currentVersionId);
    loadBibleState();
    _scrollController.addListener(() {
      if (_scrollController.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVisible) setState(() => _isVisible = false);
      } else if (_scrollController.position.userScrollDirection ==
          ScrollDirection.forward) {
        if (!_isVisible) setState(() => _isVisible = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.watch<BibleProvider>();
    final newVersion = provider.currentVersion?.file ?? "KJV";
    if (newVersion != currentVersionId && mounted) {
      currentVersionId = newVersion;
      loadBibleState();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkForSearchVerse();
  }

  Future<void> _checkForSearchVerse() async {
    final bookBox = await Hive.openBox("settings");
    final savedBook = bookBox.get("lastBook") as String?;
    final savedChapter = bookBox.get("lastChapter") as int?;
    final savedVerse = bookBox.get("lastVerse") as String?;
    if (savedBook != null && savedChapter != null && mounted) {
      await bookBox.delete("lastVerse");
      setState(() {
        currentBookKey = savedBook;
        selectedChapter = savedChapter - 1;
        bibleFuture = loadBibleBook(savedBook, currentVersionId).then((book) {
          if (savedVerse != null) {
            Future.delayed(
              const Duration(milliseconds: 500),
              () => _scrollToVerse(savedVerse),
            );
          }
          return book;
        });
      });
    }
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await _db.getAllBookmarks();
    if (mounted) setState(() => _bookmarks = bookmarks);
  }

  Future<void> _toggleBookmark(
    String verseText,
    String verseReference,
    String book,
    int chapter,
    String verse, {
    int? selectedColor,
  }) async {
    final existingIndex = _bookmarks.indexWhere(
      (b) => b.verseReference == verseReference,
    );
    if (existingIndex >= 0) {
      await _db.deleteBookmark(_bookmarks[existingIndex]);
      await _loadBookmarks();
      if (mounted) _showToast('Bookmark removed');
    } else {
      await _db.addBookmark(
        VerseBookmark(
          verseText: verseText,
          verseReference: verseReference,
          book: book,
          chapter: chapter,
          verse: _parseVerseNumber(verse),
          dateAdded: DateTime.now(),
          color: selectedColor,
        ),
      );
      await _loadBookmarks();
      if (mounted) _showToast('Verse bookmarked');
    }
  }

  Future<int?> _pickBookmarkColor(BuildContext context) async {
    final colors = [
      CupertinoColors.systemBlue,
      CupertinoColors.systemRed,
      CupertinoColors.systemGreen,
      CupertinoColors.systemOrange,
      CupertinoColors.systemPurple,
      CupertinoColors.systemTeal,
      CupertinoColors.systemYellow,
      CupertinoColors.systemPink,
    ];
    int? picked;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);

    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        color: surface,
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose bookmark color',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: colors.map((c) {
                  final argb = c.toARGB32();
                  return GestureDetector(
                    onTap: () {
                      picked = argb;
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: c.withValues(alpha: 0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    return picked;
  }

  void _showToast(String message) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 80,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: CupertinoColors.secondarySystemGroupedBackground
                  .resolveFrom(context),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: CupertinoColors.label.resolveFrom(context),
                fontSize: 14,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), entry.remove);
  }

  void loadBibleState() async {
    final bookBox = await Hive.openBox("settings");
    final savedVersion = bookBox.get("lastVersion") as String?;
    final savedVerse = bookBox.get("lastVerse") as String?;
    final savedBook = bookBox.get("lastBook") as String?;
    final savedChapter = bookBox.get("lastChapter") as int?;
    final provider = context.read<BibleProvider>();
    currentVersionId = savedVersion ?? provider.currentVersion?.file ?? "KJV";
    final isSearchNavigation = savedBook != null && savedChapter != null;
    final versionBookKey = "lastBook_$currentVersionId";
    currentBookKey = isSearchNavigation
        ? savedBook
        : (bookBox.get(versionBookKey) as String? ?? '');
    selectedChapter = isSearchNavigation ? savedChapter - 1 : 0;
    if (isSearchNavigation) {
      await bookBox.delete("lastBook");
      await bookBox.delete("lastChapter");
      await bookBox.delete("lastVerse");
    }
    if (mounted) {
      setState(() {
        bibleFuture = loadBibleBook(currentBookKey, currentVersionId).then((
          book,
        ) {
          bookBox.put(versionBookKey, book.title);
          if (savedVerse != null) {
            Future.delayed(
              const Duration(milliseconds: 500),
              () => _scrollToVerse(savedVerse),
            );
          }
          _updateReadingStreak();
          return book;
        });
      });
    }
  }

  void _scrollToVerse(String verseNum) {
    final index =
        int.tryParse(
          verseNum.contains('-') ? verseNum.split('-')[0] : verseNum,
        ) ??
        1;
    if (index > 0 && index <= _scrollController.position.maxScrollExtent) {
      _scrollController.jumpTo((index - 1) * 50);
    }
  }

  int _parseVerseNumber(String verse) =>
      int.tryParse(verse.contains('-') ? verse.split('-')[0] : verse) ?? 1;

  String _cleanVerseText(String text) =>
      text.replaceAll(RegExp(r'\{[HG]\d+\}'), '');

  /// Builds a TextSpan with Strong's numbers as small superscript colored spans
  TextSpan _buildVerseSpan(
    String text,
    Color baseColor,
    Color strongColor,
    double fontSize,
    String? fontFamily,
  ) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\{([HG]\d+)\}');
    int last = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > last) {
        spans.add(
          TextSpan(
            text: text.substring(last, match.start),
            style: TextStyle(
              color: baseColor,
              fontSize: fontSize,
              fontFamily: fontFamily,
              height: 1.7,
              decoration: TextDecoration.none,
            ),
          ),
        );
      }
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.top,
          child: Transform.translate(
            offset: const Offset(1, -3),
            child: Text(
              match.group(1)!,
              style: TextStyle(
                color: strongColor,
                fontSize: fontSize * 0.6,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      );
      last = match.end;
    }
    if (last < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(last),
          style: TextStyle(
            color: baseColor,
            fontSize: fontSize,
            fontFamily: fontFamily,
            height: 1.7,
            decoration: TextDecoration.none,
          ),
        ),
      );
    }
    return TextSpan(children: spans);
  }

  Future<void> _updateReadingStreak() async {
    final bookBox = await Hive.openBox("settings");
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();
    final lastReadDate = bookBox.get("lastReadDate") as String?;
    int streak = bookBox.get("readingStreak", defaultValue: 0) as int;
    int totalDays = bookBox.get("totalDaysRead", defaultValue: 0) as int;
    if (lastReadDate != today) {
      final lastDate = lastReadDate != null
          ? DateTime.tryParse(lastReadDate)
          : null;
      if (lastDate != null) {
        final diff = DateTime(now.year, now.month, now.day)
            .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
            .inDays;
        streak = diff == 1 ? streak + 1 : 1;
      } else {
        streak = 1;
      }
      totalDays++;
      await bookBox.put("readingStreak", streak);
      await bookBox.put("totalDaysRead", totalDays);
      await bookBox.put("lastReadDate", today);
    }
  }

  void saveBibleState(String bookKey, int chapter, String versionId) async {
    final bookBox = await Hive.openBox("settings");
    await bookBox.put("lastBook", bookKey);
    await bookBox.put("lastChapter", chapter);
    await bookBox.put("lastVersion", versionId);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    return FutureBuilder<BibleBook>(
      future: bibleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CupertinoPageScaffold(
            child: Center(child: CupertinoActivityIndicator()),
          );
        } else if (snapshot.hasError) {
          return CupertinoPageScaffold(
            child: Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(decoration: TextDecoration.none),
              ),
            ),
          );
        }

        final book = snapshot.data!;
        if (book.chapters.isEmpty) {
          return CupertinoPageScaffold(
            navigationBar: const CupertinoNavigationBar(middle: Text("Bible")),
            child: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "No Bible downloaded.",
                      style: TextStyle(decoration: TextDecoration.none),
                    ),
                    const SizedBox(height: 16),
                    CupertinoButton.filled(
                      onPressed: () => Navigator.pushNamed(context, '/manager'),
                      child: const Text("Go to Manager"),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final chapter = book.chapters[selectedChapter];
        return CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(
            context,
          ),
          navigationBar: CupertinoNavigationBar(
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                final result = await Navigator.pushNamed(context, "/books");
                if (result != null && result is Map) {
                  final bookKey = result["bookFile"] as String;
                  final chap = result["chapter"] as int;
                  final versionId = result["versionId"] as String;
                  setState(() {
                    currentBookKey = bookKey;
                    currentVersionId = versionId;
                    selectedChapter = chap - 1;
                    bibleFuture = loadBibleBook(bookKey, versionId);
                  });
                  saveBibleState(bookKey, chap, versionId);
                }
              },
              child: const Icon(CupertinoIcons.book, size: 22),
            ),
            middle: Text("${book.title} - ${selectedChapter + 1}"),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.push(
                context,
                CupertinoPageRoute(builder: (_) => BookmarksScreen()),
              ),
              child: const Icon(CupertinoIcons.bookmark, size: 22),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: chapter.verses.length,
                    itemBuilder: (context, index) {
                      final verseText = chapter.verses[index];
                      final verseReference =
                          "${book.title} ${selectedChapter + 1}:${verseText.verse}";
                      final isBookmarked = _bookmarks.any(
                        (b) => b.verseReference == verseReference,
                      );
                      final bookmarkColor =
                          _bookmarks
                              .where((b) => b.verseReference == verseReference)
                              .map(
                                (b) => b.color != null
                                    ? Color(b.color!)
                                    : CupertinoColors.systemBlue,
                              )
                              .firstOrNull ??
                          CupertinoColors.systemBlue;
                      final showTitle =
                          verseText.title != null &&
                          verseText.title!.isNotEmpty &&
                          (index == 0 ||
                              verseText.title !=
                                  chapter.verses[index - 1].title);

                      return GestureDetector(
                        onLongPress: () => _showVerseOptions(
                          context,
                          _cleanVerseText(verseText.text),
                          verseReference,
                          book.title,
                          selectedChapter + 1,
                          verseText.verse,
                        ),
                        onTap: () => _showVerseOptions(
                          context,
                          _cleanVerseText(verseText.text),
                          verseReference,
                          book.title,
                          selectedChapter + 1,
                          verseText.verse,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              left: isBookmarked
                                  ? BorderSide(color: bookmarkColor, width: 4)
                                  : BorderSide.none,
                              bottom: BorderSide(
                                color: CupertinoColors.separator.withValues(
                                  alpha: 0.4,
                                ),
                                width: 0.5,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showTitle)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    verseText.title!,
                                    style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                      color: secondaryLabel,
                                      fontSize: fontSettings.fontSize * 0.9,
                                      fontFamily: fontSettings.getFontFamily(),
                                      height: 1.4,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 30,
                                    child: Text(
                                      "${verseText.verse} ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isBookmarked
                                            ? bookmarkColor
                                            : primary,
                                        fontSize: fontSettings.fontSize,
                                        fontFamily: fontSettings
                                            .getFontFamily(),
                                        height: 1.4,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: RichText(
                                      textDirection: Directionality.of(context),
                                      text: _buildVerseSpan(
                                        verseText.text,
                                        isBookmarked ? bookmarkColor : label,
                                        CupertinoColors.systemTeal.resolveFrom(
                                          context,
                                        ),
                                        fontSettings.fontSize,
                                        fontSettings.getFontFamily(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  height: 56,
                  color: surface,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        onPressed: selectedChapter > 0
                            ? () => setState(() => selectedChapter--)
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(CupertinoIcons.chevron_left, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              selectedChapter > 0 ? '$selectedChapter' : '',
                              style: TextStyle(
                                fontSize: 13,
                                color: selectedChapter > 0
                                    ? primary
                                    : CupertinoColors.inactiveGray,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final result = await Navigator.pushNamed(
                              context,
                              "/books",
                            );
                            if (result != null && result is Map) {
                              final bookKey = result["bookFile"] as String;
                              final chap = result["chapter"] as int;
                              final versionId = result["versionId"] as String;
                              setState(() {
                                currentBookKey = bookKey;
                                currentVersionId = versionId;
                                selectedChapter = chap - 1;
                                bibleFuture = loadBibleBook(bookKey, versionId);
                              });
                              saveBibleState(bookKey, chap, versionId);
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: CupertinoColors
                                  .secondarySystemGroupedBackground
                                  .resolveFrom(context),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${book.title}  ·  Ch. ${selectedChapter + 1} / ${book.chapters.length}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        onPressed: selectedChapter < book.chapters.length - 1
                            ? () => setState(() => selectedChapter++)
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selectedChapter < book.chapters.length - 1
                                  ? '${selectedChapter + 2}'
                                  : '',
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                    selectedChapter < book.chapters.length - 1
                                    ? primary
                                    : CupertinoColors.inactiveGray,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(CupertinoIcons.chevron_right, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVerseOptions(
    BuildContext context,
    String verseText,
    String verseReference,
    String book,
    int chapter,
    String verse,
  ) {
    final isBookmarked = _bookmarks.any(
      (b) => b.verseReference == verseReference,
    );
    final existingBookmark = _bookmarks
        .where((b) => b.verseReference == verseReference)
        .firstOrNull;
    final primary = CupertinoTheme.of(context).primaryColor;
    final onPrimary = CupertinoTheme.of(context).primaryContrastingColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final fillColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final bookmarkColor = existingBookmark?.color != null
        ? Color(existingBookmark!.color!)
        : primary;

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        color: surface,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: CupertinoColors.separator,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Reference badge
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        verseReference,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    if (isBookmarked) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: bookmarkColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Verse text
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  verseText,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              // Action row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _actionBtn(
                      ctx,
                      CupertinoIcons.doc_on_doc,
                      'Copy',
                      fillColor,
                      primary,
                      () {
                        Clipboard.setData(
                          ClipboardData(text: '$verseText\n\n$verseReference'),
                        );
                        Navigator.pop(ctx);
                        _showToast('Verse copied');
                      },
                    ),
                    const SizedBox(width: 10),
                    _actionBtn(
                      ctx,
                      CupertinoIcons.share,
                      'Share',
                      primary,
                      onPrimary,
                      () {
                        Share.share(
                          '$verseText\n\n$verseReference',
                          subject: 'Bible Verse: $verseReference',
                        );
                        Navigator.pop(ctx);
                      },
                      filled: true,
                    ),
                    const SizedBox(width: 10),
                    _actionBtn(
                      ctx,
                      isBookmarked
                          ? CupertinoIcons.bookmark_fill
                          : CupertinoIcons.bookmark,
                      isBookmarked ? 'Remove' : 'Bookmark',
                      isBookmarked
                          ? bookmarkColor.withValues(alpha: 0.15)
                          : fillColor,
                      isBookmarked ? bookmarkColor : primary,
                      () async {
                        if (!isBookmarked) {
                          Navigator.pop(ctx);
                          final color = await _pickBookmarkColor(context);
                          await _toggleBookmark(
                            verseText,
                            verseReference,
                            book,
                            chapter,
                            verse,
                            selectedColor: color,
                          );
                        } else {
                          await _toggleBookmark(
                            verseText,
                            verseReference,
                            book,
                            chapter,
                            verse,
                          );
                          Navigator.pop(ctx);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(
    BuildContext ctx,
    IconData icon,
    String label,
    Color bg,
    Color fg,
    VoidCallback onTap, {
    bool filled = false,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: fg,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
