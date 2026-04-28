import 'package:flutter/cupertino.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:provider/provider.dart';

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
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text;
    final content = _contentController.text;
    if (title.isNotEmpty) {
      Navigator.pop(context, {
        "content": content,
        "title": title,
        "id": noteId,
        "localId": localId,
        "verse": verse,
      });
    } else {
      _showErrorToast("Can't save empty note");
    }
  }

  void _showErrorToast(String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 80,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? kDarkSurfaceVariant : kLightSurfaceVariant,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: kLightError,
                fontSize: 14,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), entry.remove);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: const Icon(CupertinoIcons.floppy_disk),
        ),
        middle: Text(widget.note != null ? "Edit Note" : "Create Note"),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.xmark_circle, color: CupertinoColors.destructiveRed),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                CupertinoTextField(
                  autocorrect: true,
                  keyboardType: TextInputType.text,
                  controller: _titleController,
                  placeholder: "Title",
                  decoration: null,
                  textInputAction: TextInputAction.next,
                  style: TextStyle(
                    color: onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                  placeholderStyle: TextStyle(
                    color: onSurfaceVariant,
                    fontSize: 18,
                    decoration: TextDecoration.none,
                  ),
                ),
                Container(height: 0.5, color: CupertinoColors.separator),
                CupertinoTextField(
                  autocorrect: true,
                  decoration: null,
                  placeholder: "Content",
                  keyboardType: TextInputType.multiline,
                  controller: _contentController,
                  maxLines: null,
                  style: TextStyle(
                    color: onSurface,
                    fontSize: 16,
                    decoration: TextDecoration.none,
                  ),
                  placeholderStyle: TextStyle(
                    color: onSurfaceVariant,
                    fontSize: 16,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
