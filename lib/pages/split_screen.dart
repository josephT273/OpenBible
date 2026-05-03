import 'package:flutter/cupertino.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:provider/provider.dart';

class SplitScreenReader extends StatefulWidget {
  const SplitScreenReader({super.key});

  @override
  State<SplitScreenReader> createState() => _SplitScreenReaderState();
}

class _SplitScreenReaderState extends State<SplitScreenReader> {
  bool _isVertical = false; // false = side by side, true = top/bottom

  // Pane A
  String _bookA = '';
  int _chapterA = 0;
  String _versionA = '';
  Future<BibleBook>? _futureA;

  // Pane B
  String _bookB = '';
  int _chapterB = 0;
  String _versionB = '';
  Future<BibleBook>? _futureB;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BibleProvider>();
    _versionA = provider.currentVersion?.file ?? '';
    _versionB = provider.versions.length > 1
        ? provider.versions[1].file
        : _versionA;
    _futureA = _load(_bookA, _versionA);
    _futureB = _load(_bookB, _versionB);
  }

  Future<BibleBook> _load(String book, String version) =>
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
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Select Version',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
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
                            _futureA = _load(_bookA, _versionA);
                          } else {
                            _versionB = v.file;
                            _futureB = _load(_bookB, _versionB);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? CupertinoIcons.checkmark_circle_fill
                                  : CupertinoIcons.circle,
                              color: isSelected ? primary : secondaryLabel,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              v.name,
                              style: TextStyle(
                                fontSize: 16,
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
    final result = await Navigator.pushNamed(context, '/books');
    if (result != null && result is Map) {
      final bookKey = result["bookFile"] as String;
      final chap = result["chapter"] as int;
      final versionId = result["versionId"] as String;
      setState(() {
        if (isA) {
          _bookA = bookKey;
          _chapterA = chap - 1;
          _versionA = versionId;
          _futureA = _load(_bookA, _versionA);
        } else {
          _bookB = bookKey;
          _chapterB = chap - 1;
          _versionB = versionId;
          _futureB = _load(_bookB, _versionB);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;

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
            color: primary,
            size: 22,
          ),
        ),
      ),
      child: SafeArea(
        child: _isVertical
            ? Column(
                children: [
                  Expanded(child: paneA),
                  Container(height: 0.5, color: CupertinoColors.separator),
                  Expanded(child: paneB),
                ],
              )
            : Row(
                children: [
                  Expanded(child: paneA),
                  Container(width: 0.5, color: CupertinoColors.separator),
                  Expanded(child: paneB),
                ],
              ),
      ),
    );
  }

  Widget _buildPane(bool isA) {
    final future = isA ? _futureA : _futureB;
    final chapter = isA ? _chapterA : _chapterB;
    final version = isA ? _versionA : _versionB;
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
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
          padding: const EdgeInsets.symmetric(horizontal: 8),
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
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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
                child: Text(
                  versionLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: primary,
                    decoration: TextDecoration.none,
                  ),
                ),
                minimumSize: Size(30, 30),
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
                      padding: const EdgeInsets.all(8),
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
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: primary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                                  style: TextStyle(
                                    fontSize: 13,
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
                  // Chapter nav
                  Container(
                    height: 36,
                    color: CupertinoTheme.of(context).scaffoldBackgroundColor,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          onPressed: chapter > 0
                              ? () => setState(
                                  () => isA ? _chapterA-- : _chapterB--,
                                )
                              : null,
                          child: Icon(
                            CupertinoIcons.chevron_left,
                            size: 16,
                            color: chapter > 0 ? primary : secondaryLabel,
                          ),
                        ),
                        Text(
                          'Ch. ${chapter + 1}/${book.chapters.length}',
                          style: TextStyle(
                            fontSize: 11,
                            color: secondaryLabel,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          onPressed: chapter < book.chapters.length - 1
                              ? () => setState(
                                  () => isA ? _chapterA++ : _chapterB++,
                                )
                              : null,
                          child: Icon(
                            CupertinoIcons.chevron_right,
                            size: 16,
                            color: chapter < book.chapters.length - 1
                                ? primary
                                : secondaryLabel,
                          ),
                        ),
                      ],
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
