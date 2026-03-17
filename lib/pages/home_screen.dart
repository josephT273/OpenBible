import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/theme/font_settings_provider.dart';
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
  int _totalDaysRead = 0;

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
    final totalDays = settingsBox.get("totalDaysRead", defaultValue: 0) as int;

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
        _totalDaysRead = totalDays;
      });
    }
  }

  Widget _buildVerseOfTheDay(BuildContext context) {
    return const DailyVerseWidget();
  }

  Widget _buildRecentNotes(BuildContext context, bool isWide) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: isWide ? 8 : 4),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.note_alt,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  "Recent Notes",
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize + 2,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoadingNotes)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_recentNotes.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.note_add,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "No notes yet",
                      style: TextStyle(
                        fontFamily: fontSettings.fontFamily,
                        fontSize: fontSettings.fontSize - 1,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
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
                                fontFamily: fontSettings.fontFamily,
                                fontSize: fontSettings.fontSize,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (note.isBookmark)
                            Icon(
                              Icons.bookmark,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        ],
                      ),
                      if (note.verseReference != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          note.verseReference!,
                          style: TextStyle(
                            fontFamily: fontSettings.fontFamily,
                            fontSize: fontSettings.fontSize - 3,
                            color: Theme.of(context).colorScheme.primary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        note.content,
                        style: TextStyle(
                          fontFamily: fontSettings.fontFamily,
                          fontSize: fontSettings.fontSize - 2,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome"),
        centerTitle: false,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_streakCount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {
              themeProvider.toggleTheme(!themeProvider.isDarkMode);
            },
            icon: Icon(
              themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            tooltip: themeProvider.isDarkMode
                ? 'Switch to Light Mode'
                : 'Switch to Dark Mode',
          ),
          IconButton(
            onPressed: () {
              _loadRecentNotes();
              _loadReadingStats();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: LayoutBuilder(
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
                    Expanded(flex: 1, child: _buildRecentNotes(context, true)),
                  ],
                ),
              ),
            );
          } else {
            return SingleChildScrollView(
              child: Column(
                children: [
                  const DailyVerseWidget(),
                  _buildRecentNotes(context, false),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
