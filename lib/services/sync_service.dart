import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/database/note_database.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  error,
  offline,
}

class SyncService extends ChangeNotifier {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;
  final NoteDatabase _noteDatabase = NoteDatabase();
  
  SyncStatus _status = SyncStatus.idle;
  String? _lastError;
  Timer? _syncTimer;
  bool _isOnline = true;
  
  // Getters
  SyncStatus get status => _status;
  String? get lastError => _lastError;
  bool get isOnline => _isOnline;
  bool get isSyncing => _status == SyncStatus.syncing;

  Future<void> initialize() async {
    await _noteDatabase.init();
    _startNetworkMonitoring();
    _startPeriodicSync();
    
    // Initial sync if online
    if (_isOnline) {
      await sync();
    }
  }

  void _startNetworkMonitoring() {
    // Listen to connectivity changes
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) async {
      final wasOnline = _isOnline;
      _isOnline = results.any((result) => result != ConnectivityResult.none);
      
      if (!wasOnline && _isOnline) {
        // Network came back online, trigger sync
        await sync();
      }
      
      if (_isOnline != wasOnline) {
        notifyListeners();
      }
    });
  }

  void _startPeriodicSync() {
    // Sync every 5 minutes when online
    _syncTimer = Timer.periodic(Duration(minutes: 5), (timer) async {
      if (_isOnline && _status != SyncStatus.syncing) {
        await sync();
      }
    });
  }

  Future<void> sync() async {
    if (!_isOnline) {
      _status = SyncStatus.offline;
      notifyListeners();
      return;
    }

    if (_status == SyncStatus.syncing) return;

    _status = SyncStatus.syncing;
    _lastError = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Load local notes
      _noteDatabase.loadNotes();
      
      // Sync strategy: 
      // 1. Upload local changes to remote
      // 2. Download remote changes to local
      // 3. Handle conflicts (remote wins for now)
      
      await _uploadLocalChanges(user.id);
      await _downloadRemoteChanges(user.id);
      
      _status = SyncStatus.success;
      notifyListeners();
      
    } catch (e) {
      // Check if it's a network connectivity error
      if (e.toString().contains('SocketException') || 
          e.toString().contains('Failed host lookup') ||
          e.toString().contains('AuthRetryableFetchException')) {
        _status = SyncStatus.offline;
        _lastError = 'Network connection failed. Working in offline mode.';
      } else {
        _status = SyncStatus.error;
        _lastError = e.toString();
      }
      notifyListeners();
      debugPrint('Sync error: $e');
    }
  }

  Future<void> _uploadLocalChanges(String userId) async {
    final localNotes = _noteDatabase.notes;
    final pendingNotes = localNotes.where((note) => 
      note.id == null || note.isLocalOnly
    ).toList();

    // Upload new notes and local-only notes
    for (final note in pendingNotes) {
      if (note.id == null || note.isLocalOnly) {
        // New note or local-only note - upload to remote
        try {
          // First try with all fields including bookmark fields
          Map<String, dynamic> insertData = {
            'title': note.title,
            'content': note.content,
            'verse': note.verse,
            'user_id': userId,
          };
          
          // Add optional fields if they exist
          if (note.verseReference != null) insertData['verse_reference'] = note.verseReference;
          if (note.book != null) insertData['book'] = note.book;
          if (note.chapter != null) insertData['chapter'] = note.chapter;
          if (note.verseNumber != null) insertData['verse_number'] = note.verseNumber;
          if (note.isBookmark) insertData['is_bookmark'] = note.isBookmark;
          
          print('Attempting to upload note with data: $insertData');
          
          final response = await _supabase
              .from('notes')
              .insert(insertData)
              .select()
              .single();

          // Update local note with remote ID
          final updatedNote = Note(
            id: response['id'],
            title: note.title,
            content: note.content,
            verse: note.verse,
            verseReference: note.verseReference,
            book: note.book,
            chapter: note.chapter,
            verseNumber: note.verseNumber,
            isBookmark: note.isBookmark,
            userId: userId,
            date: note.date,
            lastModified: note.lastModified,
            isLocalOnly: false,
          );

          final index = localNotes.indexOf(note);
          if (index != -1) {
            localNotes[index] = updatedNote;
          }
        } catch (e) {
          debugPrint('Failed to upload note with bookmark fields: $e');
          print('Error details: ${e.toString()}');
          
          // Fallback: Try uploading without bookmark fields
          try {
            final fallbackData = {
              'title': note.title,
              'content': note.content,
              'verse': note.verse,
              'user_id': userId,
            };
            
            print('Attempting fallback upload without bookmark fields: $fallbackData');
            
            final response = await _supabase
                .from('notes')
                .insert(fallbackData)
                .select()
                .single();

            // Update local note with remote ID but keep bookmark status local
            final updatedNote = Note(
              id: response['id'],
              title: note.title,
              content: note.content,
              verse: note.verse,
              verseReference: note.verseReference,
              book: note.book,
              chapter: note.chapter,
              verseNumber: note.verseNumber,
              isBookmark: note.isBookmark, // Keep bookmark status local
              userId: userId,
              date: note.date,
              lastModified: note.lastModified,
              isLocalOnly: note.isBookmark, // Keep as local-only if it's a bookmark
            );

            final index = localNotes.indexOf(note);
            if (index != -1) {
              localNotes[index] = updatedNote;
            }
            
            print('Successfully uploaded note without bookmark fields');
          } catch (fallbackError) {
            debugPrint('Failed to upload note even without bookmark fields: $fallbackError');
            print('Fallback error details: ${fallbackError.toString()}');
          }
        }
      }
    }

    // Upload updates to existing notes
    for (final note in localNotes) {
      if (note.id != null && !_noteDatabase.deletedNoteIds.contains(note.id)) {
        try {
          Map<String, dynamic> updateData = {
            'title': note.title,
            'content': note.content,
            'verse': note.verse,
          };
          
          // Add optional fields if they exist
          if (note.verseReference != null) updateData['verse_reference'] = note.verseReference;
          if (note.book != null) updateData['book'] = note.book;
          if (note.chapter != null) updateData['chapter'] = note.chapter;
          if (note.verseNumber != null) updateData['verse_number'] = note.verseNumber;
          if (note.isBookmark) updateData['is_bookmark'] = note.isBookmark;
          
          await _supabase
              .from('notes')
              .update(updateData)
              .eq('id', note.id!)
              .eq('user_id', userId);
        } catch (e) {
          debugPrint('Failed to update note: $e');
          print('Update error details: ${e.toString()}');
          // Don't rethrow - continue with other notes
        }
      }
    }

    // Delete notes that were marked for deletion
    for (final deletedId in _noteDatabase.deletedNoteIds) {
      try {
        await _supabase
            .from('notes')
            .delete()
            .eq('id', deletedId)
            .eq('user_id', userId);
      } catch (e) {
        debugPrint('Failed to delete note: $e');
        // Don't rethrow - continue with other deletions
      }
    }

    // Clear deleted IDs after successful upload
    await _noteDatabase.clearDeletedIds();
    await _noteDatabase.updateNotes(localNotes);
  }

  Future<void> _downloadRemoteChanges(String userId) async {
    try {
      final response = await _supabase
          .from('notes')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final remoteNotes = response
          .map((json) {
            try {
              return Note.fromJson(json);
            } catch (e) {
              debugPrint('Failed to parse note: $e');
              // Return a basic note if parsing fails
              return Note(
                id: json['id'],
                title: json['title'] ?? 'Unknown',
                content: json['content'] ?? '',
                verse: json['verse'],
                verseReference: json['verse_reference'],
                book: json['book'],
                chapter: json['chapter'] != null ? int.tryParse(json['chapter'].toString()) : null,
                verseNumber: json['verse_number'] != null ? int.tryParse(json['verse_number'].toString()) : null,
                isBookmark: json['is_bookmark'] == true || json['is_bookmark']?.toString() == 'true',
                userId: json['user_id'],
                date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
                lastModified: DateTime.tryParse(json['last_modified'] ?? '') ?? DateTime.now(),
                isLocalOnly: false,
              );
            }
          })
          .toList();

      // Merge remote notes with local notes
      final localNotes = _noteDatabase.notes;
      final mergedNotes = <Note>[];

      // Add all remote notes (remote wins for conflicts)
      for (final remoteNote in remoteNotes) {
        mergedNotes.add(remoteNote);
      }

      // Add local notes that don't exist remotely (new local notes)
      for (final localNote in localNotes) {
        if (localNote.id == null) {
          mergedNotes.add(localNote);
        }
      }

      // Preserve local bookmarks that might have been overwritten by remote sync
      // This handles the case where remote database doesn't have is_bookmark field yet
      for (final localNote in localNotes) {
        if (localNote.isBookmark && localNote.id != null) {
          // Find if this note exists in merged notes
          final existingIndex = mergedNotes.indexWhere((note) => note.id == localNote.id);
          if (existingIndex != -1) {
            // Update the existing note to preserve bookmark status
            final existingNote = mergedNotes[existingIndex];
            if (!existingNote.isBookmark) {
              mergedNotes[existingIndex] = existingNote.copyWith(
                isBookmark: true,
                verseReference: localNote.verseReference,
                book: localNote.book,
                chapter: localNote.chapter,
                verseNumber: localNote.verseNumber,
              );
            }
          }
        }
      }

      // Debug: Print merged notes to see bookmark status
      print('Merged notes after sync: ${mergedNotes.length}');
      for (int i = 0; i < mergedNotes.length; i++) {
        final note = mergedNotes[i];
        print('Merged Note $i: title="${note.title}", isBookmark=${note.isBookmark}, verseReference="${note.verseReference}"');
      }

      await _noteDatabase.updateNotes(mergedNotes);
    } catch (e) {
      debugPrint('Failed to download remote changes: $e');
      // Don't rethrow - local notes will still be available
    }
  }

  Future<void> addNote(Note note) async {
    print('SyncService.addNote called with note: ${note.toJson()}');
    
    // Mark as local-only if it doesn't have an ID yet
    final noteToAdd = note.id == null 
        ? note.copyWith(isLocalOnly: true)
        : note;
    
    print('Note to add (after processing): ${noteToAdd.toJson()}');
    
    _noteDatabase.addNote(noteToAdd);
    
    // Debug: Check notes after adding
    final allNotes = _noteDatabase.notes;
    final bookmarkCount = allNotes.where((n) => n.isBookmark).length;
    print('After adding to database - Total notes: ${allNotes.length}, Bookmarks: $bookmarkCount');
    
    notifyListeners(); // Notify listeners of the change
    
    // For bookmarks, delay sync to allow local persistence
    // This prevents immediate sync from overwriting bookmark data
    if (_isOnline) {
      if (note.isBookmark) {
        // Delay sync for bookmarks to ensure local data persists
        Future.delayed(const Duration(seconds: 2), () async {
          if (_isOnline) {
            await sync();
          }
        });
      } else {
        // Sync immediately for regular notes
        await sync();
      }
    }
  }

  Future<void> updateNote(Note note) async {
    final index = _noteDatabase.notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _noteDatabase.notes[index] = note;
      await _noteDatabase.updateNotes(_noteDatabase.notes);
      notifyListeners(); // Notify listeners of the change
      
      // If online, try to sync immediately
      if (_isOnline) {
        await sync();
      }
    }
  }

  Future<void> deleteNote(int? id) async {
    if (id != null) {
      _noteDatabase.deleteNoteById(id);
      notifyListeners(); // Notify listeners of the change
      
      // If online, try to sync immediately
      if (_isOnline) {
        await sync();
      }
    }
  }

  List<Note> getNotes() {
    _noteDatabase.loadNotes();
    final notes = _noteDatabase.notes;
    print('SyncService.getNotes(): Returning ${notes.length} notes');
    for (int i = 0; i < notes.length; i++) {
      final note = notes[i];
      print('SyncService Note $i: title="${note.title}", isBookmark=${note.isBookmark}, verseReference="${note.verseReference}"');
    }
    return notes;
  }

  Future<void> forceSync() async {
    await sync();
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }
}