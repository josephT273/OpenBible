import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/bookmarks_screen.dart';
import 'package:openbible/services/sync_service.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/verse_actions_notes.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  late Future<BibleBook> bibleFuture;
  bool isAM = true;
  String currentFile = "01_ኦሪት ዘፍጥረት.json";
  int selectedChapter = 0;

  final ScrollController _scrollController = ScrollController();
  bool _isVisible = true;

  late SyncService _syncService;
  List<Note> _notes = [];
  bool _syncServiceInitialized = false;

  void loadBibleState() async {
    final bookBox = await Hive.openBox("settings");
    final savedFile = bookBox.get("lastBook") as String?;
    final savedChapter = bookBox.get("lastChapter") as int?;

    final savedIsAM = bookBox.get("isAM") as bool?;

    if (mounted) {
      setState(() {
        isAM = savedIsAM ?? true;

        currentFile =
            savedFile ?? (isAM ? "01_ኦሪት ዘፍጥረት.json" : "Genesis.json");

        selectedChapter = (savedChapter ?? 1) - 1;

        bibleFuture = loadBibleBook(currentFile, isAM ? "AM" : "kjv");
      });
    }
  }

  void saveBibleState(String fileName, int chapter, bool isAM) async {
    final bookBox = await Hive.openBox("settings");
    await bookBox.put("lastBook", fileName);
    await bookBox.put("lastChapter", chapter);
    await bookBox.put("isAM", isAM);
  }

  @override
  void initState() {
    super.initState();

    bibleFuture = loadBibleBook(currentFile, isAM ? "AM" : "kjv");

    loadBibleState();
    _initServices();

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

  void _initServices() async {
    _syncService = SyncService();
    await _syncService.initialize();
    if (mounted) {
      setState(() {
        _notes = _syncService.getNotes();
        _syncServiceInitialized = true;
      });
    }
  }

  @override
  void dispose() {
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
        final chapter = book.chapters[selectedChapter];

        return SafeArea(
          child: Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(_isVisible ? kToolbarHeight : 0.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: _isVisible ? kToolbarHeight : 0,
                child: AppBar(
                  title: Text("${book.title} - ${selectedChapter + 1}"),
                  centerTitle: true,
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
                final isBookmarked = _syncServiceInitialized
                    ? _notes.any(
                        (note) =>
                            note.isBookmark &&
                            note.verseReference == verseReference,
                      )
                    : false;

                return GestureDetector(
                  onLongPress: () => _showVerseOptions(
                    context,
                    verseText.text,
                    verseReference,
                    book.title,
                    selectedChapter + 1,
                    verseText.verse,
                  ),
                  child: ListTile(
                    title: Text(
                      "${verseText.verse} ${verseText.text}",
                      style: TextStyle(
                        color: isBookmarked ? fontSettings.bookmarkColor : null,
                      ),
                    ),
                    onTap: () {
                      // Optional: Add tap functionality if needed
                    },
                  ),
                );
              },
            ),
            bottomNavigationBar: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _isVisible ? kBottomNavigationBarHeight : 0,
              child: Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.navigate_before),
                      onPressed: selectedChapter > 0
                          ? () => setState(() => selectedChapter--)
                          : null,
                    ),
                    GestureDetector(
                      onTap: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          "/books",
                          arguments: {'isAM': isAM},
                        );
                        if (result != null && result is Map) {
                          final fileName = result["bookFile"] as String;
                          final chap = result["chapter"] as int;
                          final newIsAM = result["isAM"] as bool;
                          setState(() {
                            isAM = newIsAM;
                            currentFile = fileName;
                            selectedChapter = chap - 1;
                            bibleFuture = loadBibleBook(
                              fileName,
                              isAM ? "AM" : "kjv",
                            );
                          });

                          saveBibleState(fileName, chap, isAM);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          book.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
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
    showModalBottomSheet(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: _syncService,
        child: Container(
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
              // Action buttons
              VerseActionsNotes(
                verseText: verseText,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verse: verse,
                onBookmarkChanged: () {
                  if (mounted) {
                    setState(() {
                      _notes = _syncService.getNotes();
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Quick actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _copyVerse(context, verseText, verseReference),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _shareVerse(context, verseText, verseReference),
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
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

  void _copyVerse(
    BuildContext context,
    String verseText,
    String verseReference,
  ) {
    final text = '$verseText\n\n$verseReference';
    Clipboard.setData(ClipboardData(text: text));

    Platform.isAndroid && Platform.isIOS
        ? Fluttertoast.showToast(msg: "Verse copied to clipboard")
        : null;
    Navigator.pop(context);
  }

  void _shareVerse(
    BuildContext context,
    String verseText,
    String verseReference,
  ) {
    final text = '$verseText\n\n$verseReference';
    Share.share(text, subject: 'Bible Verse: $verseReference');
    Navigator.pop(context);
  }
}