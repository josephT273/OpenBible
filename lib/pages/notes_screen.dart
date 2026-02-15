import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/pages/note_edit_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> addNote(Map<String, dynamic> result) async {
    final title = result["title"] ?? "";
    final content = result["content"] ?? "";
    final verse = result["verse"] ?? "";

    if (title.isEmpty && content.isEmpty) return;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Notes')),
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
      body: const Center(child: CircularProgressIndicator()),
    );
  }
}
