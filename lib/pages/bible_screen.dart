import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/app_routes.dart';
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
  final Set<int> _selectedIndices = {};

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
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.manager),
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
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        _buildSliverHeader(book, primary, secondaryLabel, surface, label),
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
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
                            childCount: chapter.verses.length,
                          ),
                        ),
                      ],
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

  Widget _buildSliverHeader(BibleBook book, Color primary, Color secondaryLabel, Color surface, Color label) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _BibleHeaderDelegate(
        minHeight: 44,
        maxHeight: 100,
        book: book,
        chapter: selectedChapter + 1,
        primary: primary,
        surface: surface,
        label: label,
        secondaryLabel: secondaryLabel,
        onBookTap: () async {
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
        onSplitTap: () => Navigator.pushNamed(context, AppRoutes.split, arguments: {
          'bookId': currentBookKey,
          'chapter': selectedChapter + 1,
        }),
        onBookmarkTap: () async {
          final result = await Navigator.pushNamed(
            context,
            AppRoutes.bookmarks,
          );
          if (result is Map && result['navigateToVerse'] == true) {
            _checkForSearchVerse();
          }
        },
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
                    AppRoutes.books,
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
    final sortedIndices = _selectedIndices.toList()..sort();
    final count = sortedIndices.length;
    final selectedVerses = sortedIndices.map((i) => chapter.verses[i]).toList();
    final combinedText = selectedVerses.map((v) => _cleanVerseText(v.text)).join(' ');
    final firstRef = '${book.title} ${selectedChapter + 1}:${selectedVerses.first.verse}';
    final lastRef = '${book.title} ${selectedChapter + 1}:${selectedVerses.last.verse}';
    final ref = firstRef == lastRef ? firstRef : '$firstRef-${selectedVerses.last.verse}';
    final firstVerse = selectedVerses.first.verse;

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

    return Container(
      height: 100,
      color: surface,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: Column(
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.selection_pin_in_out, size: 14, color: primary),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primary,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: colors.map((c) {
                      final argb = c.toARGB32();
                      return GestureDetector(
                        onTap: () {
                          for (final v in selectedVerses) {
                            final vRef = '${book.title} ${selectedChapter + 1}:${v.verse}';
                            _toggleBookmark(
                              _cleanVerseText(v.text), vRef, book.title,
                              selectedChapter + 1, v.verse,
                              selectedColor: argb,
                            );
                          }
                          _loadBookmarks();
                          _showToast('Verses bookmarked');
                        },
                        child: Container(
                          width: 22,
                          height: 22,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              GestureDetector(
                onTap: _exitMultiSelect,
                child: Icon(CupertinoIcons.xmark, size: 18, color: CupertinoColors.inactiveGray),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _barBtn(CupertinoIcons.doc_on_doc, 'Copy', primary, () {
                Clipboard.setData(ClipboardData(text: '$combinedText\n\n$ref'));
                _showToast('Verses copied');
                _exitMultiSelect();
              }),
              _barBtn(CupertinoIcons.share, 'Share', primary, () {
                SharePlus.instance.share(
                  ShareParams(text: '$combinedText\n\n$ref', title: 'Bible: $ref'),
                );
                _exitMultiSelect();
              }),
              _barBtn(CupertinoIcons.bookmark, 'Bookmark', primary, () async {
                for (final v in selectedVerses) {
                  final vRef = '${book.title} ${selectedChapter + 1}:${v.verse}';
                  await _toggleBookmark(
                    _cleanVerseText(v.text), vRef, book.title,
                    selectedChapter + 1, v.verse,
                  );
                }
                await _loadBookmarks();
                _exitMultiSelect();
              }),
              _barBtn(CupertinoIcons.doc_text, 'Note', primary, () {
                _exitMultiSelect();
                _addToNote(
                  combinedText, ref, book.title,
                  selectedChapter + 1, firstVerse,
                );
              }),
              _barBtn(CupertinoIcons.arrow_right_arrow_left, 'Compare', primary, () {
                _exitMultiSelect();
                Navigator.pushNamed(
                  context,
                  AppRoutes.verseComparison,
                  arguments: {
                    'bookName': book.title,
                    'bookId': currentBookKey,
                    'chapter': selectedChapter + 1,
                    'verseNumber': firstVerse,
                  },
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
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
        if (entry.book == book && entry.chapter == chapter &&
            entry.status == EntryStatus.pending) {
          provider.markEntryCompleted(entry.planId, book, chapter);
        }
      }
    } catch (_) {}
  }

}

class _BibleHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final BibleBook book;
  final int chapter;
  final Color primary;
  final Color surface;
  final Color label;
  final Color secondaryLabel;
  final VoidCallback onBookTap;
  final VoidCallback onSplitTap;
  final VoidCallback onBookmarkTap;

  _BibleHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.book,
    required this.chapter,
    required this.primary,
    required this.surface,
    required this.label,
    required this.secondaryLabel,
    required this.onBookTap,
    required this.onSplitTap,
    required this.onBookmarkTap,
  });

  @override
  double get minExtent => minHeight;
  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final progress = (shrinkOffset / (maxHeight - minHeight)).clamp(0.0, 1.0);
    final showExpanded = progress < 0.5;

    return Container(
      color: surface,
      child: Column(
        children: [
          SizedBox(
            height: minHeight,
            child: Row(
              children: [
                CupertinoButton(
                  padding: const EdgeInsets.only(left: 8),
                  onPressed: onBookTap,
                  child: Icon(CupertinoIcons.book, size: 22, color: primary),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: onBookTap,
                    child: showExpanded
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                book.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Chapter $chapter',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            '$book.title $chapter',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: onSplitTap,
                  child: const Icon(CupertinoIcons.doc_on_doc, size: 20),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: onBookmarkTap,
                  child: const Icon(CupertinoIcons.bookmark, size: 22),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          Container(height: 0.5, color: CupertinoColors.separator),
          if (showExpanded)
            Container(
              height: maxHeight - minHeight,
              alignment: Alignment.center,
              child: Text(
                book.title,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_BibleHeaderDelegate oldDelegate) {
    return book.title != oldDelegate.book.title ||
        chapter != oldDelegate.chapter ||
        primary != oldDelegate.primary;
  }
}
