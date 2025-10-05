import 'package:flutter/material.dart';
import 'package:openbible/theme/open_bibile_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/services/sync_service.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? user;
  final supabase = Supabase.instance.client;
  String title = "Home";
  Map<String, String> todayVerse = {"verse": "", "text": ""};
  List<Note> _recentNotes = [];
  bool _isLoadingNotes = true;

  @override
  void initState() {
    super.initState();
    user = supabase.auth.currentUser;
    title = user?.userMetadata?["username"] ?? "Home";
    _loadVerse();
    _loadRecentNotes();
  }

  Future<void> _loadVerse() async {
    await DailyVerse.loadDailyVerse();
    if (mounted) {
      setState(() {
        todayVerse = DailyVerse.getTodayVerse();
      });
    }
  }

  Future<void> _loadRecentNotes() async {
    if (user != null) {
      final syncService = Provider.of<SyncService>(context, listen: false);
      await syncService.initialize();
      final allNotes = syncService.getNotes();
      print('Loaded ${allNotes.length} notes from SyncService');
      print(
        'Bookmarked notes: ${allNotes.where((note) => note.isBookmark).length}',
      );

      // Get both regular notes and bookmarked verses
      final regularNotes = allNotes
          .where((note) => !note.isBookmark)
          .take(2)
          .toList();
      final bookmarkedVerses = allNotes
          .where((note) => note.isBookmark)
          .take(1)
          .toList();

      print(
        'Regular notes: ${regularNotes.length}, Bookmarked verses: ${bookmarkedVerses.length}',
      );

      if (mounted) {
        setState(() {
          _recentNotes = [...regularNotes, ...bookmarkedVerses];
          _isLoadingNotes = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoadingNotes = false;
        });
      }
    }
  }

  Widget _buildVerseOfTheDay(BuildContext context, bool isWide) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: isWide
              ? Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_stories,
                                color: Theme.of(context).colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                "Verse of the Day",
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(
                                      fontFamily: fontSettings.fontFamily,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            todayVerse["text"]!,
                            style: TextStyle(
                              fontFamily: fontSettings.fontFamily,
                              fontSize: fontSettings.fontSize + 8,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              todayVerse["verse"]!,
                              style: TextStyle(
                                fontFamily: fontSettings.fontFamily,
                                fontSize: fontSettings.fontSize - 2,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 1,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.1),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 40,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Daily Inspiration",
                            style: TextStyle(
                              fontFamily: fontSettings.fontFamily,
                              fontSize: fontSettings.fontSize - 2,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_stories,
                          color: Theme.of(context).colorScheme.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Verse of the Day",
                          style: Theme.of(context).textTheme.titleLarge!
                              .copyWith(
                                fontFamily: fontSettings.fontFamily,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      todayVerse["text"]!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: fontSettings.fontFamily,
                        fontSize: fontSettings.fontSize + 4,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        todayVerse["verse"]!,
                        style: TextStyle(
                          fontFamily: fontSettings.fontFamily,
                          fontSize: fontSettings.fontSize - 2,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildReadingProgress(BuildContext context, bool isWide) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: isWide ? 8 : 4),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  "Reading Plan Progress",
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize + 2,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: 0.50,
              borderRadius: BorderRadius.circular(10),
              minHeight: 12,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "50% Complete",
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize - 1,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text(
                  "Day 15 of 30",
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize - 2,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentNotes(BuildContext context, bool isWide) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);

    return Card(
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
                if (user != null)
                  TextButton.icon(
                    onPressed: () {
                      // Navigate to notes screen - using bottom navigation
                      // This will be handled by the parent widget
                    },
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text("View All"),
                  ),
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
                      user != null
                          ? "No notes yet. Start writing your thoughts!"
                          : "Sign in to view your notes",
                      style: TextStyle(
                        fontFamily: fontSettings.fontFamily,
                        fontSize: fontSettings.fontSize - 1,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (user != null) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          // Navigate to notes screen - using bottom navigation
                          // This will be handled by the parent widget
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text("Create Note"),
                      ),
                    ],
                  ],
                ),
              )
            else
              ...(_recentNotes.map(
                (note) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.2),
                    ),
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
                          if (note.isLocalOnly)
                            Icon(
                              Icons.cloud_off,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        ],
                      ),
                      if (note.isBookmark && note.verseReference != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.bookmark,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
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
                        ),
                      ] else if (note.verse != null &&
                          note.verse!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          note.verse!,
                          style: TextStyle(
                            fontFamily: fontSettings.fontFamily,
                            fontSize: fontSettings.fontSize - 3,
                            color: Theme.of(context).colorScheme.primary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        note.content,
                        style: TextStyle(
                          fontFamily: fontSettings.fontFamily,
                          fontSize: fontSettings.fontSize - 2,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDate(note.lastModified),
                        style: TextStyle(
                          fontFamily: fontSettings.fontFamily,
                          fontSize: fontSettings.fontSize - 3,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return "Today";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return "${difference.inDays} days ago";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, $title"),
        centerTitle: false,
        actions: [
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
              _loadVerse();
              _loadRecentNotes();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (isWide) {
            // Desktop layout
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left column - Verse of the day
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildVerseOfTheDay(context, true),
                          const SizedBox(height: 16),
                          _buildReadingProgress(context, true),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Right column - Recent notes
                    Expanded(flex: 1, child: _buildRecentNotes(context, true)),
                  ],
                ),
              ),
            );
          } else {
            // Mobile layout
            return SingleChildScrollView(
              child: Column(
                children: [
                  _buildVerseOfTheDay(context, false),
                  _buildReadingProgress(context, false),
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
