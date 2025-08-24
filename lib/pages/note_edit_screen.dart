import 'package:flutter/material.dart';

class NoteEditScreen extends StatefulWidget {
  const NoteEditScreen({super.key});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(""), elevation: 0,),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) {
            return;
          } else {
            Navigator.pop(context, {
              "content": _contentController.text,
              "title": _titleController.text,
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
