import 'package:flutter/cupertino.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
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
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BibleProvider>();
    final versionId = provider.currentVersion?.file ?? 'KJV';
    _future = _loadBook(versionId);
  }

  Future<BibleBook> _loadBook(String versionId) async {
    final bookId = await getBookId(widget.book, versionId);
    if (bookId == null) {
      return BibleBook(title: '', abbv: '', chapters: []);
    }
    return loadBibleBook(bookId, versionId);
  }

  void _markCompletedAndGoBack() {
    if (_completed) {
      Navigator.pop(context);
      return;
    }
    context.read<ReadingPlanProvider>().markEntryCompleted(
      widget.planId,
      widget.book,
      widget.chapter,
    );
    setState(() => _completed = true);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return CupertinoPageScaffold(
      navigationBar: GlassNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
        middle: Text(
          '${widget.book} ${widget.chapter}',
          overflow: TextOverflow.ellipsis,
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _markCompletedAndGoBack,
          child: Icon(
            _completed
                ? CupertinoIcons.check_mark_circled_solid
                : CupertinoIcons.check_mark_circled,
            color: _completed ? CupertinoColors.systemGreen : primary,
          ),
        ),
      ),
      child: SafeArea(
        child: FutureBuilder<BibleBook>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CupertinoActivityIndicator());
            }
            final book = snap.data;
            if (book == null || book.chapters.isEmpty) {
              return Center(
                child: Text(
                  'Could not load chapter',
                  style: TextStyle(
                    color: secondaryLabel,
                    decoration: TextDecoration.none,
                  ),
                ),
              );
            }
            final idx = (widget.chapter - 1)
                .clamp(0, book.chapters.length - 1);
            final chapter = book.chapters[idx];

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: chapter.verses.length,
                    itemBuilder: (_, i) {
                      final v = chapter.verses[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${v.verse} ',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primary,
                                decoration: TextDecoration.none,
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
                                  height: 1.7,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: context.appThemeColors.divider,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: SafeArea(
                    top: false,
                    child: CupertinoButton.filled(
                      borderRadius: BorderRadius.circular(12),
                      onPressed: _markCompletedAndGoBack,
                      child: Text(
                        _completed
                            ? 'Go Back to Plan'
                            : 'Mark as Read & Go Back',
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
