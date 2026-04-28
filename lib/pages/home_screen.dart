import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/widgets/daily_verse_widget.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _recentNotes = [];
  bool _isLoadingNotes = true;
  int _streakCount = 0;

  @override
  void initState() {
    super.initState();
    _loadRecentNotes();
    _loadReadingStats();
  }

  Future<void> _loadRecentNotes() async {
    final noteDb = NoteDatabase();
    final allNotes = noteDb.notes;
    final sortedNotes = List<Note>.from(allNotes)
      ..sort((a, b) => b.lastModified.compareTo(a.lastModified));
    if (mounted) {
      setState(() {
        _recentNotes = sortedNotes.take(3).toList();
        _isLoadingNotes = false;
      });
    }
  }

  Future<void> _loadReadingStats() async {
    final settingsBox = await Hive.openBox("settings");
    final streak = settingsBox.get("readingStreak", defaultValue: 0) as int;
    final lastReadDate = settingsBox.get("lastReadDate") as String?;
    if (lastReadDate != null) {
      final lastDate = DateTime.tryParse(lastReadDate);
      if (lastDate != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final lastRead = DateTime(lastDate.year, lastDate.month, lastDate.day);
        if (today.difference(lastRead).inDays > 1) {
          await settingsBox.put("readingStreak", 0);
        }
      }
    }
    if (mounted) {
      setState(() {
        _streakCount = streak;
      });
    }
  }

  Future<void> _addNote(Map<String, dynamic> result) async {
    final title = result["title"] as String? ?? "";
    final content = result["content"] as String? ?? "";
    if (title.isEmpty && content.isEmpty) return;
    final note = Note(
      title: title,
      content: content,
      date: DateTime.now(),
      isBookmark: false,
      isLocalOnly: true,
    );
    await NoteDatabase().addNote(note);
    await _loadRecentNotes();
  }

  Widget _buildRecentNotes(BuildContext context, bool isDark) {
    final surface = isDark ? kDarkSurface : kLightSurface;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;
    final primary = isDark ? kDarkPrimary : kLightPrimary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CupertinoColors.separator.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.doc_text, color: primary, size: 24),
              const SizedBox(width: 12),
              Text(
                "Recent Notes",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minSize: 0,
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    CupertinoPageRoute(builder: (_) => const NoteEditScreen()),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    await _addNote(result);
                  }
                },
                child: Icon(CupertinoIcons.add_circled, color: primary, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoadingNotes)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CupertinoActivityIndicator(),
              ),
            )
          else if (_recentNotes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(CupertinoIcons.doc_text_fill, size: 48, color: onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text(
                    "No notes yet",
                    style: TextStyle(
                      fontSize: 15,
                      color: onSurfaceVariant,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...(_recentNotes.map(
              (note) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: onSurface,
                              decoration: TextDecoration.none,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (note.isBookmark)
                          Icon(CupertinoIcons.bookmark_fill, size: 16, color: primary),
                      ],
                    ),
                    if (note.verseReference != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        note.verseReference!,
                        style: TextStyle(
                          fontSize: 13,
                          color: primary,
                          fontStyle: FontStyle.italic,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      note.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: onSurfaceVariant,
                        decoration: TextDecoration.none,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;
    final isWide = MediaQuery.of(context).size.width > 800;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text("Welcome"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: surfaceVariant,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(CupertinoIcons.flame_fill, color: CupertinoColors.systemOrange, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '$_streakCount',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: CupertinoColors.systemOrange,
                      decoration: TextDecoration.none,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => themeProvider.toggleTheme(!isDark),
              child: Icon(
                isDark ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
                color: primary,
                size: 22,
              ),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (isWide) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        flex: 2,
                        child: Column(children: [DailyVerseWidget()]),
                      ),
                      const SizedBox(width: 16),
                      Expanded(flex: 1, child: _buildRecentNotes(context, isDark)),
                    ],
                  ),
                ),
              );
            } else {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    const DailyVerseWidget(),
                    _buildRecentNotes(context, isDark),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
