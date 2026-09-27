import 'package:flutter/cupertino.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';

class NoteEditScreen extends StatefulWidget {
  const NoteEditScreen({super.key, this.note});
  final Note? note;

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  int? noteId;
  int? localId;
  String? verse;
  bool _hasEdited = false;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      noteId = widget.note!.id;
      localId = widget.note!.localId;
      verse = widget.note!.verse;
    }
    _titleController.addListener(_onEdit);
    _contentController.addListener(_onEdit);
  }

  void _onEdit() {
    if (!_hasEdited) setState(() => _hasEdited = true);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isNotEmpty) {
      Navigator.pop(context, {
        "content": _contentController.text.trim(),
        "title": title,
        "id": noteId,
        "localId": localId,
        "verse": verse,
        "verseReference": widget.note?.verseReference,
        "book": widget.note?.book,
        "chapter": widget.note?.chapter,
        "verseNumber": widget.note?.verseNumber,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = context.appThemeColors.cardBackground;

    return CupertinoPageScaffold(
      navigationBar: GlassNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.back),
        ),
        middle: Text(widget.note != null ? "Edit Note" : "New Note"),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: const Text("Save"),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CupertinoTextField(
                controller: _titleController,
                placeholder: "Title",
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(12),
                textInputAction: TextInputAction.next,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, decoration: TextDecoration.none),
                placeholderStyle: const TextStyle(fontSize: 18, decoration: TextDecoration.none),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: CupertinoTextField(
                  controller: _contentController,
                  placeholder: "Start writing...",
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(12),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(fontSize: 16, decoration: TextDecoration.none),
                  placeholderStyle: const TextStyle(fontSize: 16, decoration: TextDecoration.none),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
