import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/pages/bookmarks_screen.dart';
import 'package:openbible/pages/verse_comparison_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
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
  int _multiSelectStart = 0;
  int _multiSelectEnd = 0;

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
      final existing = _bookmarks[existingIndex];
      if (selectedColor != null && existing.color != selectedColor) {
        final updated = existing.copyWith(color: selectedColor);
        await _db.updateBookmark(updated);
        await _loadBookmarks();
        if (mounted) _showToast('Bookmark color updated');
      } else {
        await _db.deleteBookmark(existing);
        await _loadBookmarks();
        if (mounted) _showToast('Bookmark removed');
      }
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
          _updateReadingStreak();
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

  int _parseVerseNumber(String verse) =>
      int.tryParse(verse.contains('-') ? verse.split('-')[0] : verse) ?? 1;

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
                final result = await Navigator.pushNamed(
                  context,
                  "/books",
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
              child: const Icon(CupertinoIcons.book, size: 22),
            ),
            middle: Text("${book.title} - ${selectedChapter + 1}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.pushNamed(context, '/split', arguments: {
                    'bookId': currentBookKey,
                    'chapter': selectedChapter + 1,
                  }),
                  child: const Icon(CupertinoIcons.doc_on_doc, size: 20),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      CupertinoPageRoute(builder: (_) => BookmarksScreen()),
                    );
                    if (result is Map && result['navigateToVerse'] == true) {
                      _checkForSearchVerse();
                    }
                  },
                  child: const Icon(CupertinoIcons.bookmark, size: 22),
                ),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onScaleUpdate: (details) {
                      if (details.pointerCount >= 2) {
                        final scaleDelta = details.scale - 1.0;
                        final newSize = (fontSettings.fontSize +
                                scaleDelta *
                                    FontSettingsProvider.maxFontSize *
                                    0.15)
                            .clamp(
                              FontSettingsProvider.minFontSize,
                              FontSettingsProvider.maxFontSize,
                            );
                        fontSettings.setFontSize(newSize);
                      }
                    },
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

                      final isSelected = _multiSelectMode &&
                          index >= _multiSelectStart &&
                          index <= _multiSelectEnd;

                      return GestureDetector(
                        onTap: () {
                          if (_multiSelectMode) {
                            setState(() {
                              if (index < _multiSelectStart) {
                                _multiSelectStart = index;
                              } else {
                                _multiSelectEnd = index;
                              }
                            });
                          } else {
                            _showVerseOptions(
                              context,
                              _cleanVerseText(verseText.text),
                              verseReference,
                              book.title,
                              selectedChapter + 1,
                              verseText.verse,
                            );
                          }
                        },
                        onLongPress: () {
                          setState(() {
                            _multiSelectMode = true;
                            _multiSelectStart = index;
                            _multiSelectEnd = index;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _highlightedVerseIndex == index
                                ? CupertinoColors.systemYellow.withValues(alpha: 0.3)
                                : isSelected
                                    ? CupertinoColors.systemTeal.withValues(alpha: 0.15)
                                    : null,
                            border: Border(
                              left: isBookmarked
                                  ? BorderSide(color: bookmarkColor, width: 4)
                                  : BorderSide.none,
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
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
              ),
              _multiSelectMode
                    ? _buildMultiSelectBar(primary, secondaryLabel, surface, book, chapter)
                    : _buildNavBar(primary, secondaryLabel, surface, book, chapter),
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
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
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
                          horizontal: 16,
                          vertical: 14,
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
                            Icon(CupertinoIcons.book, size: 18, color: primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '$bookName  Ch. $chap',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: label,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            Text(
                              vId.replaceAll('.sqlite', '').toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryLabel,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_right,
                              size: 14,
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
    final labelColor = CupertinoColors.label.resolveFrom(context);
    final bookmarkColor = existingBookmark?.color != null
        ? Color(existingBookmark!.color!)
        : primary;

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

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          color: surface,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                // Color picker — tap immediately bookmarks + closes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: colors.map((c) {
                      final argb = c.toARGB32();
                      return GestureDetector(
                        onTap: () async {
                          Navigator.pop(ctx);
                          await _toggleBookmark(
                            verseText,
                            verseReference,
                            book,
                            chapter,
                            verse,
                            selectedColor: argb,
                          );
                        },
                        child: Container(
                          width: 30,
                          height: 30,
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
                ),
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: CupertinoColors.separator,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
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
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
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
                      color: labelColor,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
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
                            ClipboardData(
                              text: '$verseText\n\n$verseReference',
                            ),
                          );
                          Navigator.pop(ctx);
                          _showToast('Verse copied');
                        },
                      ),
                      const SizedBox(width: 8),
                      _actionBtn(
                        ctx,
                        CupertinoIcons.share,
                        'Share',
                        primary,
                        onPrimary,
                        () {
                          SharePlus.instance.share(
                            ShareParams(
                              text: '$verseText\n\n$verseReference',
                              title: 'Bible Verse: $verseReference',
                            ),
                          );
                          Navigator.pop(ctx);
                        },
                        filled: true,
                      ),
                      
                      const SizedBox(width: 8),
                      _actionBtn(
                        ctx,
                        CupertinoIcons.doc_text,
                        'Note',
                        fillColor,
                        primary,
                        () {
                          Navigator.pop(ctx);
                          _addToNote(
                            verseText,
                            verseReference,
                            book,
                            chapter,
                            verse,
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      _actionBtn(
                        ctx,
                        CupertinoIcons.arrow_right_arrow_left,
                        'Compare',
                        fillColor,
                        primary,
                        () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => VerseComparisonScreen(
                                bookName: book,
                                bookId: currentBookKey,
                                chapter: chapter,
                                verseNumber: verse,
                              ),
                            ),
                          );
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
      ),
    );
  }

  void _addToNote(
    String verseText,
    String verseReference,
    String book,
    int chapter,
    String verse,
  ) {
    final titleController = TextEditingController(text: verseReference);
    final contentController = TextEditingController(text: verseText);
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        color: CupertinoTheme.of(context).scaffoldBackgroundColor,
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Add to Note',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: label,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () async {
                        final title = titleController.text;
                        final content = contentController.text;
                        if (title.isNotEmpty) {
                          await NoteDatabase().addNote(
                            Note(
                              title: title,
                              content: content,
                              verse: verseText,
                              verseReference: verseReference,
                              book: book,
                              chapter: chapter,
                              verseNumber: verse,
                              date: DateTime.now(),
                              isBookmark: false,
                              isLocalOnly: true,
                            ),
                          );
                          Navigator.pop(ctx);
                          _showToast('Added to notes');
                        }
                      },
                      child: Text(
                        'Save',
                        style: TextStyle(
                          color: CupertinoTheme.of(context).primaryColor,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 0.5, color: CupertinoColors.separator),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    CupertinoTextField(
                      controller: titleController,
                      placeholder: 'Title',
                      decoration: null,
                      style: TextStyle(
                        color: label,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.none,
                      ),
                      placeholderStyle: TextStyle(
                        color: secondaryLabel,
                        fontSize: 16,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    Container(height: 0.5, color: CupertinoColors.separator),
                    CupertinoTextField(
                      controller: contentController,
                      placeholder: 'Note',
                      decoration: null,
                      maxLines: 4,
                      style: TextStyle(
                        color: label,
                        fontSize: 15,
                        decoration: TextDecoration.none,
                      ),
                      placeholderStyle: TextStyle(
                        color: secondaryLabel,
                        fontSize: 15,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar(Color primary, Color secondaryLabel, Color surface, BibleBook book, BibleChapter chapter) {
    return Container(
      height: 56,
      color: surface,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            onPressed: _recentVerses.isNotEmpty
                ? () => _showRecentModal()
                : null,
            child: Icon(
              CupertinoIcons.clock,
              size: 20,
              color: _recentVerses.isNotEmpty
                  ? primary
                  : CupertinoColors.inactiveGray,
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            onPressed: selectedChapter > 0
                ? () {
                    _setBibleState(
                      bookKey: currentBookKey,
                      chapter: selectedChapter - 1,
                      versionId: currentVersionId,
                    );
                  }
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
                ? () {
                    _setBibleState(
                      bookKey: currentBookKey,
                      chapter: selectedChapter + 1,
                      versionId: currentVersionId,
                    );
                  }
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
    );
  }

  Widget _buildMultiSelectBar(Color primary, Color secondaryLabel, Color surface, BibleBook book, BibleChapter chapter) {
    final count = _multiSelectEnd - _multiSelectStart + 1;
    final selectedVerses = chapter.verses.sublist(_multiSelectStart, _multiSelectEnd + 1);
    final combinedText = selectedVerses.map((v) => _cleanVerseText(v.text)).join(' ');
    final firstRef = '${book.title} ${selectedChapter + 1}:${selectedVerses.first.verse}';
    final lastRef = '${book.title} ${selectedChapter + 1}:${selectedVerses.last.verse}';
    final ref = firstRef == lastRef ? firstRef : '$firstRef-${selectedVerses.last.verse}';

    return Container(
      height: 56,
      color: surface,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Icon(CupertinoIcons.selection_pin_in_out, size: 16, color: primary),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: primary,
              decoration: TextDecoration.none,
            ),
          ),
          const Spacer(),
          _barBtn(CupertinoIcons.doc_on_doc, primary, () {
            Clipboard.setData(ClipboardData(text: '$combinedText\n\n$ref'));
            _showToast('Verses copied');
            setState(() => _multiSelectMode = false);
          }),
          const SizedBox(width: 12),
          _barBtn(CupertinoIcons.share, primary, () {
            SharePlus.instance.share(
              ShareParams(text: '$combinedText\n\n$ref', title: 'Bible: $ref'),
            );
            setState(() => _multiSelectMode = false);
          }),
          const SizedBox(width: 12),
          _barBtn(CupertinoIcons.bookmark, primary, () async {
            for (final v in selectedVerses) {
              final vRef = '${book.title} ${selectedChapter + 1}:${v.verse}';
              await _toggleBookmark(
                _cleanVerseText(v.text), vRef, book.title,
                selectedChapter + 1, v.verse,
              );
            }
            await _loadBookmarks();
            setState(() => _multiSelectMode = false);
          }),
          const SizedBox(width: 12),
          _barBtn(CupertinoIcons.xmark, CupertinoColors.inactiveGray, () {
            setState(() => _multiSelectMode = false);
          }),
        ],
      ),
    );
  }

  Widget _barBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: 22, color: color),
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 18),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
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
      final todayPlans = provider.getAllTodaysPlans();
      for (final tp in todayPlans) {
        for (final a in tp['assignments'] as List<Map<String, dynamic>>) {
          if (a['book'] == book && a['chapter'] == chapter && !(a['completed'] as bool)) {
            provider.markCompleted(
              a['planId'] as String,
              a['date'] as String,
              book,
              chapter,
            ).then((milestone) {
              if (milestone != null && mounted) {
                _showMilestoneDialog(milestone);
              }
            });
          }
        }
      }
    } catch (_) {}
  }

  void _showMilestoneDialog(int milestone) {
    final gifts = {
      3: '3-Day Streak! Keep going!',
      7: 'One Week! You are building a great habit!',
      14: 'Two Weeks Strong! Amazing dedication!',
      30: 'One Month! You are a reading warrior!',
      60: 'Two Months! Incredible commitment!',
      90: '90 Days! The Word is transforming you!',
      180: 'Half a Year! You are a true disciple!',
      365: 'ONE YEAR! You have read through God\'s Word! Hallelujah!',
    };
    final msg = gifts[milestone] ?? 'Congratulations on your $milestone-day streak!';
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('🎉 Gift Unlocked!'),
        content: Text(msg),
        actions: [
          CupertinoDialogAction(
            child: const Text('Claim'),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }
}
