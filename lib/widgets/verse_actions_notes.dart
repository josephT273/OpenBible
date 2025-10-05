import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/services/sync_service.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerseActionsNotes extends StatelessWidget {
  final String verseText;
  final String verseReference;
  final String book;
  final int chapter;
  final int verse;
  final VoidCallback? onBookmarkChanged;

  const VerseActionsNotes({
    super.key,
    required this.verseText,
    required this.verseReference,
    required this.book,
    required this.chapter,
    required this.verse,
    this.onBookmarkChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncService>(
      builder: (context, syncService, child) {
        final user = Supabase.instance.client.auth.currentUser;
        final notes = syncService.getNotes();
        final isBookmarked = _isVerseBookmarked(notes, verseReference);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Copy button
            IconButton(
              onPressed: () => _copyVerse(context),
              icon: const Icon(Icons.copy),
              tooltip: 'Copy verse',
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            
            // Share button
            IconButton(
              onPressed: () => _shareVerse(context),
              icon: const Icon(Icons.share),
              tooltip: 'Share verse',
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            
            // Bookmark button
            IconButton(
              onPressed: () => _toggleBookmark(context, syncService, user, isBookmarked, notes),
              icon: Icon(
                isBookmarked ? Icons.bookmark : Icons.bookmark_add_outlined,
              ),
              tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark verse',
              style: IconButton.styleFrom(
                foregroundColor: isBookmarked 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            
            // More options button
            PopupMenuButton<String>(
              onSelected: (value) => _handleMenuAction(context, value, syncService, user, notes),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'add_note',
                  child: const Row(
                    children: [
                      Icon(Icons.note_add),
                      SizedBox(width: 8),
                      Text('Add Note'),
                    ],
                  ),
                ),
                if (isBookmarked)
                  const PopupMenuItem(
                    value: 'remove_bookmark',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Remove Bookmark', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
              ],
              child: Icon(
                Icons.more_vert,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }

  bool _isVerseBookmarked(List<Note> notes, String verseReference) {
    return notes.any((note) => 
        note.isBookmark && 
        note.verseReference == verseReference);
  }

  Note? _getBookmarkNote(List<Note> notes, String verseReference) {
    try {
      return notes.firstWhere((note) => 
          note.isBookmark && 
          note.verseReference == verseReference);
    } catch (e) {
      return null;
    }
  }

  void _copyVerse(BuildContext context) {
    final text = '$verseText\n\n$verseReference';
    Clipboard.setData(ClipboardData(text: text));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Verse copied to clipboard'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _shareVerse(BuildContext context) {
    final text = '$verseText\n\n$verseReference';
    Share.share(text, subject: 'Bible Verse: $verseReference');
  }

  Future<void> _toggleBookmark(
    BuildContext context,
    SyncService syncService,
    User? user,
    bool isBookmarked,
    List<Note> notes,
  ) async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to bookmark verses'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (isBookmarked) {
      // Remove bookmark
      final bookmarkNote = _getBookmarkNote(notes, verseReference);
      if (bookmarkNote != null) {
        await syncService.deleteNote(bookmarkNote.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Bookmark removed'),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(
                bottom: MediaQuery.of(context).size.height - 100,
                left: 16,
                right: 16,
              ),
            ),
          );
        }
      }
    } else {
      // Add bookmark
      final bookmarkNote = Note(
        title: 'Bookmark: $verseReference',
        content: verseText,
        verse: verseText,
        verseReference: verseReference,
        book: book,
        chapter: chapter,
        verseNumber: verse,
        userId: user.id,
        date: DateTime.now(),
        lastModified: DateTime.now(),
        isLocalOnly: true,
        isBookmark: true,
      );
      
      print('Creating bookmark: ${bookmarkNote.toJson()}');
      await syncService.addNote(bookmarkNote);
      
      // Debug: Check if bookmark was added
      final allNotes = syncService.getNotes();
      final bookmarkCount = allNotes.where((note) => note.isBookmark).length;
      print('After adding bookmark - Total notes: ${allNotes.length}, Bookmarks: $bookmarkCount');
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Verse bookmarked'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).size.height - 100,
              left: 16,
              right: 16,
            ),
          ),
        );
      }
    }
    
    onBookmarkChanged?.call();
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    String action,
    SyncService syncService,
    User? user,
    List<Note> notes,
  ) async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to use this feature'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    switch (action) {
      case 'add_note':
        _showNoteDialog(context, syncService, user);
        break;
      case 'remove_bookmark':
        final bookmarkNote = _getBookmarkNote(notes, verseReference);
        if (bookmarkNote != null) {
          await syncService.deleteNote(bookmarkNote.id);
               if (context.mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(
                     content: const Text('Bookmark removed'),
                     duration: const Duration(seconds: 2),
                     behavior: SnackBarBehavior.floating,
                     margin: EdgeInsets.only(
                       bottom: MediaQuery.of(context).size.height - 100,
                       left: 16,
                       right: 16,
                     ),
                   ),
                 );
               }
        }
        break;
    }
    
    onBookmarkChanged?.call();
  }

  void _showNoteDialog(BuildContext context, SyncService syncService, User user) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Note for $verseReference'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add your thoughts about this verse...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: true,
                    onChanged: (value) {},
                  ),
                  const Text('Bookmark this verse'),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final note = Note(
                title: 'Note: $verseReference',
                content: controller.text.trim(),
                verse: verseText,
                verseReference: verseReference,
                book: book,
                chapter: chapter,
                verseNumber: verse,
                userId: user.id,
                date: DateTime.now(),
                lastModified: DateTime.now(),
                isLocalOnly: true,
                isBookmark: true,
              );
              
              await syncService.addNote(note);
                     if (context.mounted) {
                       Navigator.pop(context);
                       ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(
                           content: const Text('Note and bookmark saved'),
                           duration: const Duration(seconds: 2),
                           behavior: SnackBarBehavior.floating,
                           margin: EdgeInsets.only(
                             bottom: MediaQuery.of(context).size.height - 100,
                             left: 16,
                             right: 16,
                           ),
                         ),
                       );
                     }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
