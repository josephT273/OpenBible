import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _myBox = Hive.box("NoteBox");
  NoteDatabase db = NoteDatabase();

  @override
  void initState() {
    super.initState();
    if (_myBox.get("notes") == null) {
      db.createInitialData();
    } else {
      db.loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NoteEditScreen()),
          );
          if (result != null && result is Map) {
            final content = result["content"] as String;
            final title = result["title"] as String;
            if (title.isEmpty && content.isEmpty) return;
            setState(() {
              db.addNote(
                Note(title: title, content: content, date: DateTime.now()),
              );
            });
          }
        },
        child: Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: db.notes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(db.notes[index].title),
            subtitle: Text(db.notes[index].content, maxLines: 1),
            leading: Icon(Icons.note),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                setState(() {
                  db.deleteNoteAt(index);
                });
              },
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NoteEditScreen(note: db.notes[index]),
                ),
              ).then((result) {
                if (result != null && result is Map) {
                  final content = result["content"] as String;
                  final title = result["title"] as String;
                  if (title.isEmpty && content.isEmpty) {
                    setState(() {
                      db.deleteNoteAt(index);
                    });
                    return;
                  }
                  setState(() {
                    db.notes[index].title = title;
                    db.notes[index].content = content;
                    db.updateNotes(db.notes);
                  });
                }
              });
            },
          );
        },
      ),
    );
  }
}
