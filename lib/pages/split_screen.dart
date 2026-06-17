import 'package:flutter/cupertino.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:provider/provider.dart';

class SplitScreenReader extends StatefulWidget {
  final int? initialBook;
  final int? initialChapter;

  const SplitScreenReader({super.key, this.initialBook, this.initialChapter});

  @override
  State<SplitScreenReader> createState() => _SplitScreenReaderState();
}

class _SplitScreenReaderState extends State<SplitScreenReader> {
  bool _isVertical = false; // false = side by side, true = top/bottom

  int _chapter = 0;
  int _book = 0;

  String _versionA = '';
  Future<BibleBook>? _futureA;
  String _versionB = '';
  Future<BibleBook>? _futureB;

  double _flexA = 1;
  double _flexB = 1;

  @override
  void initState() {
    super.initState();

    final provider = context.read<BibleProvider>();

    final a = provider.getDefaultSplitA();
    final b = provider.getDefaultSplitB();

    _versionA = a.file;
    _versionB = b.file;

    _book = widget.initialBook ?? 0;
    _chapter = (widget.initialChapter ?? 1) - 1;

    _futureA = _load(_book, _versionA);
    _futureB = _load(_book, _versionB);
  }

  Future<BibleBook> _load(int book, String version) =>
      loadBibleBook(book, version);

  void _pickVersion(bool isA) {
    final provider = context.read<BibleProvider>();
    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Container(
        color: surface,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Select Version',
                  style: TextStyle(
                    fontSize: AppFontSize.title,
                    fontWeight: AppFontWeight.semibold,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              Container(height: 0.5, color: CupertinoColors.separator),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: ListView(
                  shrinkWrap: true,
                  children: provider.versions.map((v) {
                    final current = isA ? _versionA : _versionB;
                    final isSelected = v.file == current;
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        setState(() {
                          if (isA) {
                            _versionA = v.file;
                            _futureA = _load(_book, _versionA);
                          } else {
                            _versionB = v.file;
                            _futureB = _load(_book, _versionB);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md + 2,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? CupertinoIcons.checkmark_circle_fill
                                  : CupertinoIcons.circle,
                              color: isSelected ? primary : secondaryLabel,
                              size: AppIconSize.medium,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              v.name,
                              style: TextStyle(
                                fontSize: AppFontSize.body + 1,
                                color: label,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickBook(bool isA) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.books,
      arguments: {
        "bookFile": _book,
        "chapter": _chapter + 1,
        "versionId": isA ? _versionA : _versionB,
      },
    );

    if (result is! Map) return;

    final bookKey = result["bookFile"] as int;
    final chap = result["chapter"] as int;

    setState(() {
      _book = bookKey;
      _chapter = chap - 1;

      _futureA = _load(_book, _versionA);
      _futureB = _load(_book, _versionB);
    });
  }

  @override
  Widget build(BuildContext context) {
    final paneA = _buildPane(true);
    final paneB = _buildPane(false);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: const Icon(CupertinoIcons.back),
        ),
        middle: const Text('Split Reading'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => setState(() => _isVertical = !_isVertical),
          child: Icon(
            _isVertical
                ? CupertinoIcons.arrow_left_right
                : CupertinoIcons.arrow_up_down,
            color: CupertinoTheme.of(context).primaryColor,
            size: AppIconSize.medium + 2,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // MAIN CONTENT (split view)
            Expanded(
              child: _isVertical
                  ? Column(
                      children: [
                        Expanded(child: paneA),
                        Container(
                          height: 0.5,
                          color: CupertinoColors.separator,
                        ),
                        Expanded(child: paneB),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(flex: (_flexA * 1000).toInt(), child: paneA),

                        GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onHorizontalDragUpdate: (d) {
                            setState(() {
                              _flexA += d.delta.dx * 0.01;
                              _flexB -= d.delta.dx * 0.01;

                              _flexA = _flexA.clamp(0.3, 3);
                              _flexB = _flexB.clamp(0.3, 3);
                            });
                          },
                          child: Container(
                            width: 10,
                            color: CupertinoColors.separator.withValues(
                              alpha: 0.25,
                            ),
                            child: Center(
                              child: Container(
                                width: 3,
                                height: 40,
                                color: CupertinoColors.systemGrey3,
                              ),
                            ),
                          ),
                        ),

                        Expanded(flex: (_flexB * 1000).toInt(), child: paneB),
                      ],
                    ),
            ),

            Container(
              height: 50,
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: CupertinoColors.separator, width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    onPressed: _chapter > 0
                        ? () => setState(() => _chapter--)
                        : null,
                    child: const Icon(CupertinoIcons.chevron_left),
                  ),
                  Text(
                    'Chapter ${_chapter + 1}',
                    style: const TextStyle(fontSize: AppFontSize.caption + 1),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    onPressed: () => setState(() => _chapter++),
                    child: const Icon(CupertinoIcons.chevron_right),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPane(bool isA) {
    final future = isA ? _futureA : _futureB;
    final chapter = _chapter;
    final version = isA ? _versionA : _versionB;
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final fillColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);

    // Version label
    final versionLabel = version.replaceAll('.sqlite', '').toUpperCase();

    return Column(
      children: [
        // Pane header
        Container(
          height: 40,
          color: fillColor,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _pickBook(isA),
                  child: FutureBuilder<BibleBook>(
                    future: future,
                    builder: (_, snap) {
                      final title = snap.data?.title ?? '—';
                      final chap = chapter + 1;
                      return Text(
                        title.isEmpty ? 'Select Book' : '$title $chap',
                        style: TextStyle(
                          fontSize: AppFontSize.caption + 1,
                          fontWeight: AppFontWeight.semibold,
                          color: primary,
                          decoration: TextDecoration.none,
                        ),
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _pickVersion(isA),
                minimumSize: Size(30, 30),
                child: Text(
                  versionLabel,
                  style: TextStyle(
                    fontSize: AppFontSize.caption - 1,
                    color: primary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(height: 0.5, color: CupertinoColors.separator),
        Expanded(
          child: FutureBuilder<BibleBook>(
            future: future,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CupertinoActivityIndicator());
              }
              final book = snap.data;
              if (book == null || book.chapters.isEmpty) {
                return Center(
                  child: CupertinoButton(
                    onPressed: () => _pickBook(isA),
                    child: Text(
                      'Select a Bible',
                      style: TextStyle(
                        color: primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                );
              }
              final chap =
                  book.chapters[chapter.clamp(0, book.chapters.length - 1)];
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      itemCount: chap.verses.length,
                      itemBuilder: (_, i) {
                        final v = chap.verses[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${v.verse} ',
                                style: TextStyle(
                                  fontSize: AppFontSize.caption - 1,
                                  fontWeight: AppFontWeight.bold,
                                  color: primary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                                  style: TextStyle(
                                    fontSize: AppFontSize.caption + 1,
                                    color: label,
                                    height: 1.5,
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
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
