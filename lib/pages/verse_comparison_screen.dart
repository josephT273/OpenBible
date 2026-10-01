import 'package:flutter/material.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_top_bar.dart';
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
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppTopBar(
        titleText: '${widget.bookName} ${widget.chapter}:${widget.verseNumber}',
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _results.isEmpty
                ? Center(
                    child: Text(
                      'No downloaded versions found.',
                      style: TextStyle(color: secondaryLabel),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: _results.length,
                    itemBuilder: (_, i) {
                      final item = _results[i];
                      return AppCard(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.all(16),
                        borderRadius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item['version']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item['text']!,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.6,
                                color: label,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
