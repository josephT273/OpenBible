import 'package:flutter/material.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';

enum _UnsavedNoteAction { cancel, discard, save }

class NoteEditScreen extends StatefulWidget {
  const NoteEditScreen({super.key, this.note});
  final Note? note;

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late final TextEditingController _contentController;
  late final String _initialContent;
  final FocusNode _focusNode = FocusNode();
  int? noteId;
  int? localId;
  String? verse;

  @override
  void initState() {
    super.initState();
    _initialContent = widget.note?.content ?? '';
    _contentController = TextEditingController(text: _initialContent);

    if (widget.note != null) {
      noteId = widget.note!.id;
      localId = widget.note!.localId;
      verse = widget.note!.verse;
    }
    _contentController.addListener(_onEdit);
  }

  void _onEdit() {
    // Rebuild for word count updates and PopScope canPop state.
    setState(() {});
  }

  bool get _hasUnsavedChanges {
    final current = _contentController.text;
    if (widget.note == null) {
      return current.trim().isNotEmpty;
    }
    return current != _initialContent;
  }

  Future<void> _handleBackAttempt() async {
    final action = await AppDialog.show<_UnsavedNoteAction>(
      context,
      title: const Text('Unsaved Changes'),
      content: const Text(
        'You have unsaved changes. Would you like to save or discard them?',
      ),
      actions: [
        AppDialogAction(
          onPressed: () => Navigator.pop(context, _UnsavedNoteAction.cancel),
          child: const Text('Cancel'),
        ),
        AppDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, _UnsavedNoteAction.discard),
          child: const Text('Discard'),
        ),
        AppDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context, _UnsavedNoteAction.save),
          child: const Text('Save'),
        ),
      ],
    );

    if (!mounted) return;
    if (action == _UnsavedNoteAction.save) {
      _save();
    } else if (action == _UnsavedNoteAction.discard) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _contentController.removeListener(_onEdit);
    _contentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _save() {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      Navigator.pop(context);
      return;
    }

    // Automatically derive the note title from the first non-empty line of content
    final firstLine = content
        .split('\n')
        .firstWhere((line) => line.trim().isNotEmpty, orElse: () => "Note")
        .trim();

    // Clean any leading bullet or symbols from the derived title
    final cleanTitle = firstLine
        .replaceAll(RegExp(r'^[•\-\*✓☐>\s\[\]xX]+'), '')
        .trim();
    final title = cleanTitle.isEmpty
        ? "Note"
        : (cleanTitle.length > 40
              ? '${cleanTitle.substring(0, 40)}...'
              : cleanTitle);

    Navigator.pop(context, {
      "content": content,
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

  void _insertText(String insert) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;

    final newText = text.replaceRange(start, end, insert);
    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
    _focusNode.requestFocus();
  }

  void _toggleLinePrefix(String prefix) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final cursor = selection.isValid ? selection.start : text.length;

    int lineStart = cursor == 0
        ? 0
        : text.lastIndexOf('\n', cursor > 0 ? cursor - 1 : 0);
    if (lineStart > 0 || (cursor > 0 && text.isNotEmpty && text[0] == '\n')) {
      lineStart += 1;
    } else {
      lineStart = 0;
    }

    int lineEnd = text.indexOf('\n', cursor);
    if (lineEnd == -1) lineEnd = text.length;

    final currentLine = text.substring(lineStart, lineEnd);
    String newLine;
    if (currentLine.startsWith(prefix)) {
      newLine = currentLine.substring(prefix.length);
    } else {
      final stripped = currentLine.replaceAll(
        RegExp(r'^(•\s*|☐\s*|✓\s*|-\s*)'),
        '',
      );
      newLine = '$prefix$stripped';
    }

    final newText = text.replaceRange(lineStart, lineEnd, newLine);
    final diff = newLine.length - currentLine.length;
    final newCursor = (cursor + diff).clamp(0, newText.length);

    _contentController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
    _focusNode.requestFocus();
  }

  void _insertCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dateString =
        '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}, ${now.year}';

    // Insert date on its own line if needed
    final text = _contentController.text;
    final selection = _contentController.selection;
    final cursor = selection.isValid ? selection.start : text.length;
    final prefix = (cursor > 0 && !text.endsWith('\n')) ? '\n' : '';
    _insertText('$prefix$dateString\n');
  }

  int get _wordCount {
    final text = _contentController.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).length;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appThemeColors;
    final primary = Theme.of(context).colorScheme.primary;

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackAttempt();
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppTopBar(
          titleText: widget.note != null ? "Edit Note" : "Note",
          actions: [
            if (_wordCount > 0)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.cardBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$_wordCount words',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.tonalIcon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text(
                  "Save",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Attached scripture reference pill
              if (widget.note?.verseReference != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.2),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.bookmark_added_rounded,
                        size: 16,
                        color: primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.note!.verseReference!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              // Main Seamless Writing Canvas
              Expanded(
                child: TextField(
                  controller: _contentController,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: "Start typing your note...",
                    hintStyle: TextStyle(
                      color: colors.textSecondary.withValues(alpha: 0.5),
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: colors.textPrimary,
                  ),
                ),
              ),

              // Clean Non-Technical Accessory Bar
              _buildAccessoryBar(colors, primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccessoryBar(AppThemeColors colors, Color primary) {
    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        border: Border(
          top: BorderSide(
            color: colors.divider.withValues(alpha: 0.25),
            width: 0.8,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          _toolButton(
            icon: Icons.format_list_bulleted_rounded,
            label: 'Bullet',
            tooltip: 'Bullet point',
            onTap: () => _toggleLinePrefix('• '),
            colors: colors,
          ),
          const SizedBox(width: 4),
          _toolButton(
            icon: Icons.check_box_outlined,
            label: 'Task',
            tooltip: 'Checklist task',
            onTap: () => _toggleLinePrefix('☐ '),
            colors: colors,
          ),
          const SizedBox(width: 4),
          _toolButton(
            icon: Icons.calendar_today_rounded,
            label: 'Date',
            tooltip: 'Insert date',
            onTap: _insertCurrentDate,
            colors: colors,
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              Icons.keyboard_hide_rounded,
              size: 20,
              color: colors.textSecondary,
            ),
            tooltip: 'Hide keyboard',
            onPressed: () => FocusScope.of(context).unfocus(),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required String tooltip,
    required VoidCallback onTap,
    required AppThemeColors colors,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: colors.textPrimary),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
