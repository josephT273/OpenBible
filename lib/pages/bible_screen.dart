import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/verse_selection_bar.dart';
import 'package:provider/provider.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> with WidgetsBindingObserver {
  late Future<BibleBook> bibleFuture;
  int currentBookKey = 0;
  String currentVersionId = "KJV";
  int selectedChapter = 0;
  bool _initialized = false;

  final ScrollController _scrollController = ScrollController();
  bool _isVisible = true;
  List<VerseBookmark> _bookmarks = [];
  late AppDatabase _db;

  // Recent verses: list of {book, chapter, versionId}
  List<Map<String, dynamic>> _recentVerses = [];

  // Multi-verse selection state
  bool _multiSelectMode = false;
  final Set<int> _selectedIndices = {};

  double _pinchStartSize = 16.0;

  int? _highlightedVerseIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _db = AppDatabase.instance;
    _loadBookmarks();
    _loadRecentVerses();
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
    final pending = provider.pendingNavigation;
    if (pending != null && mounted) {
      provider.clearPendingNavigation();
      _navigateToVerse(
        pending['bookId'] as int,
        pending['chapter'] as int,
        pending['verse'] as String?,
      );
    }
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

  Future<void> _navigateToVerse(int bookId, int chapter, String? verse) async {
    if (!mounted) return;
    setState(() {
      currentBookKey = bookId;
      selectedChapter = chapter - 1;
      bibleFuture = loadBibleBook(bookId, currentVersionId).then((book) {
        if (verse != null) {
          Future.delayed(
            const Duration(milliseconds: 500),
            () => _flashVerse(verse),
          );
        }
        return book;
      });
    });
  }

  Future<void> _checkForSearchVerse() async {
    final bookBox = await Hive.openBox("settings");
    final savedBook = bookBox.get("lastBook");
    final savedChapter = bookBox.get("lastChapter") as int?;
    final savedVerse = bookBox.get("lastVerse") as String?;
    if (savedBook != null && savedChapter != null && mounted) {
      await bookBox.delete("lastVerse");
      await bookBox.delete("lastBook");
      await bookBox.delete("lastChapter");
      // Resolve book name to ID if stored as string (backward compat)
      int bookId;
      if (savedBook is int) {
        bookId = savedBook;
      } else {
        final resolved = await getBookId(savedBook as String, currentVersionId);
        bookId = resolved ?? 0;
      }
      _navigateToVerse(bookId, savedChapter, savedVerse);
    }
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await _db.getAllBookmarks();
    if (mounted) setState(() => _bookmarks = bookmarks);
  }

  Future<void> _loadRecentVerses() async {
    final box = await Hive.openBox("settings");
    final raw = box.get("recentVerses");
    if (raw is List) {
      setState(() {
        _recentVerses = raw
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      });
    }
  }

  Future<void> _saveRecentVerse(
    String book,
    int chapter,
    String versionId,
  ) async {
    final box = await Hive.openBox("settings");
    final entry = {'book': book, 'chapter': chapter, 'versionId': versionId};
    _recentVerses.removeWhere(
      (e) =>
          e['book'] == book &&
          e['chapter'] == chapter &&
          e['versionId'] == versionId,
    );
    _recentVerses.insert(0, entry);
    if (_recentVerses.length > 10) _recentVerses = _recentVerses.sublist(0, 10);
    await box.put("recentVerses", _recentVerses);
    if (mounted) setState(() {});
  }

  void loadBibleState() async {
    if (_initialized) return;
    final bookBox = await Hive.openBox("settings");
    final savedVersion = bookBox.get("lastVersion") as String?;
    final savedVerse = bookBox.get("lastVerse") as String?;
    final savedBook = bookBox.get("lastBook");
    final savedChapter = bookBox.get("lastChapter") as int?;
    final provider = context.read<BibleProvider>();
    currentVersionId = savedVersion ?? provider.currentVersion?.file ?? "KJV";
    final isSearchNavigation = savedBook != null && savedChapter != null;
    final versionBookKey = "lastBook_$currentVersionId";

    // Resolve stored book value to int ID
    Future<int> resolveStoredBook(dynamic val) async {
      if (val is int) return val;
      if (val is String && val.isNotEmpty) {
        final resolved = await getBookId(val, currentVersionId);
        return resolved ?? 0;
      }
      return 0;
    }

    if (isSearchNavigation) {
      currentBookKey = await resolveStoredBook(savedBook);
      selectedChapter = savedChapter - 1;
    } else {
      final stored = bookBox.get(versionBookKey);
      currentBookKey = await resolveStoredBook(stored);
      selectedChapter = 0;
    }

    _initialized = true;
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
          bookBox.put(versionBookKey, currentBookKey);
          if (book.title.isNotEmpty) {
            _saveRecentVerse(book.title, selectedChapter + 1, currentVersionId);
            _autoMarkReadingPlan(book.title, selectedChapter + 1);
          }
          if (savedVerse != null) {
            Future.delayed(
              const Duration(milliseconds: 500),
              () => _flashVerse(savedVerse),
            );
          }
          _updateReadingStreak(book.title, selectedChapter + 1);
          return book;
        });
      });
    }
  }

  Future<void> _flashVerse(String verseNum) async {
    if (!mounted) return;
    final zeroBased =
        (int.tryParse(
              verseNum.contains('-') ? verseNum.split('-')[0] : verseNum,
            ) ??
            1) -
        1;
    if (zeroBased < 0) return;

    if (zeroBased <= _scrollController.position.maxScrollExtent) {
      _scrollController.jumpTo(zeroBased * 50);
    }

    for (int i = 0; i < 3; i++) {
      if (!mounted) return;
      setState(() => _highlightedVerseIndex = zeroBased);
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      setState(() => _highlightedVerseIndex = null);
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  String _cleanVerseText(String text) =>
      text.replaceAll(RegExp(r'\{[HG]\d+\}'), '');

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

  Future<void> _updateReadingStreak(String book, int chapter) async {
    if (!mounted) return;
    final provider = context.read<ReadingPlanProvider>();
    await provider.recordChapterRead(book, chapter);
  }

  void saveBibleState(int bookId, int chapter, String versionId) async {
    final bookBox = await Hive.openBox("settings");
    await bookBox.put("lastBook", bookId);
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
    final readingMode = Provider.of<ReadingModeProvider>(context);
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final isReadingMode = readingMode.isReadingMode;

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
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.manager),
                      child: const Text("Go to Manager"),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final chapter = book.chapters[selectedChapter];
        final effectiveFontSize = isReadingMode
            ? (fontSettings.fontSize * 1.15).clamp(
                FontSettingsProvider.minFontSize,
                FontSettingsProvider.maxFontSize,
              )
            : fontSettings.fontSize;

        return CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(
            context,
          ),
          navigationBar: isReadingMode
              ? CupertinoNavigationBar(
                  backgroundColor: CupertinoColors.systemGroupedBackground
                      .resolveFrom(context)
                      .withValues(alpha: 0.3),
                  border: Border(
                    bottom: BorderSide(
                      color: CupertinoColors.separator.withValues(alpha: 0.15),
                    ),
                  ),
                  middle: GestureDetector(
                    onTap: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.books,
                      );
                      if (result != null && result is Map) {
                        _setBibleState(
                          bookKey: result["bookFile"] as int,
                          chapter: (result["chapter"] as int) - 1,
                          versionId: result["versionId"] as String,
                        );
                      }
                    },
                    child: Text(
                      "${book.title}  ·  ${selectedChapter + 1}",
                      style: TextStyle(
                        fontWeight: AppFontWeight.semibold,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  trailing: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => readingMode.toggleReadingMode(),
                    child: Icon(
                      CupertinoIcons.book_circle_fill,
                      size: AppIconSize.medium + 2,
                      color: primary,
                    ),
                  ),
                )
              : CupertinoNavigationBar(
                  backgroundColor: CupertinoColors.systemGroupedBackground
                      .resolveFrom(context)
                      .withValues(alpha: 0.3),
                  border: Border(
                    bottom: BorderSide(
                      color: CupertinoColors.separator.withValues(alpha: 0.15),
                    ),
                  ),
                  leading: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.books,
                        arguments: {
                          "bookFile": currentBookKey,
                          "chapter": selectedChapter + 1,
                          "versionId": currentVersionId,
                        },
                      );
                      if (result != null && result is Map) {
                        final bookKey = result["bookFile"] as int;
                        final chap = result["chapter"] as int;
                        final versionId = result["versionId"] as String;
                        _setBibleState(
                          bookKey: bookKey,
                          chapter: chap - 1,
                          versionId: versionId,
                        );
                      }
                    },
                    child: Icon(
                      CupertinoIcons.book,
                      size: AppIconSize.medium + 2,
                      color: primary,
                    ),
                  ),
                  middle: GestureDetector(
                    onTap: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.books,
                      );
                      if (result != null && result is Map) {
                        _setBibleState(
                          bookKey: result["bookFile"] as int,
                          chapter: (result["chapter"] as int) - 1,
                          versionId: result["versionId"] as String,
                        );
                      }
                    },
                    child: Text(
                      "${book.title}  ·  ${selectedChapter + 1}",
                      style: TextStyle(
                        fontWeight: AppFontWeight.semibold,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.split,
                          arguments: {
                            'bookId': currentBookKey,
                            'chapter': selectedChapter + 1,
                          },
                        ),
                        child: Icon(
                          CupertinoIcons.arrow_right_arrow_left,
                          size: AppIconSize.medium,
                          color: primary,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () async {
                          final result = await Navigator.pushNamed(
                            context,
                            AppRoutes.bookmarks,
                          );
                          if (result is Map &&
                              result['navigateToVerse'] == true) {
                            _checkForSearchVerse();
                          }
                        },
                        child: Icon(
                          CupertinoIcons.bookmark,
                          size: AppIconSize.medium + 2,
                          color: primary,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => readingMode.toggleReadingMode(),
                        child: Icon(
                          CupertinoIcons.textformat_size,
                          size: AppIconSize.medium,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onScaleStart: (_) =>
                              _pinchStartSize = fontSettings.fontSize,
                          onScaleUpdate: (details) {
                            if (details.pointerCount >= 2) {
                              final newSize =
                                  (_pinchStartSize *
                                          (1.0 + (details.scale - 1.0) * 0.5))
                                      .clamp(
                                        FontSettingsProvider.minFontSize,
                                        FontSettingsProvider.maxFontSize,
                                      );
                              fontSettings.setFontSizePreview(newSize);
                            }
                          },
                          onScaleEnd: (_) {
                            fontSettings.saveFontSize();
                          },
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: EdgeInsets.only(
                              bottom:
                                  MediaQuery.of(context).padding.bottom + 220,
                            ),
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
                                      .where(
                                        (b) =>
                                            b.verseReference == verseReference,
                                      )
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

                              final isSelected =
                                  _multiSelectMode &&
                                  _selectedIndices.contains(index);

                              return GestureDetector(
                                onTap: () {
                                  if (_multiSelectMode) {
                                    setState(() {
                                      if (_selectedIndices.contains(index)) {
                                        _selectedIndices.remove(index);
                                        if (_selectedIndices.isEmpty) {
                                          _multiSelectMode = false;
                                        }
                                      } else {
                                        _selectedIndices.add(index);
                                      }
                                    });
                                  } else {
                                    setState(() {
                                      _multiSelectMode = true;
                                      _selectedIndices.add(index);
                                    });
                                  }
                                },
                                child: Container(
                                  margin: EdgeInsets.symmetric(
                                    horizontal: isReadingMode
                                        ? AppSpacing.sm
                                        : AppSpacing.xs,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primary.withValues(alpha: 0.06)
                                        : _highlightedVerseIndex == index
                                        ? CupertinoColors.systemYellow
                                              .withValues(alpha: 0.25)
                                        : null,
                                    borderRadius: AppRadius.smBr,
                                    border: isSelected
                                        ? Border.all(
                                            color: primary.withValues(
                                              alpha: 0.15,
                                            ),
                                            width: 1,
                                          )
                                        : null,
                                  ),
                                  padding: EdgeInsets.fromLTRB(
                                    isReadingMode
                                        ? AppSpacing.sm + 2
                                        : AppSpacing.sm,
                                    isReadingMode
                                        ? AppSpacing.sm
                                        : AppSpacing.xs + 2,
                                    isReadingMode
                                        ? AppSpacing.sm + 2
                                        : AppSpacing.sm,
                                    isReadingMode
                                        ? AppSpacing.sm
                                        : AppSpacing.xs + 2,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.xs + 2,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isBookmarked
                                              ? bookmarkColor.withValues(
                                                  alpha: 0.12,
                                                )
                                              : primary.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          verseText.verse,
                                          style: TextStyle(
                                            fontWeight: AppFontWeight.semibold,
                                            color: isBookmarked
                                                ? bookmarkColor
                                                : primary,
                                            fontSize: effectiveFontSize * 0.75,
                                            fontFamily: fontSettings
                                                .getFontFamily(),
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs + 2),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (showTitle)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: AppSpacing.xs,
                                                ),
                                                child: Text(
                                                  verseText.title!,
                                                  style: TextStyle(
                                                    fontStyle: FontStyle.italic,
                                                    color: secondaryLabel,
                                                    fontSize:
                                                        effectiveFontSize *
                                                        0.85,
                                                    fontFamily: fontSettings
                                                        .getFontFamily(),
                                                    height: isReadingMode
                                                        ? 1.6
                                                        : 1.4,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                ),
                                              ),
                                            RichText(
                                              textDirection: Directionality.of(
                                                context,
                                              ),
                                              text: _buildVerseSpan(
                                                verseText.text,
                                                isBookmarked
                                                    ? bookmarkColor
                                                    : label,
                                                CupertinoColors.systemTeal
                                                    .resolveFrom(context),
                                                effectiveFontSize,
                                                fontSettings.getFontFamily(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: AppSpacing.xs + 2,
                                          ),
                                          child: Icon(
                                            CupertinoIcons
                                                .check_mark_circled_solid,
                                            size: AppIconSize.small + 4,
                                            color: primary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: !isReadingMode || _multiSelectMode
                      ? _buildBottomBar(
                          primary,
                          secondaryLabel,
                          surface,
                          book,
                          chapter,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRecentModal() {
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        color: surface,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent',
                        style: TextStyle(
                          fontSize: AppFontSize.title,
                          fontWeight: AppFontWeight.semibold,
                          color: label,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(ctx),
                      child: const Icon(CupertinoIcons.xmark_circle),
                    ),
                  ],
                ),
              ),
              Container(height: 0.5, color: CupertinoColors.separator),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _recentVerses.length,
                  itemBuilder: (_, i) {
                    final r = _recentVerses[i];
                    final bookName = r['book'] as String;
                    final chap = r['chapter'] as int;
                    final vId = r['versionId'] as String;
                    return GestureDetector(
                      onTap: () async {
                        Navigator.pop(ctx);
                        final bookId = await getBookId(bookName, vId);
                        _setBibleState(
                          bookKey: bookId ?? 0,
                          chapter: chap - 1,
                          versionId: vId,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md + 2,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: CupertinoColors.separator,
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.book,
                              size: AppIconSize.small + 4,
                              color: primary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                '$bookName  Ch. $chap',
                                style: TextStyle(
                                  fontSize: AppFontSize.body + 1,
                                  color: label,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            Text(
                              vId.replaceAll('.sqlite', '').toUpperCase(),
                              style: TextStyle(
                                fontSize: AppFontSize.caption,
                                color: secondaryLabel,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              CupertinoIcons.chevron_right,
                              size: AppIconSize.small,
                              color: secondaryLabel,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navBtn(IconData icon, Color color, VoidCallback? onTap) {
    final disabled = color == CupertinoColors.inactiveGray;
    return CupertinoButton(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      onPressed: onTap,
      child: Icon(
        icon,
        size: AppIconSize.medium,
        color: disabled ? CupertinoColors.inactiveGray : color,
      ),
    );
  }

  Widget _buildBottomBar(
    Color primary,
    Color secondaryLabel,
    Color surface,
    BibleBook book,
    BibleChapter chapter,
  ) {
    if (_multiSelectMode) {
      return _buildSelectionBar(book, chapter);
    }
    return AnimatedSlide(
      offset: _isVisible ? Offset.zero : const Offset(0, 1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: _isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: _buildNavBar(primary, secondaryLabel, surface, book, chapter),
      ),
    );
  }

  Widget _buildNavBar(
    Color primary,
    Color secondaryLabel,
    Color surface,
    BibleBook book,
    BibleChapter chapter,
  ) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 600;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: isWide
            ? MediaQuery.of(context).padding.bottom + AppSpacing.sm
            : MediaQuery.of(context).padding.bottom + AppSpacing.xxl + 40,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.xlBr,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color:
                  (isDark
                          ? CupertinoColors.systemGrey6
                          : CupertinoColors.tertiarySystemBackground)
                      .resolveFrom(context)
                      .withValues(alpha: 0.55),
              borderRadius: AppRadius.xlBr,
              border: Border.all(
                color: CupertinoColors.separator.withValues(alpha: 0.15),
              ),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    const SizedBox(width: AppSpacing.xs),
                    _navBtn(
                      CupertinoIcons.clock,
                      _recentVerses.isNotEmpty
                          ? primary
                          : CupertinoColors.inactiveGray,
                      _recentVerses.isNotEmpty
                          ? () => _showRecentModal()
                          : null,
                    ),
                    _navBtn(
                      CupertinoIcons.chevron_left,
                      selectedChapter > 0
                          ? primary
                          : CupertinoColors.inactiveGray,
                      selectedChapter > 0
                          ? () => _setBibleState(
                              bookKey: currentBookKey,
                              chapter: selectedChapter - 1,
                              versionId: currentVersionId,
                            )
                          : null,
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          final result = await Navigator.pushNamed(
                            context,
                            AppRoutes.books,
                          );
                          if (result != null && result is Map) {
                            final bk = result["bookFile"] as int;
                            final chap = result["chapter"] as int;
                            final vId = result["versionId"] as String;
                            _setBibleState(
                              bookKey: bk,
                              chapter: chap - 1,
                              versionId: vId,
                            );
                          }
                        },
                        child: Container(
                          height: 34,
                          margin: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? CupertinoColors.systemGrey5
                                      .resolveFrom(context)
                                      .withValues(alpha: 0.5)
                                : CupertinoColors.systemBackground
                                      .resolveFrom(context)
                                      .withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(
                              color: CupertinoColors.separator.withValues(
                                alpha: 0.12,
                              ),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${book.title}  ·  ${selectedChapter + 1} / ${book.chapters.length}',
                            style: TextStyle(
                              fontSize: AppFontSize.caption + 1,
                              fontWeight: AppFontWeight.semibold,
                              color: primary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _navBtn(
                      CupertinoIcons.chevron_right,
                      selectedChapter < book.chapters.length - 1
                          ? primary
                          : CupertinoColors.inactiveGray,
                      selectedChapter < book.chapters.length - 1
                          ? () => _setBibleState(
                              bookKey: currentBookKey,
                              chapter: selectedChapter + 1,
                              versionId: currentVersionId,
                            )
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionBar(BibleBook book, BibleChapter chapter) {
    final sorted = _selectedIndices.toList()..sort();
    final selectedVerses = sorted.map((i) => chapter.verses[i]).toList();
    final combinedText = selectedVerses
        .map((v) => _cleanVerseText(v.text))
        .join(' ');
    final firstRef =
        '${book.title} ${selectedChapter + 1}:${selectedVerses.first.verse}';
    final lastRef =
        '${book.title} ${selectedChapter + 1}:${selectedVerses.last.verse}';
    final ref = firstRef == lastRef
        ? firstRef
        : '$firstRef-${selectedVerses.last.verse}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: VerseSelectionBar(
        count: _selectedIndices.length,
        combinedText: combinedText,
        reference: ref,
        book: book.title,
        chapter: selectedChapter + 1,
        bookKey: currentBookKey,
        versionId: currentVersionId,
        verseNumbers: sorted.map((i) => chapter.verses[i].verse).toList(),
        onExit: _exitMultiSelect,
        onBookmarkWithColor: (int argb) =>
            _bookmarkSelectionWithColor(selectedVerses, book.title, argb),
      ),
    );
  }

  Future<void> _bookmarkSelectionWithColor(
    List<Verse> selectedVerses,
    String bookTitle,
    int argb,
  ) async {
    for (final v in selectedVerses) {
      final vRef = '$bookTitle ${selectedChapter + 1}:${v.verse}';
      final existingIndex = _bookmarks.indexWhere(
        (b) => b.verseReference == vRef,
      );
      if (existingIndex >= 0) {
        final existing = _bookmarks[existingIndex];
        final updated = existing.copyWith(color: argb);
        await _db.updateBookmark(updated);
      } else {
        await _db.addBookmark(
          VerseBookmark(
            verseText: _cleanVerseText(v.text),
            verseReference: vRef,
            book: bookTitle,
            chapter: selectedChapter + 1,
            verse: int.tryParse(v.verse) ?? 0,
            dateAdded: DateTime.now(),
            color: argb,
          ),
        );
      }
    }
    await _loadBookmarks();
    _exitMultiSelect();
  }

  void _exitMultiSelect() {
    setState(() {
      _multiSelectMode = false;
      _selectedIndices.clear();
    });
  }

  void _setBibleState({
    required int bookKey,
    required int chapter,
    required String versionId,
    bool persist = true,
  }) {
    setState(() {
      currentBookKey = bookKey;
      selectedChapter = chapter;
      currentVersionId = versionId;
      _multiSelectMode = false;
      _selectedIndices.clear();
    });

    bibleFuture = loadBibleBook(bookKey, versionId).then((b) {
      if (b.title.isNotEmpty) {
        _saveRecentVerse(b.title, chapter + 1, versionId);
        _autoMarkReadingPlan(b.title, chapter + 1);
      }
      return b;
    });

    if (persist) {
      saveBibleState(bookKey, chapter + 1, versionId);
    }
  }

  void _autoMarkReadingPlan(String book, int chapter) {
    try {
      final provider = context.read<ReadingPlanProvider>();
      final todaySchedule = provider.getTodaySchedule();
      if (todaySchedule == null) return;
      for (final entry in todaySchedule.entries) {
        if (entry.book == book &&
            entry.chapter == chapter &&
            entry.status == EntryStatus.pending) {
          provider.markEntryCompleted(entry.planId, book, chapter);
        }
      }
    } catch (_) {}
  }
}
