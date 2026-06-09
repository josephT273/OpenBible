import 'package:flutter/cupertino.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/verse_bookmark.dart';
import 'package:openbible/utils/app_routes.dart';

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
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final fillColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Notes')),
      child: SafeArea(
        child: Column(
          children: [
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
            Icon(CupertinoIcons.doc_text, size: 64, color: secondaryLabel),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: label,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to create your first note',
              style: TextStyle(
                fontSize: 15,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 24),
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: _notes.length,
          itemBuilder: (_, i) =>
              _noteCard(_notes[i], primary, surface, label, secondaryLabel),
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: CupertinoButton.filled(
            padding: const EdgeInsets.all(16),
            borderRadius: BorderRadius.circular(30),
            onPressed: () => _openNoteEditor(),
            child: const Icon(CupertinoIcons.add, size: 24),
          ),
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
            Icon(CupertinoIcons.bookmark, size: 64, color: secondaryLabel),
            const SizedBox(height: 16),
            Text(
              'No bookmarks yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: label,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Long press on a verse to bookmark it',
              style: TextStyle(
                fontSize: 15,
                color: secondaryLabel,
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
    return GestureDetector(
      onTap: () => _openNoteEditor(note),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: CupertinoColors.separator.withValues(alpha: 0.5),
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
                    size: 20,
                    color: CupertinoColors.destructiveRed,
                  ),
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
                color: label,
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
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CupertinoColors.separator.withValues(alpha: 0.5),
        ),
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
                        color: label,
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
                onPressed: () => _deleteBookmark(bookmark),
                minimumSize: Size(0, 0),
                child: Icon(
                  CupertinoIcons.delete,
                  size: 20,
                  color: CupertinoColors.destructiveRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            bookmark.verseText,
            style: TextStyle(
              fontSize: 15,
              color: label,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatDate(bookmark.dateAdded),
            style: TextStyle(
              fontSize: 13,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
