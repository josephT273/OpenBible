import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/pages/bookmarks_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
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
      if (_scrollController.position.userScrollDirection == ScrollDirection.reverse) {
        if (_isVisible) setState(() => _isVisible = false);
      } else if (_scrollController.position.userScrollDirection == ScrollDirection.forward) {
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
    if (state == AppLifecycleState.resumed) {
      _checkForSearchVerse();
    }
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
            Future.delayed(const Duration(milliseconds: 500), () {
              _scrollToVerse(savedVerse);
            });
          }
          return book;
        });
      });
    }
  }

  Future<void> _loadBookmarks() async {
    final bookmarks = await _db.getAllBookmarks();
    if (mounted) {
      setState(() {
        _bookmarks = bookmarks;
      });
    }
  }

  Future<void> _toggleBookmark(
    String verseText,
    String verseReference,
    String book,
    int chapter,
    String verse,
  ) async {
    final existingIndex = _bookmarks.indexWhere(
      (b) => b.verseReference == verseReference,
    );

    if (existingIndex >= 0) {
      await _db.deleteBookmark(_bookmarks[existingIndex]);
    } else {
      await _db.addBookmark(
        VerseBookmark(
          verseText: verseText,
          verseReference: verseReference,
          book: book,
          chapter: chapter,
          verse: _parseVerseNumber(verse),
          dateAdded: DateTime.now(),
        ),
      );
    }

    await _loadBookmarks();

    if (mounted) {
      _showToast(existingIndex >= 0 ? 'Bookmark removed' : 'Verse bookmarked');
    }
  }

  void _showToast(String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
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
              color: isDark ? kDarkSurfaceVariant : kLightSurfaceVariant,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: CupertinoColors.black.withValues(alpha: 0.15), blurRadius: 8)],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: isDark ? kDarkOnSurface : kLightOnSurface,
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
    String? lastReadBook = bookBox.get(versionBookKey) as String?;
    currentBookKey = isSearchNavigation ? savedBook : (lastReadBook ?? '');
    selectedChapter = isSearchNavigation ? savedChapter - 1 : 0;

    if (isSearchNavigation) {
      await bookBox.delete("lastBook");
      await bookBox.delete("lastChapter");
      await bookBox.delete("lastVerse");
    }

    if (mounted) {
      setState(() {
        bibleFuture = loadBibleBook(currentBookKey, currentVersionId).then((book) {
          bookBox.put(versionBookKey, book.title);
          if (savedVerse != null) {
            Future.delayed(const Duration(milliseconds: 500), () {
              _scrollToVerse(savedVerse);
            });
          }
          _updateReadingStreak();
          return book;
        });
      });
    }
  }

  void _scrollToVerse(String verseNum) {
    int index;
    if (verseNum.contains('-')) {
      final parts = verseNum.split('-');
      index = int.tryParse(parts[0]) ?? 1;
    } else {
      index = int.tryParse(verseNum) ?? 1;
    }
    if (index > 0 && index <= _scrollController.position.maxScrollExtent) {
      _scrollController.jumpTo((index - 1) * 50);
    }
  }

  int _parseVerseNumber(String verse) {
    if (verse.contains('-')) {
      final parts = verse.split('-');
      return int.tryParse(parts[0]) ?? 1;
    }
    return int.tryParse(verse) ?? 1;
  }

  Future<void> _updateReadingStreak() async {
    final bookBox = await Hive.openBox("settings");
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();
    final lastReadDate = bookBox.get("lastReadDate") as String?;

    int streak = bookBox.get("readingStreak", defaultValue: 0) as int;
    int totalDays = bookBox.get("totalDaysRead", defaultValue: 0) as int;

    if (lastReadDate != today) {
      final lastDate = lastReadDate != null ? DateTime.tryParse(lastReadDate) : null;
      if (lastDate != null) {
        final lastRead = DateTime(lastDate.year, lastDate.month, lastDate.day);
        final todayDate = DateTime(now.year, now.month, now.day);
        final diff = todayDate.difference(lastRead).inDays;
        if (diff == 1) {
          streak++;
        } else if (diff > 1) {
          streak = 1;
        }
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final secondary = isDark ? kDarkSecondary : kLightSecondary;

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
              child: const FaIcon(FontAwesomeIcons.bookBible, size: 20),
            ),
            middle: Text("${book.title} - ${selectedChapter + 1}"),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.push(
                  context,
                  CupertinoPageRoute(builder: (_) => BookmarksScreen()),
                );
              },
              child: const FaIcon(FontAwesomeIcons.bookmark, size: 20),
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

                      final bool showTitle = verseText.title != null &&
                          verseText.title!.isNotEmpty &&
                          (index == 0 ||
                              verseText.title != chapter.verses[index - 1].title);

                      return GestureDetector(
                        onLongPress: () => _showVerseOptions(
                          context,
                          verseText.text,
                          verseReference,
                          book.title,
                          selectedChapter + 1,
                          verseText.verse,
                          isDark,
                        ),
                        onTap: () => _showVerseOptions(
                          context,
                          verseText.text,
                          verseReference,
                          book.title,
                          selectedChapter + 1,
                          verseText.verse,
                          isDark,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            border: isBookmarked
                                ? Border(
                                    left: BorderSide(
                                      color: fontSettings.bookmarkColor,
                                      width: 4,
                                    ),
                                  )
                                : null,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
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
                                      color: secondary,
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
                                            ? fontSettings.bookmarkColor
                                            : primary,
                                        fontSize: fontSettings.fontSize,
                                        fontFamily: fontSettings.getFontFamily(),
                                        height: 1.4,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      verseText.text,
                                      style: TextStyle(
                                        color: isBookmarked
                                            ? fontSettings.bookmarkColor
                                            : onSurface,
                                        fontSize: fontSettings.fontSize,
                                        fontFamily: fontSettings.getFontFamily(),
                                        height: 1.4,
                                        decoration: TextDecoration.none,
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
                // Chapter navigation bar
                Container(
                  height: 50,
                  color: surface,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: selectedChapter > 0
                            ? () => setState(() => selectedChapter--)
                            : null,
                        child: const Icon(CupertinoIcons.chevron_left),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: selectedChapter < book.chapters.length - 1
                            ? () => setState(() => selectedChapter++)
                            : null,
                        child: const Icon(CupertinoIcons.chevron_right),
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
    bool isDark,
  ) {
    final isBookmarked = _bookmarks.any((b) => b.verseReference == verseReference);
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        color: surface,
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verseReference,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primary,
                        fontSize: 16,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      verseText,
                      style: TextStyle(
                        color: onSurface,
                        fontSize: 16,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      color: surfaceVariant,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: '$verseText\n\n$verseReference'),
                        );
                        Navigator.pop(ctx);
                        Fluttertoast.showToast(msg: 'Verse copied to clipboard');
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.doc_on_doc, color: primary, size: 18),
                          const SizedBox(width: 6),
                          Text('Copy', style: TextStyle(color: primary, decoration: TextDecoration.none)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CupertinoButton.filled(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onPressed: () {
                        Share.share(
                          '$verseText\n\n$verseReference',
                          subject: 'Bible Verse: $verseReference',
                        );
                        Navigator.pop(ctx);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(CupertinoIcons.share, size: 18),
                          const SizedBox(width: 6),
                          const Text('Share', style: TextStyle(decoration: TextDecoration.none)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CupertinoButton(
                    color: isBookmarked ? primary : surfaceVariant,
                    padding: const EdgeInsets.all(12),
                    onPressed: () async {
                      await _toggleBookmark(verseText, verseReference, book, chapter, verse);
                      Navigator.pop(ctx);
                    },
                    child: Icon(
                      isBookmarked ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark,
                      color: isBookmarked ? (isDark ? kDarkOnPrimary : kLightOnPrimary) : primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
