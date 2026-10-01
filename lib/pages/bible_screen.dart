import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/cross_reference.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/repositories/cross_reference_repository.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/book_names.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_top_bar.dart';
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

  bool _splitMode = false;
  bool _isVertical = false;
  String _versionB = '';
  Future<BibleBook>? _futureB;
  double _flexA = 1;
  double _flexB = 1;

  final ScrollController _scrollController = ScrollController();
  final ScrollController _splitScrollA = ScrollController();
  final ScrollController _splitScrollB = ScrollController();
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

  List<GlobalKey> _verseKeys = [];

  final Map<int, int> _verseRefCounts = {};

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
      final bookId = pending['bookId'] as int?;
      final bookName = pending['book'] as String?;
      final chapter = pending['chapter'] as int;
      final verse = pending['verse'] as String?;

      if (bookId != null) {
        _navigateToVerse(bookId, chapter, verse);
      } else if (bookName != null) {
        getBookId(bookName, currentVersionId).then((resolvedId) {
          if (mounted) {
            _navigateToVerse(resolvedId ?? 0, chapter, verse);
          }
        });
      }
    }
    final newVersion = provider.currentVersion?.file ?? "KJV";
    if (newVersion != currentVersionId && mounted) {
      currentVersionId = newVersion;
      if (_initialized) {
        _reloadForNewVersion();
      } else {
        loadBibleState();
      }
    }
  }

  Future<void> _reloadForNewVersion() async {
    final bookBox = await Hive.openBox("settings");
    final versionBookKey = "lastBook_$currentVersionId";
    final stored = bookBox.get(versionBookKey);
    int bookKey;
    if (stored is int) {
      bookKey = stored;
    } else if (stored is String && stored.isNotEmpty) {
      bookKey = await getBookId(stored, currentVersionId) ?? currentBookKey;
    } else {
      bookKey = currentBookKey;
    }
    if (mounted) {
      _setBibleState(
        bookKey: bookKey,
        chapter: 0,
        versionId: currentVersionId,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkForSearchVerse();
  }

  Future<void> _navigateToVerse(int bookId, int chapter, String? verse) async {
    if (!mounted) return;
    _verseKeys = [];
    setState(() {
      currentBookKey = bookId;
      selectedChapter = chapter - 1;
      bibleFuture = loadBibleBook(bookId, currentVersionId).then((book) {
        _loadRefCounts(bookId, selectedChapter + 1);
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
    // Keep the provider in sync with what we're actually displaying
    if (provider.currentVersion?.file != currentVersionId) {
      final match = provider.versions.where(
        (v) => v.file == currentVersionId,
      ).firstOrNull;
      if (match != null) {
        provider.setCurrentVersion(match);
      }
    }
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
      _verseKeys = [];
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
          _loadRefCounts(currentBookKey, selectedChapter + 1);
          bookBox.put(versionBookKey, currentBookKey);
          if (book.title.isNotEmpty) {
            _saveRecentVerse(book.title, selectedChapter + 1, currentVersionId);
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
    final first = verseNum.split(RegExp(r'[,:-]'))[0].trim();
    final zeroBased = (int.tryParse(first) ?? 1) - 1;
    if (zeroBased < 0) return;

    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;

    final targetKey =
        zeroBased < _verseKeys.length ? _verseKeys[zeroBased] : null;

    if (targetKey?.currentContext != null) {
      Scrollable.ensureVisible(
        targetKey!.currentContext!,
        alignment: 0.0,
        duration: Duration.zero,
      );
    } else if (_verseKeys.isNotEmpty && _scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final estimate = (maxScroll / _verseKeys.length) * zeroBased;
      _scrollController.jumpTo(estimate.clamp(0, maxScroll));

      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;

      final retryKey =
          zeroBased < _verseKeys.length ? _verseKeys[zeroBased] : null;
      if (retryKey?.currentContext != null) {
        Scrollable.ensureVisible(
          retryKey!.currentContext!,
          alignment: 0.0,
          duration: Duration.zero,
        );
      }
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

  void _openStrongDetail(String strongsId) {
    Navigator.pushNamed(
      context,
      AppRoutes.strongDetail,
      arguments: {'strongsId': strongsId},
    );
  }

  Future<int> _resolveBookId(int bookId) async {
    if (bookId > 0) return bookId;
    final books = await getBooksList(currentVersionId);
    for (final entry in books.entries) {
      final id = entry.value['id'] as int?;
      if (id != null && id > 0) return id;
    }
    return 1;
  }

  Future<void> _loadRefCounts(int bookId, int chapter) async {
    final resolvedId = await _resolveBookId(bookId);
    if (mounted && resolvedId != bookId) setState(() => currentBookKey = resolvedId);
    final repo = CrossReferenceRepository();
    try {
      final counts = await repo.getCountsForChapter(resolvedId, chapter);
      if (mounted) {
        setState(() {
          _verseRefCounts
            ..clear()
            ..addAll(counts);
        });
      }
    } catch (e) {
      debugPrint('Cross-reference load failed: $e');
    }
  }

  Future<Map<String, String>> _resolveBookNames(List<ParsedReference> targets) async {
    final books = await getBooksList(currentVersionId);
    final idToName = <String, String>{};
    for (final entry in books.entries) {
      final id = entry.value['id'];
      if (id != null) idToName[id.toString()] = entry.key;
    }
    final result = <String, String>{};
    for (final ref in targets) {
      result[ref.bookId.toString()] =
          idToName[ref.bookId.toString()] ?? getBookName(ref.bookId);
    }
    return result;
  }

  void _showRefBottomSheet(
    int index,
    String verseNum,
    String verseReference,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    final repo = CrossReferenceRepository();
    final refFuture = repo.getForVerse(
      currentBookKey,
      selectedChapter + 1,
      int.parse(verseNum.split(RegExp(r'[^0-9]')).first),
      versionId: currentVersionId,
    );

    AppBottomSheet.show(
      context,
      title: verseReference,
      maxHeight: MediaQuery.of(context).size.height * 0.7,
      child: FutureBuilder<CrossReference?>(
        future: refFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Could not load references',
                  style: TextStyle(
                    color: secondaryLabel,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            );
          }
          final targets = snapshot.data?.targets ?? [];
          if (targets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No cross references found',
                  style: TextStyle(
                    color: secondaryLabel,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            );
          }
          return FutureBuilder<Map<String, String>>(
            future: _resolveBookNames(targets),
            builder: (context, namesSnapshot) {
              final bookNames = namesSnapshot.data ?? {};
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: targets.length,
                itemBuilder: (context, i) {
                  final ref = targets[i];
                  final name = bookNames[ref.bookId.toString()] ??
                      getBookName(ref.bookId);
                  final display = ref.verseEnd != null
                      ? '$name ${ref.chapter}:${ref.verse}-${ref.verseEnd}'
                      : '$name ${ref.chapter}:${ref.verse}';
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      context.read<BibleProvider>().triggerNavigation(
                        ref.bookId,
                        ref.chapter,
                        '${ref.verse}',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.link,
                            size: 16,
                            color: primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  display,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: label,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                if (ref.text != null && ref.text!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    ref.text!,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: secondaryLabel,
                                      height: 1.4,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  TextSpan _buildVerseSpan(
    String text,
    Color baseColor,
    Color strongColor,
    double fontSize,
    String? fontFamily, {
    int refCount = 0,
    VoidCallback? onRefTap,
  }) {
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
      final strongsId = match.group(1)!;
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.top,
          child: GestureDetector(
            onTap: () => _openStrongDetail(strongsId),
            child: Transform.translate(
              offset: const Offset(1, -3),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: strongColor.withValues(alpha: 0.4),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Text(
                  strongsId,
                  style: TextStyle(
                    color: strongColor,
                    fontSize: fontSize * 0.6,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                ),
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
    if (refCount > 0) {
      spans.add(
        TextSpan(
          text: '  ref:$refCount',
          style: TextStyle(
            color: baseColor,
            fontSize: fontSize * 0.7,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
          ),
          recognizer: (onRefTap != null)
              ? (TapGestureRecognizer()..onTap = onRefTap)
              : null,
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
    _splitScrollA.dispose();
    _splitScrollB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final readingMode = Provider.of<ReadingModeProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final isReadingMode = readingMode.isReadingMode;

    return FutureBuilder<BibleBook>(
      future: bibleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(decoration: TextDecoration.none),
              ),
            ),
          );
        }

        final book = snapshot.data!;
        if (book.chapters.isEmpty) {
          return Scaffold(
            appBar: const AppTopBar(titleText: "Bible"),
            body: SafeArea(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "No Bible downloaded.",
                      style: TextStyle(
                        color: label,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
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

        final clampedChapter = book.chapters.isEmpty
            ? 0
            : selectedChapter.clamp(0, book.chapters.length - 1);
        final chapter = book.chapters.isNotEmpty
            ? book.chapters[clampedChapter]
            : null;
        if (chapter == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final effectiveFontSize = isReadingMode
            ? (fontSettings.fontSize * 1.15).clamp(
                FontSettingsProvider.minFontSize,
                FontSettingsProvider.maxFontSize,
              )
            : fontSettings.fontSize;

        return Scaffold(
          backgroundColor: context.appThemeColors.background,
          appBar: AppTopBar(
            titleText: "${book.title}  ·  ${clampedChapter + 1}",
            actions: isReadingMode
                ? [
                    IconButton(
                      icon: Icon(
                        Icons.auto_stories,
                        color: primary,
                      ),
                      tooltip: "Exit Reading Mode",
                      onPressed: () => readingMode.toggleReadingMode(),
                    ),
                  ]
                : _splitMode
                    ? [
                        IconButton(
                          icon: Icon(
                            _isVertical
                                ? Icons.view_column_rounded
                                : Icons.view_agenda_rounded,
                            color: primary,
                          ),
                          tooltip: _isVertical
                              ? "Side-by-side view"
                              : "Stacked view",
                          onPressed: () =>
                              setState(() => _isVertical = !_isVertical),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: primary,
                          ),
                          tooltip: "Close Split View",
                          onPressed: _toggleSplitMode,
                        ),
                      ]
                    : [
                        IconButton(
                          icon: Icon(
                            Icons.vertical_split_rounded,
                            color: primary,
                          ),
                          tooltip: "Split Mode",
                          onPressed: _toggleSplitMode,
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.bookmark_outline_rounded,
                            color: primary,
                          ),
                          tooltip: "Bookmarks",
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
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.chrome_reader_mode_outlined,
                            color: primary,
                          ),
                          tooltip: "Reading Mode",
                          onPressed: () => readingMode.toggleReadingMode(),
                        ),
                      ],
          ),
          body: SafeArea(
            child: _splitMode
                ? _buildSplitLayout(book, chapter, primary, label, secondaryLabel, effectiveFontSize, fontSettings.getFontFamily() ?? '')
                : Column(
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
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                              horizontal: AppSpacing.sm,
                            ),
                            itemCount: chapter.verses.length + 1,
                            itemBuilder: (context, index) {
                              if (index == chapter.verses.length) {
                                return _buildCreditFooter(
                                  context,
                                  fontSettings,
                                );
                              }
                              final verseText = chapter.verses[index];
                              if (_verseKeys.length != chapter.verses.length) {
                                _verseKeys = List.generate(
                                  chapter.verses.length,
                                  (_) => GlobalKey(),
                                );
                              }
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
                                            : primary,
                                      )
                                      .firstOrNull ??
                                  primary;
                              final showTitle =
                                  verseText.title != null &&
                                  verseText.title!.isNotEmpty &&
                                  (index == 0 ||
                                      verseText.title !=
                                          chapter.verses[index - 1].title);

                              final isSelected =
                                  _multiSelectMode &&
                                  _selectedIndices.contains(index);

                              final verseNum = int.tryParse(
                                    verseText.verse.split(
                                      RegExp(r'[^0-9]'),
                                    ).first,
                                  ) ??
                                  0;
                              final refCount = _verseRefCounts[verseNum] ?? 0;

                              return GestureDetector(
                                key: _verseKeys[index],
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
                                        ? Theme.of(context)
                                              .colorScheme
                                              .primaryContainer
                                              .withValues(alpha: 0.35)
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
                                                Theme.of(context)
                                                    .colorScheme
                                                    .tertiary,
                                                effectiveFontSize,
                                                fontSettings.getFontFamily(),
                                                refCount: refCount,
                                                onRefTap: () =>
                                                    _showRefBottomSheet(
                                                  index,
                                                  verseText.verse,
                                                  verseReference,
                                                  primary,
                                                  label,
                                                  secondaryLabel,
                                                ),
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
                                            Icons.check_circle,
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
                      if (!isReadingMode || _multiSelectMode)
                        _buildBottomBar(book, chapter),
                    ],
                  ),
          ),
        );
      },
    );
  }

  void _showRecentModal() {
    final primary = Theme.of(context).colorScheme.primary;
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final label = colors.textPrimary;
    final secondaryLabel = colors.textSecondary;

    AppBottomSheet.show(
      context,
      title: 'Recent',
      maxHeight: 320,
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _recentVerses.length,
        itemBuilder: (_, i) {
          final r = _recentVerses[i];
          final bookName = r['book'] as String;
          final chap = r['chapter'] as int;
          final vId = r['versionId'] as String;
          return InkWell(
            onTap: () async {
              Navigator.pop(context);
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
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: context.appThemeColors.divider,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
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
                    Icons.chevron_right,
                    size: AppIconSize.small,
                    color: secondaryLabel,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSplitLayout(
    BibleBook book,
    BibleChapter chapter,
    Color primary,
    Color label,
    Color secondaryLabel,
    double effectiveFontSize,
    String fontFamily,
  ) {
    return Column(
      children: [
        Expanded(
          child: _isVertical
              ? Column(
                  children: [
                    Expanded(
                      flex: (_flexA * 1000).toInt(),
                      child: _buildSplitPane(
                        true,
                        book,
                        primary,
                        label,
                        secondaryLabel,
                        effectiveFontSize,
                        fontFamily,
                        scrollController: _splitScrollA,
                      ),
                    ),
                    _buildSplitDivider(true),
                    Expanded(
                      flex: (_flexB * 1000).toInt(),
                      child: _buildSplitPane(
                        false,
                        book,
                        primary,
                        label,
                        secondaryLabel,
                        effectiveFontSize,
                        fontFamily,
                        scrollController: _splitScrollB,
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      flex: (_flexA * 1000).toInt(),
                      child: _buildSplitPane(
                        true,
                        book,
                        primary,
                        label,
                        secondaryLabel,
                        effectiveFontSize,
                        fontFamily,
                        scrollController: _splitScrollA,
                      ),
                    ),
                    _buildSplitDivider(false),
                    Expanded(
                      flex: (_flexB * 1000).toInt(),
                      child: _buildSplitPane(
                        false,
                        book,
                        primary,
                        label,
                        secondaryLabel,
                        effectiveFontSize,
                        fontFamily,
                        scrollController: _splitScrollB,
                      ),
                    ),
                  ],
                ),
        ),
        _buildBottomBar(book, chapter),
      ],
    );
  }

  Widget _buildSplitDivider(bool vertical) {
    final colorScheme = Theme.of(context).colorScheme;

    if (vertical) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragUpdate: (d) {
          setState(() {
            _flexA += d.delta.dy * 0.01;
            _flexB -= d.delta.dy * 0.01;
            _flexA = _flexA.clamp(0.3, 3);
            _flexB = _flexB.clamp(0.3, 3);
          });
        },
        child: Container(
          height: 16,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            border: Border.symmetric(
              horizontal: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (d) {
        setState(() {
          _flexA += d.delta.dx * 0.01;
          _flexB -= d.delta.dx * 0.01;
          _flexA = _flexA.clamp(0.3, 3);
          _flexB = _flexB.clamp(0.3, 3);
        });
      },
      child: Container(
        width: 16,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          border: Border.symmetric(
            vertical: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
        ),
        child: Center(
          child: Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplitPane(
    bool isA,
    BibleBook currentBook,
    Color primary,
    Color label,
    Color secondaryLabel,
    double effectiveFontSize,
    String fontFamily, {
    ScrollController? scrollController,
  }) {
    final future = isA ? bibleFuture : _futureB;
    final version = isA ? currentVersionId : _versionB;
    final versionLabel = version.replaceAll('.sqlite', '').toUpperCase();
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            border: Border(
              bottom: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${currentBook.title} ${selectedChapter + 1}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: label,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ActionChip(
                label: Text(
                  versionLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                avatar: Icon(
                  Icons.menu_book_rounded,
                  size: 14,
                  color: colorScheme.primary,
                ),
                backgroundColor: colorScheme.surfaceContainerHigh,
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  width: 0.5,
                ),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onPressed: () => _pickVersion(isA),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<BibleBook>(
            future: future,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final book = snap.data;
              if (book == null || book.chapters.isEmpty) {
                return const SizedBox.shrink();
              }
              final chap = book.chapters[
                  selectedChapter.clamp(0, book.chapters.length - 1)];
              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.lg,
                ),
                itemCount: chap.verses.length,
                itemBuilder: (_, i) {
                  final v = chap.verses[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            v.verse,
                            style: TextStyle(
                              fontSize: effectiveFontSize * 0.75,
                              fontWeight: AppFontWeight.bold,
                              color: primary,
                              fontFamily:
                                  fontFamily.isNotEmpty ? fontFamily : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                            style: TextStyle(
                              fontSize: effectiveFontSize,
                              color: label,
                              height: 1.5,
                              fontFamily:
                                  fontFamily.isNotEmpty ? fontFamily : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BibleBook book, BibleChapter chapter) {
    if (_multiSelectMode) {
      return _buildSelectionBar(book, chapter);
    }
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: _isVisible
          ? _buildNavBar(book, chapter)
          : const SizedBox.shrink(),
    );
  }

  Widget _buildNavBar(BibleBook book, BibleChapter chapter) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canPrev = selectedChapter > 0;
    final canNext = selectedChapter < book.chapters.length - 1;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                tooltip: 'Recent Chapters',
                onPressed: _recentVerses.isNotEmpty ? () => _showRecentModal() : null,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Previous Chapter',
                onPressed: canPrev
                    ? () => _setBibleState(
                          bookKey: currentBookKey,
                          chapter: selectedChapter - 1,
                          versionId: currentVersionId,
                        )
                    : null,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 8),
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.surfaceContainerHigh,
                      foregroundColor: colorScheme.onSurface,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.fullBr,
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                    ),
                    onPressed: () async {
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '${book.title}  ·  ${selectedChapter + 1} / ${book.chapters.length}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Next Chapter',
                onPressed: canNext
                    ? () => _setBibleState(
                          bookKey: currentBookKey,
                          chapter: selectedChapter + 1,
                          versionId: currentVersionId,
                        )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreditFooter(BuildContext context, FontSettingsProvider fontSettings) {
    final version = context.watch<BibleProvider>().currentVersion;
    if (version == null) return const SizedBox.shrink();

    final attr = version.shortAttribution;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final divider = context.appThemeColors.divider;
    final fontSize = fontSettings.fontSize;

    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.xl,
        bottom: AppSpacing.xl,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
      ),
      child: Column(
        children: [
          Container(
            height: 1,
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            color: divider.withValues(alpha: 0.3),
          ),
          Text(
            version.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize * 0.75,
              fontWeight: AppFontWeight.semibold,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          if (attr.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                attr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize * 0.7,
                  color: secondaryLabel.withValues(alpha: 0.7),
                  decoration: TextDecoration.none,
                ),
              ),
            ),
        ],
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

    return VerseSelectionBar(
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

  void _toggleSplitMode() {
    if (_splitMode) {
      _splitScrollA.removeListener(_syncSplitScrollA);
      setState(() => _splitMode = false);
    } else {
      _enterSplitMode();
    }
  }

  void _enterSplitMode() {
    final provider = context.read<BibleProvider>();
    final b = provider.getDefaultSplitB();
    _splitScrollA.addListener(_syncSplitScrollA);
    setState(() {
      _splitMode = true;
      _versionB = b.file;
      _futureB = loadBibleBook(currentBookKey, _versionB);
    });
  }

  void _syncSplitScrollA() {
    if (!_splitScrollB.hasClients) return;
    final maxA = _splitScrollA.position.maxScrollExtent;
    final maxB = _splitScrollB.position.maxScrollExtent;
    if (maxA > 0 && maxB > 0) {
      _splitScrollB.jumpTo((_splitScrollA.offset / maxA) * maxB);
    }
  }

  void _pickVersion(bool isA) {
    final provider = context.read<BibleProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final label = colors.textPrimary;
    final secondaryLabel = colors.textSecondary;

    AppBottomSheet.show(
      context,
      title: 'Select Version',
      maxHeight: 300,
      child: ListView(
        shrinkWrap: true,
        children: provider.versions.map((v) {
          final current = isA ? currentVersionId : _versionB;
          final isSelected = v.file == current;
          return InkWell(
            onTap: () {
              Navigator.pop(context);
              setState(() {
                if (isA) {
                  currentVersionId = v.file;
                  bibleFuture = loadBibleBook(currentBookKey, currentVersionId);
                } else {
                  _versionB = v.file;
                  _futureB = loadBibleBook(currentBookKey, _versionB);
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md + 2,
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: isSelected ? primary : secondaryLabel,
                    size: AppIconSize.medium,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    v.name,
                    style: TextStyle(
                      fontSize: AppFontSize.body + 1,
                      color: label,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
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
      _selectedIndices.clear();
    });

    bibleFuture = loadBibleBook(bookKey, versionId).then((b) {
      _loadRefCounts(bookKey, chapter + 1);
      if (b.title.isNotEmpty) {
        _saveRecentVerse(b.title, chapter + 1, versionId);
      }
      return b;
    });

    if (_splitMode) {
      _futureB = loadBibleBook(bookKey, _versionB);
    }

    if (persist) {
      saveBibleState(bookKey, chapter + 1, versionId);
    }
  }

}
