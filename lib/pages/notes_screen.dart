import 'package:flutter/cupertino.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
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
    final noteDb = NoteDatabase();
    final allNotes = noteDb.notes;
    final db = AppDatabase.instance;
    final allBookmarks = await db.getAllBookmarks();
    setState(() {
      _notes = allNotes.where((n) => !n.isBookmark).toList();
      _bookmarks = allBookmarks;
      _isLoading = false;
    });
  }

  Future<void> _addNote(Map<String, dynamic> result) async {
    final title = result["title"] as String? ?? "";
    final content = result["content"] as String? ?? "";
    final verse = result["verse"] as String?;
    final verseReference = result["verseReference"] as String?;
    final book = result["book"] as String?;
    final chapter = result["chapter"] as int?;
    final verseNumber = result["verseNumber"] as String?;

    if (title.isEmpty && content.isEmpty) return;

    final note = Note(
      title: title,
      content: content,
      verse: verse,
      verseReference: verseReference,
      book: book,
      chapter: chapter,
      verseNumber: verseNumber,
      date: DateTime.now(),
      isBookmark: false,
      isLocalOnly: true,
    );

    final noteDb = NoteDatabase();
    await noteDb.addNote(note);
    await _loadData();
  }

  Future<void> _deleteNote(Note note) async {
    final noteDb = NoteDatabase();
    await noteDb.deleteNoteById(note.id, note.localId);
    await _loadData();
  }

  Future<void> _deleteBookmark(VerseBookmark bookmark) async {
    final db = AppDatabase.instance;
    await db.deleteBookmark(bookmark);
    await _loadData();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) return "Today";
    if (difference.inDays == 1) return "Yesterday";
    if (difference.inDays < 7) return "${difference.inDays} days ago";
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Notes'),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Tab selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  ? _buildNotesList(isDark, primary, surface)
                  : _buildBookmarksList(isDark, primary, surface),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesList(bool isDark, Color primary, Color surface) {
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    if (_notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.doc_text, size: 64, color: onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: onSurface,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to create your first note',
              style: TextStyle(
                fontSize: 15,
                color: onSurfaceVariant,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 24),
            CupertinoButton.filled(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  CupertinoPageRoute(builder: (_) => const NoteEditScreen()),
                );
                if (result != null && result is Map<String, dynamic>) {
                  await _addNote(result);
                }
              },
              child: const Text('Create Note'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: _notes.length,
          itemBuilder: (context, index) {
            final note = _notes[index];
            return _buildNoteCard(note, isDark, primary, surface);
          },
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: CupertinoButton.filled(
            padding: const EdgeInsets.all(16),
            borderRadius: BorderRadius.circular(30),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                CupertinoPageRoute(builder: (_) => const NoteEditScreen()),
              );
              if (result != null && result is Map<String, dynamic>) {
                await _addNote(result);
              }
            },
            child: const Icon(CupertinoIcons.add, size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildBookmarksList(bool isDark, Color primary, Color surface) {
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    if (_bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.bookmark, size: 64, color: onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'No bookmarks yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: onSurface,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Long press on a verse to bookmark it',
              style: TextStyle(
                fontSize: 15,
                color: onSurfaceVariant,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = _bookmarks[index];
        return _buildBookmarkCard(bookmark, isDark, primary, surface);
      },
    );
  }

  Widget _buildNoteCard(Note note, bool isDark, Color primary, Color surface) {
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => NoteEditScreen(note: note)),
        );
        if (result != null && result is Map<String, dynamic>) {
          await _addNote(result);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CupertinoColors.separator.withValues(alpha: 0.5)),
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
                      fontWeight: FontWeight.bold,
                      color: onSurface,
                      decoration: TextDecoration.none,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minSize: 0,
                  onPressed: () => _deleteNote(note),
                  child: Icon(CupertinoIcons.delete, size: 20, color: kLightError),
                ),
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
            const SizedBox(height: 8),
            Text(
              note.content,
              style: TextStyle(
                fontSize: 15,
                color: onSurface,
                decoration: TextDecoration.none,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(note.lastModified),
              style: TextStyle(
                fontSize: 13,
                color: onSurfaceVariant,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarkCard(VerseBookmark bookmark, bool isDark, Color primary, Color surface) {
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CupertinoColors.separator.withValues(alpha: 0.5)),
      ),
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookmark.verseReference,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: onSurface,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    Text(
                      '${bookmark.book} ${bookmark.chapter}:${bookmark.verse}',
                      style: TextStyle(
                        fontSize: 13,
                        color: primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minSize: 0,
                onPressed: () => _deleteBookmark(bookmark),
                child: Icon(CupertinoIcons.delete, size: 20, color: kLightError),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            bookmark.verseText,
            style: TextStyle(
              fontSize: 15,
              color: onSurface,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatDate(bookmark.dateAdded),
            style: TextStyle(
              fontSize: 13,
              color: onSurfaceVariant,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
