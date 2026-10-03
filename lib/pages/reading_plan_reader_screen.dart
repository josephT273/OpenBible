import 'package:flutter/material.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class ReadingPlanReaderScreen extends StatefulWidget {
  final String planId;
  final String planName;
  final String book;
  final int chapter;

  const ReadingPlanReaderScreen({
    super.key,
    required this.planId,
    required this.planName,
    required this.book,
    required this.chapter,
  });

  @override
  State<ReadingPlanReaderScreen> createState() =>
      _ReadingPlanReaderScreenState();
}

class _ReadingPlanReaderScreenState extends State<ReadingPlanReaderScreen> {
  Future<BibleBook>? _future;
  bool _marked = false;
  String? _lastVersion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.watch<BibleProvider>();
    final versionId = provider.currentVersion?.file ?? 'KJV.sqlite';
    if (_lastVersion != versionId) {
      _lastVersion = versionId;
      _future = _loadBook(versionId);
    }
  }

  Future<BibleBook> _loadBook(String versionId) async {
    final bookId = await getBookId(widget.book, versionId);
    if (bookId == null) {
      return BibleBook(title: '', abbv: '', chapters: []);
    }
    return loadBibleBook(bookId, versionId);
  }

  void _autoMarkCompleted() {
    if (_marked) return;
    _marked = true;
    try {
      context
          .read<ReadingPlanProvider>()
          .markEntryCompleted(widget.planId, widget.book, widget.chapter);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
      appBar: AppTopBar(
        titleText: '${widget.book} ${widget.chapter}',
      ),
      body: SafeArea(
        child: FutureBuilder<BibleBook>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final book = snap.data;
            if (book == null || book.chapters.isEmpty) {
              return Center(
                child: Text(
                  'Could not load chapter',
                  style: TextStyle(color: secondaryLabel),
                ),
              );
            }
            final idx = (widget.chapter - 1)
                .clamp(0, book.chapters.length - 1);
            final chapter = book.chapters[idx];

            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _autoMarkCompleted(),
            );

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: chapter.verses.length,
              itemBuilder: (_, i) {
                final v = chapter.verses[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        margin: const EdgeInsets.only(top: 2, right: 8),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          v.verse,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          v.text.replaceAll(
                            RegExp(r'\{[HG]\d+\}'),
                            '',
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            color: label,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
