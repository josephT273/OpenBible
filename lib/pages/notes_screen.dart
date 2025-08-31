import 'dart:async';
import 'package:flutter/material.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final NoteDatabase db = NoteDatabase();
  final supabase = Supabase.instance.client;
  User? user;
  StreamSubscription? _noteSubscription;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _noteSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    await db.init();
    db.loadNotes();

    user = supabase.auth.currentUser;
    if (user != null) {
      await _loadNotesFromSupabase();
      _subscribeRealtime();
    }
    setState(() {});
  }

  void _subscribeRealtime() {
    _noteSubscription = supabase
        .from('notes')
        .stream(primaryKey: ['id'])
        .eq('user_id', user!.id)
        .listen((data) async {
          final remoteNotes = (data).map((e) {
            return Note(
              id: e['id'],
              title: e['title'] ?? '',
              content: e['content'] ?? '',
              verse: e['verse'] ?? '',
              userId: e['user_id'] ?? '',
              date: DateTime.parse(e['created_at']),
            );
          }).toList();

          remoteNotes.removeWhere((n) => db.deletedNoteIds.contains(n.id));

          await db.updateNotes(remoteNotes);
          setState(() {});
        });
  }

  Future<void> _syncLocalNotesToSupabase() async {
    if (user == null) return;

    if (db.deletedNoteIds.isNotEmpty) {
      await supabase.from('notes').delete().eq('id', db.deletedNoteIds);
      db.clearDeletedIds();
    }

    final unsyncedNotes = db.notes.where((n) => n.id == null).toList();

    if (unsyncedNotes.isNotEmpty) {
      for (var note in unsyncedNotes) {
        final response = await supabase.from('notes').insert({
          'title': note.title,
          'content': note.content,
          'verse': note.verse,
          'user_id': user!.id,
          'created_at': note.date.toIso8601String(),
        }).select();

        if (response.isNotEmpty) {
          note.id = response[0]['id'];
          note.userId = user!.id;
        }
      }
    }

    final data = await supabase
        .from('notes')
        .select()
        .eq('user_id', user!.id)
        .order('created_at', ascending: false);

    final remoteNotes = (data as List).map((e) {
      return Note(
        id: e['id'],
        title: e['title'] ?? '',
        content: e['content'] ?? '',
        verse: e['verse'],
        userId: e['user_id'],
        date: DateTime.parse(e['created_at']),
      );
    }).toList();

    await db.updateNotes(remoteNotes);
  }

  Future<void> _loadNotesFromSupabase() async {
    if (user == null) return;

    await _syncLocalNotesToSupabase();

    final data = await supabase
        .from('notes')
        .select()
        .eq('user_id', user!.id)
        .order('created_at', ascending: false);

    final remoteNotes = (data as List).map((e) {
      return Note(
        id: e['id'],
        title: e['title'] ?? '',
        content: e['content'] ?? '',
        verse: e['verse'],
        userId: e['user_id'],
        date: DateTime.parse(e['created_at']),
      );
    }).toList();

    await db.updateNotes(remoteNotes);
    setState(() {});
  }

  void _addOrUpdateLocalNote(Map<String, String> result, {int? index}) {
    final content = result["content"]!;
    final title = result["title"]!;
    if (title.isEmpty && content.isEmpty) return;

    setState(() {
      if (index != null) {
        db.notes[index].title = title;
        db.notes[index].content = content;
      } else {
        db.addNote(Note(title: title, content: content, date: DateTime.now()));
      }
      db.updateNotes(db.notes);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NoteEditScreen()),
          );
          if (result != null && result is Map<String, String>) {
            _addOrUpdateLocalNote(result);
          }
        },
        child: Icon(Icons.add),
      ),
      body: db.notes.isEmpty
          ? Center(child: Text("No notes yet"))
          : ListView.builder(
              itemCount: db.notes.length,
              itemBuilder: (context, index) {
                final note = db.notes[index];
                return ListTile(
                  title: Text(note.title),
                  subtitle: Text(note.content, maxLines: 1),
                  leading: Icon(Icons.note),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        final note = db.notes[index];
                        if (note.id != null) {
                          db.deletedNoteIds.add(note.id!);
                        }
                        db.deleteNoteAt(index);
                      });
                    },
                  ),
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoteEditScreen(note: note),
                      ),
                    );
                    if (result != null && result is Map<String, String>) {
                      _addOrUpdateLocalNote(result, index: index);
                    }
                  },
                );
              },
            ),
    );
  }
}
