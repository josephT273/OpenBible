import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/widgets/daily_verse_widget.dart';
import 'package:openbible/widgets/reading_plan_progress_widget.dart';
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
    final allNotes = NoteDatabase().notes;
    final sorted = List<Note>.from(allNotes)
      ..sort((a, b) => b.lastModified.compareTo(a.lastModified));
    if (mounted) {
      setState(() {
        _recentNotes = sorted.take(3).toList();
        _isLoadingNotes = false;
      });
    }
  }

  Future<void> _loadReadingStats() async {
    final box = await Hive.openBox("settings");
    final streak = box.get("readingStreak", defaultValue: 0) as int;
    final lastReadDate = box.get("lastReadDate") as String?;
    if (lastReadDate != null) {
      final last = DateTime.tryParse(lastReadDate);
      if (last != null) {
        final today = DateTime.now();
        if (DateTime(
              today.year,
              today.month,
              today.day,
            ).difference(DateTime(last.year, last.month, last.day)).inDays >
            1) {
          await box.put("readingStreak", 0);
        }
      }
    }
    if (mounted) setState(() => _streakCount = streak);
  }

  Future<void> _addNote(Map<String, dynamic> result) async {
    final title = result["title"] as String? ?? "";
    final content = result["content"] as String? ?? "";
    if (title.isEmpty && content.isEmpty) return;
    await NoteDatabase().addNote(
      Note(
        title: title,
        content: content,
        date: DateTime.now(),
        isBookmark: false,
        isLocalOnly: true,
      ),
    );
    await _loadRecentNotes();
  }

  Widget _buildRecentNotes(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final primary = theme.primaryColor;
    // secondarySystemGroupedBackground = card surface inside grouped bg
    final cardColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground
        .resolveFrom(context);
    final labelColor = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.doc_text, color: primary, size: 22),
              const SizedBox(width: 10),
              Text(
                "Recent Notes",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    CupertinoPageRoute(builder: (_) => const NoteEditScreen()),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    await _addNote(result);
                  }
                },
                minimumSize: Size(0, 0),
                child: Icon(
                  CupertinoIcons.add_circled,
                  color: primary,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                color: fillColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    CupertinoIcons.doc_text_fill,
                    size: 40,
                    color: secondaryLabel,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "No notes yet",
                    style: TextStyle(
                      fontSize: 14,
                      color: secondaryLabel,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 400),
              child: ListView(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                children: _recentNotes
                    .map(
                      (note) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: fillColor,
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
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: labelColor,
                                      decoration: TextDecoration.none,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (note.isBookmark)
                                  Icon(
                                    CupertinoIcons.bookmark_fill,
                                    size: 14,
                                    color: primary,
                                  ),
                              ],
                            ),
                            if (note.verseReference != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                note.verseReference!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: primary,
                                  fontStyle: FontStyle.italic,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                            const SizedBox(height: 3),
                            Text(
                              note.content,
                              style: TextStyle(
                                fontSize: 13,
                                color: secondaryLabel,
                                decoration: TextDecoration.none,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final primary = theme.primaryColor;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideContent = screenWidth > 800;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(
        context,
      ),
      navigationBar: CupertinoNavigationBar(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.flame_fill,
              color: CupertinoColors.systemOrange,
              size: 16,
            ),
            const SizedBox(width: 3),
            Text(
              '$_streakCount',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: CupertinoColors.systemOrange,
                decoration: TextDecoration.none,
                fontSize: 13,
              ),
            ),
          ],
        ),
        middle: const Text("Welcome"),
        trailing: GestureDetector(
          onTap: () => themeProvider.toggleTheme(!isDark),
          child: Icon(
            isDark ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
            color: primary,
            size: 22,
          ),
        ),
      ),
      child: SafeArea(
        child: isWideContent
            ? SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const DailyVerseWidget(),
                            const SizedBox(height: 8),
                            const ReadingPlanProgressWidget(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(flex: 1, child: _buildRecentNotes(context)),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DailyVerseWidget(),
                    const SizedBox(height: 8),
                    const ReadingPlanProgressWidget(),
                    _buildRecentNotes(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }
}
