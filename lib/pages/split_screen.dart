import 'package:flutter/material.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class SplitScreenReader extends StatefulWidget {
  final int? initialBook;
  final int? initialChapter;

  const SplitScreenReader({super.key, this.initialBook, this.initialChapter});

  @override
  State<SplitScreenReader> createState() => _SplitScreenReaderState();
}

class _SplitScreenReaderState extends State<SplitScreenReader> {
  bool _isVertical = false;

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
    final primary = Theme.of(context).colorScheme.primary;
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final label = colors.textPrimary;
    final secondaryLabel = colors.textSecondary;

    AppBottomSheet.show(
      context,
      title: 'Select Version',
      maxHeight: 320,
      child: ListView(
        shrinkWrap: true,
        children: provider.versions.map((v) {
          final current = isA ? _versionA : _versionB;
          final isSelected = v.file == current;
          return ListTile(
            leading: Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isSelected ? primary : secondaryLabel,
            ),
            title: Text(
              v.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: label,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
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
          );
        }).toList(),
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
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Scaffold(
      backgroundColor: context.appThemeColors.surface,
      appBar: AppTopBar(
        titleText: 'Split Reading',
        actions: [
          IconButton(
            onPressed: () => setState(() => _isVertical = !_isVertical),
            icon: Icon(
              _isVertical
                  ? Icons.view_agenda_outlined
                  : Icons.view_column_outlined,
              color: primary,
            ),
            tooltip: _isVertical ? 'Switch to side-by-side' : 'Switch to stacked',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _isVertical
                  ? Column(
                      children: [
                        Expanded(child: _buildPane(true, primary, label, secondaryLabel)),
                        _buildDivider(true),
                        Expanded(child: _buildPane(false, primary, label, secondaryLabel)),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(flex: (_flexA * 1000).toInt(), child: _buildPane(true, primary, label, secondaryLabel)),
                        _buildDivider(false),
                        Expanded(flex: (_flexB * 1000).toInt(), child: _buildPane(false, primary, label, secondaryLabel)),
                      ],
                    ),
            ),
            _buildBottomBar(primary, secondaryLabel),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(bool vertical) {
    final divider = context.appThemeColors.divider;
    final handle = context.appThemeColors.navBarInactive;

    if (vertical) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragUpdate: (d) {
          setState(() {
            _flexA += d.delta.dy * 0.01;
            _flexB -= d.delta.dy * 0.01;
            _flexA = _flexA.clamp(0.3, 3);
            _flexB = _flexB.clamp(0.3, 3);
          });
        },
        child: Container(
          height: 10,
          color: divider.withValues(alpha: 0.2),
          child: Center(
            child: Container(
              width: 40,
              height: 3,
              decoration: BoxDecoration(
                color: handle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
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
        color: divider.withValues(alpha: 0.2),
        child: Center(
          child: Container(
            width: 3,
            height: 40,
            decoration: BoxDecoration(
              color: handle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(Color primary, Color secondaryLabel) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        border: Border(
          top: BorderSide(
            color: context.appThemeColors.divider,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onPressed: _chapter > 0
                ? () => setState(() {
                      _chapter--;
                      _futureA = _load(_book, _versionA);
                      _futureB = _load(_book, _versionB);
                    })
                : null,
            icon: Icon(
              Icons.chevron_left_rounded,
              color: _chapter > 0 ? primary : secondaryLabel.withValues(alpha: 0.4),
            ),
          ),
          const Spacer(),
          Text(
            'Chapter ${_chapter + 1}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          const Spacer(),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onPressed: () => setState(() {
              _chapter++;
              _futureA = _load(_book, _versionA);
              _futureB = _load(_book, _versionB);
            }),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPane(bool isA, Color primary, Color label, Color secondaryLabel) {
    final future = isA ? _futureA : _futureB;
    final chapter = _chapter;
    final version = isA ? _versionA : _versionB;
    final versionLabel = version.replaceAll('.sqlite', '').toUpperCase();
    final surface = context.appThemeColors.surface;

    return Column(
      children: [
        Container(
          height: 44,
          color: surface,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickBook(isA),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: FutureBuilder<BibleBook>(
                      future: future,
                      builder: (_, snap) {
                        final title = snap.data?.title ?? '\u2014';
                        final chap = chapter + 1;
                        return Text(
                          title.isEmpty ? 'Select Book' : '$title $chap',
                          style: TextStyle(
                            fontSize: 14,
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
              ),
              InkWell(
                onTap: () => _pickVersion(isA),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    versionLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: primary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(height: 0.5, color: context.appThemeColors.divider),
        Expanded(
          child: FutureBuilder<BibleBook>(
            future: future,
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final book = snap.data;
              if (book == null || book.chapters.isEmpty) {
                return Center(
                  child: TextButton(
                    onPressed: () => _pickBook(isA),
                    child: Text(
                      'Select a Bible',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }
              final chap =
                  book.chapters[chapter.clamp(0, book.chapters.length - 1)];
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
                itemCount: chap.verses.length,
                itemBuilder: (_, i) {
                  final v = chap.verses[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            v.verse,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: primary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: label,
                                  height: 1.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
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
      ],
    );
  }
}
