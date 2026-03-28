import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';

class NoteEditScreen extends StatefulWidget {
  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
  final Note? note;
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  int? noteId;
  int? localId;
  String? verse;

  @override
  void initState() {
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      noteId = widget.note!.id;
      localId = widget.note!.localId;
      verse = widget.note!.verse;
    }
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String title = _titleController.text;
    String content = _contentController.text;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (title.isNotEmpty) {
              Navigator.pop(context, {
                "content": content,
                "title": title,
                "id": noteId,
                "localId": localId,
                "verse": verse,
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Error! Can't save empty note"),
                  showCloseIcon: true,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          },
          icon: Icon(Icons.save),
        ),
        title: Text(widget.note != null ? "Edit Note" : "Create Note"),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.cancel, color: Colors.red),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                autocorrect: true,
                keyboardType: TextInputType.text,
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: "Title",
                  border: InputBorder.none,
                ),
                textInputAction: TextInputAction.next,
              ),
              TextField(
                autocorrect: true,
                decoration: InputDecoration(
                  hintText: "Content",
                  border: InputBorder.none,
                ),
                keyboardType: TextInputType.multiline,
                controller: _contentController,
                maxLines: null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
