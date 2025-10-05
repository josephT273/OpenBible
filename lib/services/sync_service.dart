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
      note.id == null || _noteDatabase.deletedNoteIds.contains(note.id)
    ).toList();

    // Upload new notes
    for (final note in pendingNotes) {
      if (note.id == null) {
        // New note - upload to remote
        try {
          final insertData = {
            'title': note.title,
            'content': note.content,
            'verse': note.verse,
            'user_id': userId,
          };
          
          // Only add new fields if they exist in the database
          // For now, we'll store bookmarks locally only
          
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
          debugPrint('Failed to upload note: $e');
          // Don't rethrow - continue with other notes
        }
      }
    }

    // Upload updates to existing notes
    for (final note in localNotes) {
      if (note.id != null && !_noteDatabase.deletedNoteIds.contains(note.id)) {
        try {
          final updateData = {
            'title': note.title,
            'content': note.content,
            'verse': note.verse,
          };
          
          // Only update basic fields for now
          // Bookmarks will be stored locally only
          
          await _supabase
              .from('notes')
              .update(updateData)
              .eq('id', note.id!)
              .eq('user_id', userId);
        } catch (e) {
          debugPrint('Failed to update note: $e');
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

      await _noteDatabase.updateNotes(mergedNotes);
    } catch (e) {
      debugPrint('Failed to download remote changes: $e');
      // Don't rethrow - local notes will still be available
    }
  }

  Future<void> addNote(Note note) async {
    print('SyncService.addNote called with note: ${note.toJson()}');
    
    // If it's a bookmark, mark it as local-only for now
    final noteToAdd = note.isBookmark 
        ? note.copyWith(isLocalOnly: true)
        : note;
    
    print('Note to add (after processing): ${noteToAdd.toJson()}');
    
    _noteDatabase.addNote(noteToAdd);
    
    // Debug: Check notes after adding
    final allNotes = _noteDatabase.notes;
    final bookmarkCount = allNotes.where((n) => n.isBookmark).length;
    print('After adding to database - Total notes: ${allNotes.length}, Bookmarks: $bookmarkCount');
    
    notifyListeners(); // Notify listeners of the change
    
    // If online and not a bookmark, try to sync immediately
    if (_isOnline && !note.isBookmark) {
      await sync();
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