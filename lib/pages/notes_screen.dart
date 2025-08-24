import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final List<Note> _notes = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, "/notes");
          if (result != null && result is Map) {
            final content = result["content"] as String;
            final title = result["title"] as String;
            if (title.isEmpty && content.isEmpty) return;
            setState(() {
              _notes.add(
                Note(title: title, content: content, date: DateTime.now()),
              );
            });
          }
        },
        child: Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: _notes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(_notes[index].title),
            subtitle: Text(_notes[index].content, maxLines: 1),
            leading: Icon(Icons.note),
            trailing: Icon(Icons.edit),
            onTap: () {
              // Handle note tap
            },
          );
        },
      ),
    );
  }
}
