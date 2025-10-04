import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> notesCache = [];

  User? user;
  var stream;

  @override
  void initState() {
    super.initState();

    _initialize();
  }

  Future<void> _initialize() async {
    user = supabase.auth.currentUser;
    if (user != null) {
      stream = supabase
          .from("notes")
          .stream(primaryKey: ['id'])
          .eq('user_id', user!.id)
          .order('created_at', ascending: false);
    }
    setState(() {});
  }

  Future<void> deleteNote(int id) async {
    if (user == null) return;
    await supabase.from('notes').delete().eq('id', id).eq('user_id', user!.id);
    setState(() {});
  }

  Future<void> updateNote(Map<String, dynamic> result) async {
    if (user == null) return;

    final title = result["title"] ?? "";
    final content = result["content"] ?? "";
    final verse = result["verse"] ?? "";
    final id = result["id"]! as int;

    if (title.isEmpty && content.isEmpty) deleteNote(id);

    await supabase
        .from('notes')
        .update({'title': title, 'content': content, 'verse': verse})
        .eq('id', id)
        .select();

    setState(() {});
  }

  Future<void> addNote(Map<String, dynamic> result) async {
    if (user == null) return;

    final title = result["title"] ?? "";
    final content = result["content"] ?? "";
    final verse = result["verse"] ?? "";

    if (title.isEmpty && content.isEmpty) return;

    await supabase.from('notes').insert({
      'title': title,
      'content': content,
      'verse': verse,
      'user_id': user!.id,
    }).select();

    setState(() {});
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
          if (result != null && result is Map<String, dynamic>) {
            addNote(result);
          }
        },
        child: Icon(Icons.add),
      ),
      body: stream == null
          ? Center(child: Text("No notes found"))
          : StreamBuilder<List<Map<String, dynamic>>>(
              stream: stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.signal_wifi_connected_no_internet_4_rounded,
                        size: 100,
                      ),
                      Text(
                        "I think you forgot to enable your internet connection",
                      ),
                    ],
                  );
                }
                notesCache = snapshot.data ?? [];
                if (notesCache.isEmpty) {
                  return Center(child: Text("No notes yet"));
                }
                return ListView.builder(
                  itemCount: notesCache.length,
                  itemBuilder: (context, index) {
                    final note = notesCache[index];
                    return ListTile(
                      title: Text(note['title'] ?? ''),
                      subtitle: Text(note['content'] ?? '', maxLines: 1),
                      leading: Icon(Icons.note),
                      trailing: IconButton(
                        icon: Icon(Icons.delete),
                        color: Colors.red,
                        onPressed: () async {
                          await deleteNote(note['id']);
                          setState(() {
                            notesCache.removeAt(index); // update UI immediately
                          });
                        },
                      ),
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NoteEditScreen(
                              note: Note(
                                title: note['title'],
                                content: note['content'],
                                id: note["id"],
                                verse: note["verse"],
                                date: DateTime.parse(note['created_at']),
                              ),
                            ),
                          ),
                        );
                        if (result != null && result is Map<String, dynamic>) {
                          updateNote(result);
                        }
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
