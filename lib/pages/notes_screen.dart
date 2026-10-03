import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  int _tabIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (!NoteDatabase().isInitialized) {
      _loadInitialData();
    }
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    await NoteDatabase().init();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addNote(Map<String, dynamic> result) async {
    final title = result["title"] as String? ?? "";
    final content = result["content"] as String? ?? "";
    if (title.isEmpty && content.isEmpty) return;
    final localId = result["localId"] as int?;
    final existingId = result["id"] as int?;
    final now = DateTime.now();
    if (localId != null) {
      await NoteDatabase().updateNote(
        Note(
          id: existingId,
          localId: localId,
          title: title,
          content: content,
          verse: result["verse"] as String?,
          verseReference: result["verseReference"] as String?,
          book: result["book"] as String?,
          chapter: result["chapter"] as int?,
          verseNumber: result["verseNumber"] as String?,
          date: now,
          lastModified: now,
          isBookmark: false,
          isLocalOnly: true,
        ),
      );
    } else {
      await NoteDatabase().addNote(
        Note(
          title: title,
          content: content,
          verse: result["verse"] as String?,
          verseReference: result["verseReference"] as String?,
          book: result["book"] as String?,
          chapter: result["chapter"] as int?,
          verseNumber: result["verseNumber"] as String?,
          date: now,
          isBookmark: false,
          isLocalOnly: true,
        ),
      );
    }
  }

  Future<void> _deleteNote(Note note) async {
    await NoteDatabase().deleteNoteById(note.id, note.localId);
  }

  Future<void> _deleteBookmark(VerseBookmark bookmark) async {
    await context.read<VerseBookmarkProvider>().removeBookmark(bookmark);
  }

  Future<void> _navigateToVerse(VerseBookmark bookmark) async {
    final box = await Hive.openBox('settings');
    await box.put('lastBook', bookmark.book);
    await box.put('lastChapter', bookmark.chapter);
    await box.put('lastVerse', bookmark.verse.toString());
    if (mounted) {
      context.read<BibleProvider>().navigateToVerse(
        book: bookmark.book,
        chapter: bookmark.chapter,
        verse: bookmark.verse.toString(),
      );
    }
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date).inDays;
    if (diff == 0) return "Today";
    if (diff == 1) return "Yesterday";
    if (diff < 7) return "$diff days ago";
    return "${date.day}/${date.month}/${date.year}";
  }

  Future<void> _openNoteEditor([Note? note]) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.noteEdit,
      arguments: note != null ? {'note': note.toJson()} : null,
    );
    if (result != null && result is Map<String, dynamic>) {
      await _addNote(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final surface = Theme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fillColor = context.appThemeColors.surface;

    final noteDb = context.watch<NoteDatabase>();
    final notes = noteDb.notes.where((n) => !n.isBookmark).toList();
    final bookmarkProvider = context.watch<VerseBookmarkProvider>();
    final bookmarks = bookmarkProvider.bookmarks;

    return Scaffold(
      appBar: AppTopBar(
        titleText: 'Notes & Bookmarks',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add note',
            onPressed: () => _openNoteEditor(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(
                    value: 0,
                    label: Text('Notes'),
                    icon: Icon(Icons.note_alt_outlined),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    label: Text('Bookmarks'),
                    icon: Icon(Icons.bookmark_outline),
                  ),
                ],
                selected: {_tabIndex},
                onSelectionChanged: (set) {
                  setState(() => _tabIndex = set.first);
                },
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _tabIndex == 0
                  ? _buildNotesList(
                      primary,
                      surface,
                      label,
                      secondaryLabel,
                      fillColor,
                      notes,
                    )
                  : _buildBookmarksList(
                      primary,
                      surface,
                      label,
                      secondaryLabel,
                      bookmarks,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesList(
    Color primary,
    Color surface,
    Color label,
    Color secondaryLabel,
    Color fillColor,
    List<Note> notes,
  ) {
    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.note_alt_outlined,
              size: AppIconSize.hero + 16,
              color: secondaryLabel,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No notes yet',
              style: TextStyle(
                fontSize: AppFontSize.title,
                fontWeight: AppFontWeight.medium,
                color: label,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Tap + to create your first note',
              style: TextStyle(
                fontSize: AppFontSize.body,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: () => _openNoteEditor(),
              child: const Text('Create Note'),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        80,
      ),
      itemCount: notes.length,
      itemBuilder: (_, i) =>
          _noteCard(notes[i], primary, surface, label, secondaryLabel),
    );
  }

  Widget _buildBookmarksList(
    Color primary,
    Color surface,
    Color label,
    Color secondaryLabel,
    List<VerseBookmark> bookmarks,
  ) {
    if (bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_border,
              size: AppIconSize.hero + 16,
              color: secondaryLabel,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No bookmarks yet',
              style: TextStyle(
                fontSize: AppFontSize.title,
                fontWeight: AppFontWeight.medium,
                color: label,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Long press on a verse to bookmark it',
              style: TextStyle(
                fontSize: AppFontSize.body,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: bookmarks.length,
      itemBuilder: (_, i) =>
          _bookmarkCard(bookmarks[i], primary, surface, label, secondaryLabel),
    );
  }

  Widget _noteCard(
    Note note,
    Color primary,
    Color surface,
    Color label,
    Color secondaryLabel,
  ) {
    final errorColor = Theme.of(context).colorScheme.error;

    return AppCard(
      onTap: () => _openNoteEditor(note),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  note.title,
                  style: TextStyle(
                    fontSize: AppFontSize.body + 1,
                    fontWeight: AppFontWeight.bold,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: () => _deleteNote(note),
                icon: Icon(
                  Icons.delete_outline,
                  size: AppIconSize.medium,
                  color: errorColor,
                ),
                tooltip: 'Delete note',
              ),
            ],
          ),
          if (note.verseReference != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              note.verseReference!,
              style: TextStyle(
                fontSize: AppFontSize.caption + 1,
                color: primary,
                fontStyle: FontStyle.italic,
                decoration: TextDecoration.none,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            note.content,
            style: TextStyle(
              fontSize: AppFontSize.body,
              color: label,
              decoration: TextDecoration.none,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _formatDate(note.lastModified),
            style: TextStyle(
              fontSize: AppFontSize.caption + 1,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookmarkCard(
    VerseBookmark bookmark,
    Color primary,
    Color surface,
    Color label,
    Color secondaryLabel,
  ) {
    final errorColor = Theme.of(context).colorScheme.error;

    return AppCard(
      onTap: () => _navigateToVerse(bookmark),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookmark.verseReference,
                      style: TextStyle(
                        fontSize: AppFontSize.body + 1,
                        fontWeight: AppFontWeight.bold,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    Text(
                      '${bookmark.book} ${bookmark.chapter}:${bookmark.verse}',
                      style: TextStyle(
                        fontSize: AppFontSize.caption + 1,
                        color: primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: () => _deleteBookmark(bookmark),
                icon: Icon(
                  Icons.delete_outline,
                  size: AppIconSize.medium,
                  color: errorColor,
                ),
                tooltip: 'Delete bookmark',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            bookmark.verseText,
            style: TextStyle(
              fontSize: AppFontSize.body,
              color: label,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _formatDate(bookmark.dateAdded),
            style: TextStyle(
              fontSize: AppFontSize.caption + 1,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
