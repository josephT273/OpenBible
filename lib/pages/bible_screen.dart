import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/models/cross_reference.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/models/walkthrough_step.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/services/walkthrough_service.dart';
import 'package:openbible/repositories/cross_reference_repository.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/bible_versions.dart';
import 'package:openbible/utils/book_names.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:openbible/widgets/verse_selection_bar.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => BibleScreenState();
}

class BibleScreenState extends State<BibleScreen> with WidgetsBindingObserver {
  late Future<BibleBook> bibleFuture;
  int currentBookKey = 0;
  String currentVersionId = "KJV";
  int selectedChapter = 0;
  bool _initialized = false;

  bool _splitMode = false;
  bool _isVertical = false;
  String _versionB = '';
  Future<BibleBook>? _futureB;
  double _splitRatio = 0.5;

  final ScrollController _scrollController = ScrollController();
  final ScrollController _splitScrollA = ScrollController();
  final ScrollController _splitScrollB = ScrollController();
  bool _isVisible = true;
  List<VerseBookmark> _bookmarks = [];

  // Recent verses: list of {book, chapter, versionId}
  List<Map<String, dynamic>> _recentVerses = [];

  // Multi-verse selection state
  bool _multiSelectMode = false;
  final Set<int> _selectedIndices = {};

  double _pinchStartSize = 16.0;

  int? _highlightedVerseIndex;

  List<GlobalKey> _verseKeys = [];

  final Map<int, int> _verseRefCounts = {};

  final GlobalKey _titleSelectorKey = GlobalKey();
  final GlobalKey _splitToggleKey = GlobalKey();
  final GlobalKey _readingModeKey = GlobalKey();
  final GlobalKey _firstVerseKey = GlobalKey();
  final GlobalKey _navBarKey = GlobalKey();

  Future<void> _triggerWalkthroughIfFirstTime() async {
    if (!mounted) return;
    final homeState = HomePageState.of(context);
    if (homeState != null && homeState.currentIndex != 1) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    await WalkthroughService.showIfFirstTime(
      context,
      featureId: WalkthroughService.tourBible,
      steps: _buildBibleWalkthroughSteps(),
      initialDelay: const Duration(milliseconds: 700),
    );
  }

  /// Triggers or replays the Bible reader feature walkthrough.
  Future<void> startTour({bool force = true}) async {
    if (!mounted) return;
    if (force) {
      await WalkthroughService.reset(WalkthroughService.tourBible);
      await WalkthroughService.show(
        context,
        featureId: WalkthroughService.tourBible,
        steps: _buildBibleWalkthroughSteps(),
      );
    } else {
      await _triggerWalkthroughIfFirstTime();
    }
  }

  List<WalkthroughStep> _buildBibleWalkthroughSteps() {
    return [
      WalkthroughStep(
        targetKey: _titleSelectorKey,
        title: 'Book & Chapter Selector',
        description:
            'Tap here to choose any book from the Old or New Testament, switch chapters, and see the chapter count.',
        icon: Icons.menu_book_rounded,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 14,
      ),
      WalkthroughStep(
        targetKey: _splitToggleKey,
        title: 'Split-Screen Comparison',
        description:
            'Compare two translations side-by-side or stacked. Smoothly drag the divider to resize panes with precision.',
        icon: Icons.vertical_split_rounded,
        shape: WalkthroughShape.circle,
      ),
      WalkthroughStep(
        targetKey: _readingModeKey,
        title: 'Distraction-Free Reading',
        description:
            'Toggle reading mode to hide navigation distractions and keep the screen awake for deep study.',
        icon: Icons.chrome_reader_mode_outlined,
        shape: WalkthroughShape.circle,
      ),
      WalkthroughStep(
        targetKey: _firstVerseKey,
        title: 'Verses & Study Tools',
        description:
            'Tap any verse to bookmark, highlight, or add notes. Tap reference badges to read connected scriptures right away.',
        icon: Icons.auto_stories_outlined,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 14,
      ),
      WalkthroughStep(
        targetKey: _navBarKey,
        title: 'Chapter Navigation',
        description:
            'Move back and forth between chapters seamlessly, or tap the chapter badge for quick selection.',
        icon: Icons.navigation_rounded,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 16,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    final bookmarkProvider = context.watch<VerseBookmarkProvider>();
    _bookmarks = bookmarkProvider.bookmarks;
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
    // Retain currently viewed book and chapter when switching Bible versions
    final bookKey = currentBookKey;
    final chapterIndex = selectedChapter >= 0 ? selectedChapter : 0;

    final settings = SettingsService.instance;
    await settings.put("lastVersion", currentVersionId);
    await settings.put("lastBook", bookKey);
    await settings.put("lastChapter", chapterIndex + 1);
    await settings.put("lastBook_$currentVersionId", bookKey);
    await settings.put("lastChapter_$currentVersionId", chapterIndex + 1);

    if (mounted) {
      _setBibleState(
        bookKey: bookKey,
        chapter: chapterIndex,
        versionId: currentVersionId,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Preserved in memory while app is active
  }

  Future<void> _navigateToVerse(int bookId, int chapter, String? verse) async {
    if (!mounted) return;
    _verseKeys = [];
    final targetChapter = (chapter > 0) ? chapter - 1 : 0;
    setState(() {
      currentBookKey = bookId;
      selectedChapter = targetChapter;
      bibleFuture = loadBibleBook(bookId, currentVersionId).then((book) {
        if (book.chapters.isNotEmpty) {
          final maxChap = book.chapters.length - 1;
          if (selectedChapter > maxChap) {
            selectedChapter = maxChap;
          }
        }
        _loadRefCounts(bookId, selectedChapter + 1);
        if (book.title.isNotEmpty) {
          _saveRecentVerse(book.title, selectedChapter + 1, currentVersionId);
        }
        _updateReadingStreak(book.title, selectedChapter + 1);
        if (verse != null && verse.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _flashVerse(verse);
          });
        }
        return book;
      });
    });
    saveBibleState(bookId, targetChapter + 1, currentVersionId, verse: verse);
  }

  Future<void> _checkForSearchVerse() async {
    final settings = SettingsService.instance;
    final savedBook = settings.get("lastBook");
    final savedChapter = settings.getInt("lastChapter");
    final savedVerse = settings.getString("lastVerse");
    if (savedBook != null && savedChapter > 0 && mounted) {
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
    final bookmarkProvider = Provider.of<VerseBookmarkProvider>(
      context,
      listen: false,
    );
    if (!bookmarkProvider.isInitialized) {
      await bookmarkProvider.initialize();
    }
    if (mounted) {
      setState(() => _bookmarks = List.of(bookmarkProvider.bookmarks));
    }
  }

  Future<void> _loadRecentVerses() async {
    final raw = SettingsService.instance.get("recentVerses");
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
    final entry = {'book': book, 'chapter': chapter, 'versionId': versionId};
    if (mounted) {
      context.read<BibleProvider>().setCurrentBook(currentBookKey, book);
    }
    _recentVerses.removeWhere(
      (e) =>
          e['book'] == book &&
          e['chapter'] == chapter &&
          e['versionId'] == versionId,
    );
    _recentVerses.insert(0, entry);
    if (_recentVerses.length > 10) _recentVerses = _recentVerses.sublist(0, 10);
    await SettingsService.instance.put("recentVerses", _recentVerses);
    if (mounted) setState(() {});
  }

  void loadBibleState() async {
    if (_initialized) return;
    final savedVersion = SettingsService.instance.getString("lastVersion");
    final provider = context.read<BibleProvider>();
    currentVersionId = savedVersion ?? provider.currentVersion?.file ?? "KJV";
    // Keep the provider in sync with what we're actually displaying
    if (provider.currentVersion?.file != currentVersionId) {
      final match = provider.versions
          .where((v) => v.file == currentVersionId)
          .firstOrNull;
      if (match != null) {
        provider.setCurrentVersion(match);
      }
    }

    // Resolve stored book value to int ID
    Future<int> resolveStoredBook(dynamic val) async {
      if (val is int) return val;
      if (val is String && val.isNotEmpty) {
        final resolved = await getBookId(val, currentVersionId);
        return resolved ?? 0;
      }
      return 0;
    }

    final settings = SettingsService.instance;
    final rawBook =
        settings.get("lastBook_$currentVersionId") ?? settings.get("lastBook");
    final rawChapter =
        settings.get("lastChapter_$currentVersionId") ?? settings.get("lastChapter");
    final savedVerse =
        settings.getString("lastVerse_$currentVersionId") ??
        settings.getString("lastVerse");

    currentBookKey = await resolveStoredBook(rawBook);
    if (rawChapter is int && rawChapter > 0) {
      selectedChapter = rawChapter - 1;
    } else {
      selectedChapter = 0;
    }

    _initialized = true;

    // Persist normalized state back so both global and per-version keys are consistent
    saveBibleState(
      currentBookKey,
      selectedChapter + 1,
      currentVersionId,
      verse: savedVerse,
    );

    if (mounted) {
      setState(() {
        bibleFuture = loadBibleBook(currentBookKey, currentVersionId).then((
          book,
        ) {
          if (book.chapters.isNotEmpty) {
            final maxChap = book.chapters.length - 1;
            if (selectedChapter > maxChap) {
              selectedChapter = maxChap;
            }
          }
          _loadRefCounts(currentBookKey, selectedChapter + 1);
          if (book.title.isNotEmpty) {
            _saveRecentVerse(book.title, selectedChapter + 1, currentVersionId);
          }
          if (savedVerse != null && savedVerse.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _flashVerse(savedVerse);
            });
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

    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    for (int attempt = 0; attempt < 3; attempt++) {
      if (zeroBased < _verseKeys.length &&
          _verseKeys[zeroBased].currentContext != null) {
        await Scrollable.ensureVisible(
          _verseKeys[zeroBased].currentContext!,
          alignment: 0.15,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
        break;
      } else if (_scrollController.hasClients && _verseKeys.isNotEmpty) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        final estimatedOffset = (zeroBased * 72.0).clamp(0.0, maxScroll);
        _scrollController.jumpTo(estimatedOffset);
        await Future.delayed(const Duration(milliseconds: 100));
        if (!mounted) return;
      }
    }

    for (int i = 0; i < 3; i++) {
      if (!mounted) return;
      setState(() => _highlightedVerseIndex = zeroBased);
      await Future.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      setState(() => _highlightedVerseIndex = null);
      await Future.delayed(const Duration(milliseconds: 150));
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
    if (mounted && resolvedId != bookId) {
      setState(() => currentBookKey = resolvedId);
    }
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

  Future<Map<String, String>> _resolveBookNames(
    List<ParsedReference> targets,
  ) async {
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
    Color secondaryLabel, {
    String? currentVerseText,
  }) {
    final repo = CrossReferenceRepository();
    final parsedVerseNum =
        int.tryParse(verseNum.split(RegExp(r'[^0-9]')).first) ?? 1;
    final refFuture = repo.getForVerse(
      currentBookKey,
      selectedChapter + 1,
      parsedVerseNum,
      versionId: currentVersionId,
    );

    AppBottomSheet.show(
      context,
      title: 'Cross References',
      subtitle: verseReference,
      maxHeight: MediaQuery.of(context).size.height * 0.75,
      child: FutureBuilder<CrossReference?>(
        future: refFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 36,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load references',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          final targets = snapshot.data?.targets ?? [];
          if (targets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_stories_outlined,
                      size: 40,
                      color: secondaryLabel,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No cross references found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No connected scriptures for $verseReference',
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryLabel,
                        decoration: TextDecoration.none,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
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
                itemCount: targets.length + (currentVerseText != null ? 1 : 0),
                itemBuilder: (context, i) {
                  if (currentVerseText != null && i == 0) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.4),
                          width: 0.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.format_quote_rounded,
                                size: 16,
                                color: primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$verseReference (Selected)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: primary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currentVerseText,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: label,
                              fontStyle: FontStyle.italic,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final targetIndex = currentVerseText != null ? i - 1 : i;
                  final ref = targets[targetIndex];
                  final name =
                      bookNames[ref.bookId.toString()] ??
                      getBookName(ref.bookId);
                  final display = ref.verseEnd != null
                      ? '$name ${ref.chapter}:${ref.verse}-${ref.verseEnd}'
                      : '$name ${ref.chapter}:${ref.verse}';

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outlineVariant
                            .withValues(alpha: 0.35),
                        width: 0.5,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pop(context);
                        context.read<BibleProvider>().triggerNavigation(
                          ref.bookId,
                          ref.chapter,
                          '${ref.verse}',
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_stories_outlined,
                                        size: 14,
                                        color: primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        display,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: primary,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Read',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: primary,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (ref.text != null && ref.text!.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                ref.text!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: label,
                                  height: 1.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 6),
                              Text(
                                'Tap to open and read this passage',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: secondaryLabel,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ],
                        ),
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
      final theme = Theme.of(context);
      final pillColor =
          theme.colorScheme.secondaryContainer.withValues(alpha: 0.7);
      final onPillColor = theme.colorScheme.onSecondaryContainer;
      final badgeFontSize = (fontSize * 0.65).clamp(11.0, 14.0);

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.only(left: 6, right: 2),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onRefTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: pillColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.4,
                      ),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_stories_outlined,
                        size: badgeFontSize,
                        color: onPillColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '$refCount',
                        style: TextStyle(
                          fontSize: badgeFontSize,
                          fontWeight: FontWeight.w700,
                          color: onPillColor,
                          height: 1.1,
                          decoration: TextDecoration.none,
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
    return TextSpan(children: spans);
  }

  Future<void> _updateReadingStreak(String book, int chapter) async {
    if (!mounted) return;
    final provider = context.read<ReadingPlanProvider>();
    await provider.recordChapterRead(book, chapter);
  }

  Future<void> saveBibleState(
    int bookId,
    int chapter,
    String versionId, {
    String? verse,
  }) async {
    final settings = SettingsService.instance;
    await settings.put("lastBook", bookId);
    await settings.put("lastChapter", chapter);
    await settings.put("lastVersion", versionId);
    await settings.put("lastBook_$versionId", bookId);
    await settings.put("lastChapter_$versionId", chapter);
    if (verse != null && verse.isNotEmpty) {
      await settings.put("lastVerse", verse);
      await settings.put("lastVerse_$versionId", verse);
    }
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
                      style: TextStyle(color: label, fontSize: 16),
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
            title: KeyedSubtree(
              key: _titleSelectorKey,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () async {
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
                    _setBibleState(
                      bookKey: result["bookFile"] as int,
                      chapter: (result["chapter"] as int) - 1,
                      versionId: result["versionId"] as String,
                    );
                    if (result["verse"] != null) {
                      final v = result["verse"].toString();
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _flashVerse(v);
                      });
                    }
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          "${book.title}  ·  ${clampedChapter + 1}",
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down_rounded, size: 22, color: primary),
                    ],
                  ),
                ),
              ),
            ),
            actions: isReadingMode
                ? [
                    IconButton(
                      icon: Icon(Icons.auto_stories, color: primary),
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
                      icon: Icon(Icons.close_rounded, color: primary),
                      tooltip: "Close Split View",
                      onPressed: _toggleSplitMode,
                    ),
                  ]
                : [
                    KeyedSubtree(
                      key: _splitToggleKey,
                      child: IconButton(
                        icon: Icon(Icons.vertical_split_rounded, color: primary),
                        tooltip: "Split Mode",
                        onPressed: _toggleSplitMode,
                      ),
                    ),
                    KeyedSubtree(
                      key: _readingModeKey,
                      child: IconButton(
                        icon: Icon(
                          Icons.chrome_reader_mode_outlined,
                          color: primary,
                        ),
                        tooltip: "Reading Mode",
                        onPressed: () => readingMode.toggleReadingMode(),
                      ),
                    ),
                  ],
          ),
          body: SafeArea(
            child: _splitMode
                ? _buildSplitLayout(
                    book,
                    chapter,
                    primary,
                    label,
                    secondaryLabel,
                    effectiveFontSize,
                    fontSettings.getFontFamily() ?? '',
                  )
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
                                  (i) => i == 0 ? _firstVerseKey : GlobalKey(),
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

                              final verseNum =
                                  int.tryParse(
                                    verseText.verse
                                        .split(RegExp(r'[^0-9]'))
                                        .first,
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
                                    border: isSelected
                                        ? Border(
                                            left: BorderSide(
                                              color: primary.withValues(
                                                alpha: 0.15,
                                              ),
                                              width: 4,
                                            ),
                                          )
                                        : null,
                                  ),
                                  padding: EdgeInsets.only(bottom: 15),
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
                                      ),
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
                                                "${verseText.verse} ${verseText.text}",
                                                isBookmarked
                                                    ? bookmarkColor
                                                    : label,
                                                Theme.of(
                                                  context,
                                                ).colorScheme.tertiary,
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
                                                      currentVerseText:
                                                          verseText.text,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: AppSpacing.xs + 9,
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final totalDimension =
                  _isVertical ? constraints.maxHeight : constraints.maxWidth;
              final ratio = _splitRatio.clamp(0.15, 0.85);
              final flexA = (ratio * 1000).round();
              final flexB = ((1.0 - ratio) * 1000).round();

              final paneA = _buildSplitPane(
                true,
                book,
                primary,
                label,
                secondaryLabel,
                effectiveFontSize,
                fontFamily,
                scrollController: _splitScrollA,
              );

              final paneB = _buildSplitPane(
                false,
                book,
                primary,
                label,
                secondaryLabel,
                effectiveFontSize,
                fontFamily,
                scrollController: _splitScrollB,
              );

              final divider = _buildSplitDivider(_isVertical, totalDimension);

              return _isVertical
                  ? Column(
                      children: [
                        Expanded(
                          flex: flexA,
                          child: paneA,
                        ),
                        divider,
                        Expanded(
                          flex: flexB,
                          child: paneB,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          flex: flexA,
                          child: paneA,
                        ),
                        divider,
                        Expanded(
                          flex: flexB,
                          child: paneB,
                        ),
                      ],
                    );
            },
          ),
        ),
        _buildBottomBar(book, chapter),
      ],
    );
  }

  Widget _buildSplitDivider(bool vertical, double totalDimension) {
    final colorScheme = Theme.of(context).colorScheme;

    if (vertical) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (d) {
          if (totalDimension <= 0) return;
          setState(() {
            _splitRatio = (_splitRatio + (d.delta.dy / totalDimension))
                .clamp(0.15, 0.85);
          });
        },
        child: Container(
          height: 24,
          color: Colors.transparent,
          child: Center(
            child: Container(
              height: 16,
              width: double.infinity,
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
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (d) {
        if (totalDimension <= 0) return;
        setState(() {
          _splitRatio = (_splitRatio + (d.delta.dx / totalDimension))
              .clamp(0.15, 0.85);
        });
      },
      child: Container(
        width: 24,
        color: Colors.transparent,
        child: Center(
          child: Container(
            width: 16,
            height: double.infinity,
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
              final chap = book
                  .chapters[selectedChapter.clamp(0, book.chapters.length - 1)];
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
                              fontFamily: fontFamily.isNotEmpty
                                  ? fontFamily
                                  : null,
                            ),
                          ),
                        ),
                        // const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                            style: TextStyle(
                              fontSize: effectiveFontSize,
                              color: label,
                              height: 1.5,
                              fontFamily: fontFamily.isNotEmpty
                                  ? fontFamily
                                  : null,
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
      child: _isVisible ? _buildNavBar(book, chapter) : const SizedBox.shrink(),
    );
  }

  Widget _buildNavBar(BibleBook book, BibleChapter chapter) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final canPrev = selectedChapter > 0;
    final canNext = selectedChapter < book.chapters.length - 1;

    return Container(
      key: _navBarKey,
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
                onPressed: _recentVerses.isNotEmpty
                    ? () => _showRecentModal()
                    : null,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 8,
                  ),
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.surfaceContainerHigh,
                      foregroundColor: colorScheme.onSurface,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.fullBr,
                        side: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                          width: 1,
                        ),
                      ),
                    ),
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
                        _setBibleState(
                          bookKey: result["bookFile"] as int,
                          chapter: (result["chapter"] as int) - 1,
                          versionId: result["versionId"] as String,
                        );
                        if (result["verse"] != null) {
                          final v = result["verse"].toString();
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _flashVerse(v);
                          });
                        }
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

              IconButton(
                icon: const Icon(Icons.bookmark_outline_rounded),
                tooltip: "Bookmarks",
                onPressed: () async {
                  final result = await Navigator.pushNamed(
                    context,
                    AppRoutes.bookmarks,
                  );
                  if (result is Map && result['navigateToVerse'] == true) {
                    final bookName = result['book'] as String?;
                    final chapter = result['chapter'] as int?;
                    final verse = result['verse'] as String?;
                    if (bookName != null && chapter != null) {
                      final bookId =
                          await getBookId(bookName, currentVersionId) ?? 0;
                      _navigateToVerse(bookId, chapter, verse);
                    } else {
                      _checkForSearchVerse();
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreditFooter(
    BuildContext context,
    FontSettingsProvider fontSettings,
  ) {
    final version = context.watch<BibleProvider>().currentVersion;
    if (version == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fontSize = fontSettings.fontSize;

    final cleanDesc = version.description
        .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')
        .trim();
    final cleanCopyright = version.copyrightStatement
        .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')
        .trim();
    final attribution = version.attributionText;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: 120,
        left: AppSpacing.md,
        right: AppSpacing.md,
      ),
      child: AppCard(
        onTap: () => _showTranslationDetailsSheet(
          context,
          version,
          cleanDesc,
          cleanCopyright,
          attribution,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        borderRadius: 14,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 16,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          version.name,
                          style: TextStyle(
                            fontSize: (fontSize * 0.78).clamp(13.0, 15.0),
                            fontWeight: FontWeight.w600,
                            color: context.appThemeColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (version.id.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            version.id.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Translation info & copyright',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: secondaryLabel.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }

  void _showTranslationDetailsSheet(
    BuildContext context,
    BibleVersion version,
    String cleanDesc,
    String cleanCopyright,
    String attribution,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textPrimary = context.appThemeColors.textPrimary;
    final textSecondary = context.appThemeColors.textSecondary;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.88,
          expand: false,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        size: 22,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            version.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (version.id.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    version.id.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              if (version.language.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    version.language,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: textSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (cleanDesc.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'About this Translation',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cleanDesc,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: textPrimary,
                    ),
                  ),
                ],
                if (cleanCopyright.isNotEmpty && cleanCopyright != cleanDesc) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Copyright & Licensing',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      cleanCopyright,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ] else if (attribution.isNotEmpty && attribution != cleanDesc) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Attribution',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    attribution,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: textSecondary,
                    ),
                  ),
                ],
                if (version.url.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () {
                      final uri = Uri.tryParse(version.url);
                      if (uri != null) {
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Visit Translation Website'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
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

    final bookmarkProvider = context.read<VerseBookmarkProvider>();
    final hasBookmarkedSelection = selectedVerses.any((v) {
      final vRef = '${book.title} ${selectedChapter + 1}:${v.verse}';
      return bookmarkProvider.isBookmarked(vRef);
    });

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
      hasBookmarkedSelection: hasBookmarkedSelection,
      onRemoveBookmarks: () =>
          _removeSelectedBookmarks(selectedVerses, book.title),
    );
  }

  Future<void> _removeSelectedBookmarks(
    List<Verse> selectedVerses,
    String bookTitle,
  ) async {
    final bookmarkProvider = context.read<VerseBookmarkProvider>();
    for (final v in selectedVerses) {
      final vRef = '$bookTitle ${selectedChapter + 1}:${v.verse}';
      final existing = bookmarkProvider.getBookmarkByReference(vRef);
      if (existing != null) {
        await bookmarkProvider.removeBookmark(existing);
      }
    }
    _exitMultiSelect();
  }

  Future<void> _bookmarkSelectionWithColor(
    List<Verse> selectedVerses,
    String bookTitle,
    int argb,
  ) async {
    final bookmarkProvider = context.read<VerseBookmarkProvider>();
    for (final v in selectedVerses) {
      final vRef = '$bookTitle ${selectedChapter + 1}:${v.verse}';
      final existingIndex = bookmarkProvider.bookmarks.indexWhere(
        (b) => b.verseReference == vRef,
      );
      if (existingIndex >= 0) {
        final existing = bookmarkProvider.bookmarks[existingIndex];
        final updated = existing.copyWith(color: argb);
        await bookmarkProvider.updateBookmark(updated);
      } else {
        await bookmarkProvider.addBookmark(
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
              if (isA) {
                provider.setCurrentVersion(v);
                currentVersionId = v.file;
                _reloadForNewVersion();
              } else {
                setState(() {
                  _versionB = v.file;
                  _futureB = loadBibleBook(currentBookKey, _versionB);
                });
              }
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
        if (mounted) {
          context.read<BibleProvider>().setCurrentBook(bookKey, b.title);
        }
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
