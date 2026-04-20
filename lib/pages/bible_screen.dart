import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
    
    // Check if version changed from outside (e.g. from BibleManager)
    final provider = context.watch<BibleProvider>();
    final newVersion = provider.currentVersion?.file ?? "KJV";
    
    if (newVersion != currentVersionId && mounted) {
      currentVersionId = newVersion;
      // Reload state which will also check for 'lastBook_$currentVersionId' which we set to the first book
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
      // Clear the saved verse to prevent reloading on every resume
      await bookBox.delete("lastVerse");

      // Reload to the searched verse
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
      // Remove bookmark
      await _db.deleteBookmark(_bookmarks[existingIndex]);
    } else {
      // Add bookmark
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingIndex >= 0 ? 'Bookmark removed' : 'Verse bookmarked',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void loadBibleState() async {
    final bookBox = await Hive.openBox("settings");
    final savedVersion = bookBox.get("lastVersion") as String?;
    final savedVerse = bookBox.get("lastVerse") as String?;
    final savedBook = bookBox.get("lastBook") as String?;
    final savedChapter = bookBox.get("lastChapter") as int?;

    final provider = context.read<BibleProvider>();
    currentVersionId = savedVersion ?? provider.currentVersion?.file ?? "KJV";

    // Check if this is a search navigation (has lastBook and lastChapter from search)
    final isSearchNavigation = savedBook != null && savedChapter != null;

    // Use search book if available, otherwise try version-specific book
    final versionBookKey = "lastBook_$currentVersionId";
    String? lastReadBook = bookBox.get(versionBookKey) as String?;
    currentBookKey = isSearchNavigation ? savedBook : (lastReadBook ?? '');
    selectedChapter = isSearchNavigation ? savedChapter - 1 : 0;

    // Clear search values after reading them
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
          // Update the saved book to the actual loaded book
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
      final lastDate = lastReadDate != null
          ? DateTime.tryParse(lastReadDate)
          : null;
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

    return FutureBuilder<BibleBook>(
      future: bibleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        final book = snapshot.data!;
        
        if (book.chapters.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text("Bible")),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("No Bible downloaded."),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/manager'),
                    child: const Text("Go to Manager"),
                  ),
                ],
              ),
            ),
          );
        }
        
        final chapter = book.chapters[selectedChapter];

        return SafeArea(
          child: Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(kToolbarHeight),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: kToolbarHeight,
                child: AppBar(
                  title: Text("${book.title} - ${selectedChapter + 1}"),
                  leading: Row(
                    children: [
                      IconButton(
                        icon: FaIcon(FontAwesomeIcons.bookBible),
                        onPressed: () async {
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
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookmarksScreen(),
                          ),
                        );
                      },
                      icon: const FaIcon(FontAwesomeIcons.bookmark),
                    ),
                  ],
                ),
              ),
            ),
            body: ListView.builder(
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
                    (index == 0 || verseText.title != chapter.verses[index - 1].title);

                return GestureDetector(
                  onLongPress: () {
                    _showVerseOptions(
                      context,
                      verseText.text,
                      verseReference,
                      book.title,
                      selectedChapter + 1,
                      verseText.verse,
                    );
                  },
                  onTap: () {
                    _showVerseOptions(
                      context,
                      verseText.text,
                      verseReference,
                      book.title,
                      selectedChapter + 1,
                      verseText.verse,
                    );
                  },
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
                                color: Theme.of(context).colorScheme.secondary,
                                fontSize: fontSettings.fontSize * 0.9,
                                fontFamily: fontSettings.getFontFamily(),
                                height: 1.4,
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
                                      : Theme.of(context).colorScheme.primary,
                                  fontSize: fontSettings.fontSize,
                                  fontFamily: fontSettings.getFontFamily(),
                                  height: 1.4,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                verseText.text,
                                style: TextStyle(
                                  color: isBookmarked
                                      ? fontSettings.bookmarkColor
                                      : null,
                                  fontSize: fontSettings.fontSize,
                                  fontFamily: fontSettings.getFontFamily(),
                                  height: 1.4,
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
            bottomNavigationBar: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: kBottomNavigationBarHeight,
              padding: EdgeInsetsDirectional.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.navigate_before),
                    onPressed: selectedChapter > 0
                        ? () => setState(() => selectedChapter--)
                        : null,
                  ),

                  IconButton(
                    icon: const Icon(Icons.navigate_next),
                    onPressed: selectedChapter < book.chapters.length - 1
                        ? () => setState(() => selectedChapter++)
                        : null,
                  ),
                ],
              ),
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

    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verseReference,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      verseText,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: '$verseText\n\n$verseReference'),
                        );
                        Navigator.pop(ctx);
                        Fluttertoast.showToast(
                          msg: 'Verse copied to clipboard',
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Share.share(
                          '$verseText\n\n$verseReference',
                          subject: 'Bible Verse: $verseReference',
                        );
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    onPressed: () async {
                      await _toggleBookmark(
                        verseText,
                        verseReference,
                        book,
                        chapter,
                        verse,
                      );
                      Navigator.pop(ctx);
                    },
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: isBookmarked
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                      foregroundColor: isBookmarked
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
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
