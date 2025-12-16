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
    return Scaffold(
      appBar: AppBar(title: Text(""), elevation: 0),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) {
            return;
          } else {
            Navigator.pop(context, {
              "content": _contentController.text,
              "title": _titleController.text,
              "id": noteId,
              "localId": localId,
              "verse": verse,
            });
          }
        },
        child: Padding(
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
      ),
    );
  }
}
