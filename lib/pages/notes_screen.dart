import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:provider/provider.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  int _tabIndex = 0;
  List<Note> _notes = [];
  List<VerseBookmark> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final allNotes = NoteDatabase().notes;
    final allBookmarks = await AppDatabase.instance.getAllBookmarks();
    setState(() {
      _notes = allNotes.where((n) => !n.isBookmark).toList();
      _bookmarks = allBookmarks;
      _isLoading = false;
    });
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
    await _loadData();
  }

  Future<void> _deleteNote(Note note) async {
    await NoteDatabase().deleteNoteById(note.id, note.localId);
    await _loadData();
  }

  Future<void> _deleteBookmark(VerseBookmark bookmark) async {
    await AppDatabase.instance.deleteBookmark(bookmark);
    await _loadData();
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
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fillColor = context.appThemeColors.surface;

    return CupertinoPageScaffold(
      navigationBar: GlassNavigationBar(
        middle: Text('Notes'),
        trailing: GestureDetector(
          onTap: () => _openNoteEditor(),
          child: Icon(CupertinoIcons.add, size: 24),
        ),
      ),
      backgroundColor: context.appThemeColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            GlassCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              shadows: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
              child: CupertinoSlidingSegmentedControl<int>(
                groupValue: _tabIndex,
                onValueChanged: (v) => setState(() => _tabIndex = v ?? 0),
                children: const {
                  0: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Notes'),
                  ),
                  1: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Bookmarks'),
                  ),
                },
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CupertinoActivityIndicator())
                  : _tabIndex == 0
                  ? _buildNotesList(
                      primary,
                      surface,
                      label,
                      secondaryLabel,
                      fillColor,
                    )
                  : _buildBookmarksList(
                      primary,
                      surface,
                      label,
                      secondaryLabel,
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
  ) {
    if (_notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.doc_text,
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
            CupertinoButton.filled(
              onPressed: () => _openNoteEditor(),
              child: const Text('Create Note'),
            ),
          ],
        ),
      );
    }
    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            80,
          ),
          itemCount: _notes.length,
          itemBuilder: (_, i) =>
              _noteCard(_notes[i], primary, surface, label, secondaryLabel),
        ),
      ],
    );
  }

  Widget _buildBookmarksList(
    Color primary,
    Color surface,
    Color label,
    Color secondaryLabel,
  ) {
    if (_bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.bookmark,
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
      itemCount: _bookmarks.length,
      itemBuilder: (_, i) =>
          _bookmarkCard(_bookmarks[i], primary, surface, label, secondaryLabel),
    );
  }

  Widget _noteCard(
    Note note,
    Color primary,
    Color surface,
    Color label,
    Color secondaryLabel,
  ) {
    return GlassCard(
      onTap: () => _openNoteEditor(note),
      padding: AppSpacing.cardPadding,
      shadows: [
        BoxShadow(
          color: CupertinoColors.black.withValues(alpha: 0.08),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: CupertinoColors.black.withValues(alpha: 0.1),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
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
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _deleteNote(note),
                  minimumSize: Size(0, 0),
                  child: Icon(
                    CupertinoIcons.delete,
                    size: AppIconSize.medium,
                    color: CupertinoColors.destructiveRed,
                  ),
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
    return GlassCard(
      onTap: () => _navigateToVerse(bookmark),
      padding: AppSpacing.cardPadding,
      shadows: [
        BoxShadow(
          color: CupertinoColors.black.withValues(alpha: 0.08),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: CupertinoColors.black.withValues(alpha: 0.1),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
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
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _deleteBookmark(bookmark),
                minimumSize: Size(0, 0),
                child: Icon(
                  CupertinoIcons.delete,
                  size: AppIconSize.medium,
                  color: CupertinoColors.destructiveRed,
                ),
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
