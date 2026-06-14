import 'package:flutter/cupertino.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/utils/services.dart';
import 'package:provider/provider.dart';

class VerseComparisonScreen extends StatefulWidget {
  final String bookName;
  final int bookId;
  final int chapter;
  final String verseNumber;

  const VerseComparisonScreen({
    super.key,
    required this.bookName,
    required this.bookId,
    required this.chapter,
    required this.verseNumber,
  });

  @override
  State<VerseComparisonScreen> createState() => _VerseComparisonScreenState();
}

class _VerseComparisonScreenState extends State<VerseComparisonScreen> {
  List<Map<String, String>> _results = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final versions = context.read<BibleProvider>().versions;
    if (versions.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final results = <Map<String, String>>[];
    final verseNumbers = widget.verseNumber
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    for (final v in versions) {
      try {
        final book = await loadBibleBook(widget.bookId, v.file);
        if (book.chapters.isEmpty) continue;
        final chapIdx = widget.chapter - 1;
        if (chapIdx < 0 || chapIdx >= book.chapters.length) continue;
        final chapter = book.chapters[chapIdx];
        final texts = verseNumbers.map((vn) {
          final verseObj = chapter.verses.where((vv) => vv.verse == vn).firstOrNull;
          return verseObj?.text ?? '';
        }).where((t) => t.isNotEmpty).join(' ');
        if (texts.isEmpty) continue;
        results.add({'version': v.name, 'text': texts});
      } catch (_) {}
    }

    if (mounted) setState(() { _results = results; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final primary = CupertinoTheme.of(context).primaryColor;
    final fillColor = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('${widget.bookName} ${widget.chapter}:${widget.verseNumber}'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.back),
        ),
      ),
      child: SafeArea(
        child: _isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : _results.isEmpty
                ? Center(
                    child: Text('No downloaded versions found.',
                        style: TextStyle(color: secondaryLabel, decoration: TextDecoration.none)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final item = _results[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(item['version']!,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                                      color: primary, decoration: TextDecoration.none)),
                            ),
                            const SizedBox(height: 8),
                            Text(item['text']!,
                                style: TextStyle(fontSize: 16, height: 1.6,
                                    color: label, decoration: TextDecoration.none)),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
