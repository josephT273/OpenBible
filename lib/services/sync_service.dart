import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:openbible/models/notes.dart' as note_model;
import 'package:openbible/database/note_database.dart';

enum SyncStatus { idle, syncing, success, error, offline }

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

  SyncStatus get status => _status;
  String? get lastError => _lastError;
  bool get isOnline => _isOnline;
  bool get isSyncing => _status == SyncStatus.syncing;

  Future<void> initialize() async {
    await _noteDatabase.init();
    await _checkInitialConnectivity();
    _startNetworkMonitoring();
    _startPeriodicSync();

    if (_isOnline) {
      await sync();
    }
  }
  
  Future<void> _checkInitialConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    _isOnline = connectivityResult.contains(ConnectivityResult.mobile) ||
        connectivityResult.contains(ConnectivityResult.wifi);
  }


  void _startNetworkMonitoring() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final isNowOnline = results.any((r) => r != ConnectivityResult.none);
      if (_isOnline != isNowOnline) {
        _isOnline = isNowOnline;
        if (_isOnline) {
          sync();
        }
        notifyListeners();
      }
    });
  }

  void _startPeriodicSync() {
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (_isOnline && !isSyncing) {
        sync();
      }
    });
  }

  Future<void> sync() async {
    if (isSyncing || !_isOnline) return;

    _status = SyncStatus.syncing;
    _lastError = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _noteDatabase.loadNotes();

      await _uploadLocalChanges(user.id);
      await _downloadRemoteChanges(user.id);

      _status = SyncStatus.success;
    } catch (e) {
      _status = SyncStatus.error;
      _lastError = e.toString();
      debugPrint('Sync error: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> _uploadLocalChanges(String userId) async {
    // 1. Delete notes marked for deletion
    final deletedIds = List<int>.from(_noteDatabase.deletedNoteIds);
    for (final noteId in deletedIds) {
      await _supabase.from('notes').delete().eq('id', noteId);
    }
    await _noteDatabase.clearDeletedIds();

    // 2. Upload new and updated notes
    final pendingNotes = _noteDatabase.getPendingSyncNotes();
    for (var note in pendingNotes) {
      final noteData = note.toJson();
      noteData.remove('id'); // Do not send local id
      noteData['user_id'] = userId;

      if (note.id == null) { // New note
        final response = await _supabase.from('notes').insert(noteData).select().single();
        // Update local note with remote ID
        await _noteDatabase.updateNote(note.copyWith(
          id: response['id'],
          isLocalOnly: false,
        ));
      } else { // Existing note that was updated locally
        await _supabase.from('notes').update(noteData).eq('id', note.id!);
      }
    }
     await _noteDatabase.loadNotes();
  }

  Future<void> _downloadRemoteChanges(String userId) async {
    final response = await _supabase.from('notes').select().eq('user_id', userId);

    final remoteNotes = response.map((json) => note_model.Note.fromJson(json)).toList();
    
    await _noteDatabase.loadNotes();
    final localNotes = _noteDatabase.notes;

    // Simple merge: remote wins
    for (final remoteNote in remoteNotes) {
      final localIndex = localNotes.indexWhere((n) => n.id == remoteNote.id);
      if (localIndex != -1) {
        // Update if remote is newer
        final localNote = localNotes[localIndex];
        if (remoteNote.lastModified.isAfter(localNote.lastModified)) {
          await _noteDatabase.updateNote(remoteNote.copyWith(localId: localNote.localId));
        }
      } else {
        // New remote note, add locally
        await _noteDatabase.addNote(remoteNote);
      }
    }

    // Optional: Prune local notes that are no longer on the server
    for (final localNote in localNotes) {
      if (localNote.id != null && !remoteNotes.any((rn) => rn.id == localNote.id)) {
        await _noteDatabase.deleteNoteById(null, localNote.localId);
      }
    }
     await _noteDatabase.loadNotes();
  }

  Future<void> addNote(note_model.Note note) async {
    await _noteDatabase.addNote(note);
    notifyListeners();
    if (_isOnline) await sync();
  }

  Future<void> updateNote(note_model.Note note) async {
    await _noteDatabase.updateNote(note);
    notifyListeners();
    if (_isOnline) await sync();
  }

  Future<void> deleteNote(note_model.Note note) async {
    await _noteDatabase.deleteNoteById(note.id, note.localId);
    notifyListeners();
    if (_isOnline) await sync();
  }

  List<note_model.Note> getNotes() {
    return _noteDatabase.notes;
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
