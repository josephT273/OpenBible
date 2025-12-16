import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/services/sync_service.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final supabase = Supabase.instance.client;
  late SyncService _syncService;
  List<Note> _notes = [];
  bool _isLoading = true;

  User? user;

  @override
  void initState() {
    super.initState();
    _syncService = SyncService();
    _initialize();
  }

  Future<void> _initialize() async {
    user = supabase.auth.currentUser;
    if (user != null) {
      await _syncService.initialize();
      if (mounted) {
        _loadNotes();
      }
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _loadNotes() {
    if (mounted) {
      setState(() {
        _notes = _syncService.getNotes();
      });
    }
  }

  Future<void> deleteNote(Note note) async {
    if (user == null) return;
    await _syncService.deleteNote(note);
    if (mounted) {
      _loadNotes();
    }
  }

  Future<void> updateNote(Map<String, dynamic> result) async {
    if (user == null) return;

    final title = result["title"] ?? "";
    final content = result["content"] ?? "";
    final verse = result["verse"] ?? "";
    final id = result["id"] as int?;
    final localId = result["localId"] as int?;

    final existingNote = _notes.firstWhere((n) => n.localId == localId, orElse: () => _notes.firstWhere((n) => n.id == id));

    if (title.isEmpty && content.isEmpty) {
      await deleteNote(existingNote);
      return;
    }

    final note = existingNote.copyWith(
      title: title,
      content: content,
      verse: verse,
      lastModified: DateTime.now(),
    );

    await _syncService.updateNote(note);
    if (mounted) {
      _loadNotes();
    }
  }

  Future<void> addNote(Map<String, dynamic> result) async {
    if (user == null) return;

    final title = result["title"] ?? "";
    final content = result["content"] ?? "";
    final verse = result["verse"] ?? "";

    if (title.isEmpty && content.isEmpty) return;

    final note = Note(
      title: title,
      content: content,
      verse: verse,
      userId: user!.id,
      date: DateTime.now(),
      lastModified: DateTime.now(),
      isLocalOnly: true,
    );

    await _syncService.addNote(note);
    if (mounted) {
      _loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _syncService,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Notes'),
          actions: [
            Consumer<SyncService>(
              builder: (context, syncService, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Sync status indicator
                    Icon(
                      _getSyncStatusIcon(syncService.status),
                      color: _getSyncStatusColor(syncService.status),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    // Manual sync button
                    IconButton(
                      icon: const Icon(Icons.sync),
                      onPressed: syncService.isSyncing 
                          ? null 
                          : () async {
                              await syncService.forceSync();
                              if (mounted) {
                                _loadNotes();
                              }
                            },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NoteEditScreen()),
            );
            if (result != null && result is Map<String, dynamic>) {
              addNote(result);
            }
          },
          child: const Icon(Icons.add),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _notes.isEmpty
                ? const Center(child: Text("No notes yet"))
                : Consumer<SyncService>(
                    builder: (context, syncService, child) {
                      return Column(
                        children: [
                          // Sync status banner
                          if (syncService.status == SyncStatus.error)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              color: Colors.red.shade100,
                              child: Row(
                                children: [
                                  const Icon(Icons.error, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Sync error: ${syncService.lastError}',
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (!syncService.isOnline)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              color: Colors.orange.shade100,
                              child: Row(
                                children: [
                                  const Icon(Icons.wifi_off, color: Colors.orange),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Offline mode - changes will sync when online',
                                      style: TextStyle(color: Colors.orange.shade800),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          // Notes list
                          Expanded(
                            child: ListView.builder(
                              itemCount: _notes.length,
                              itemBuilder: (context, index) {
                                final note = _notes[index];
                                return ListTile(
                                  title: Text(note.title),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(note.content, maxLines: 1),
                                      if (note.isLocalOnly)
                                        Text(
                                          'Local only - will sync when online',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.orange.shade700,
                                          ),
                                        ),
                                    ],
                                  ),
                                  leading: Icon(
                                    note.isLocalOnly ? Icons.cloud_off : Icons.note,
                                    color: note.isLocalOnly ? Colors.orange : null,
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete),
                                    color: Colors.red,
                                    onPressed: () async {
                                      await deleteNote(note);
                                    },
                                  ),
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => NoteEditScreen(note: note),
                                      ),
                                    );
                                    if (result != null && result is Map<String, dynamic>) {
                                      updateNote(result);
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
      ),
    );
  }

  IconData _getSyncStatusIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.success:
        return Icons.check_circle;
      case SyncStatus.error:
        return Icons.error;
      case SyncStatus.offline:
        return Icons.wifi_off;
      case SyncStatus.idle:
        return Icons.cloud_done;
    }
  }

  Color _getSyncStatusColor(SyncStatus status) {
    switch (status) {
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.success:
        return Colors.green;
      case SyncStatus.error:
        return Colors.red;
      case SyncStatus.offline:
        return Colors.orange;
      case SyncStatus.idle:
        return Colors.grey;
    }
  }
}
