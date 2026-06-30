import 'package:flutter/cupertino.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/bible_class.dart';
import 'package:openbible/utils/services.dart';
import 'package:openbible/widgets/glass_bottom_sheet.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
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
    final primary = CupertinoTheme.of(context).primaryColor;
    final colors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final label = colors.textPrimary;
    final secondaryLabel = colors.textSecondary;

    GlassBottomSheet.show(
      context,
      title: 'Select Version',
      maxHeight: 300,
      child: ListView(
        shrinkWrap: true,
        children: provider.versions.map((v) {
          final current = isA ? _versionA : _versionB;
          final isSelected = v.file == current;
          return GestureDetector(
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
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return CupertinoPageScaffold(
      backgroundColor: context.appThemeColors.surface,
      navigationBar: GlassNavigationBar(
        middle: Text(
          'Split Reading',
          style: TextStyle(
            fontWeight: AppFontWeight.semibold,
            color: label,
            decoration: TextDecoration.none,
          ),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => setState(() => _isVertical = !_isVertical),
          child: Icon(
            _isVertical
                ? CupertinoIcons.square_split_2x1
                : CupertinoIcons.square_split_1x2,
            color: primary,
            size: AppIconSize.medium + 2,
          ),
        ),
      ),
      child: SafeArea(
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
      height: 50,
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
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            onPressed: _chapter > 0
                ? () => setState(() {
                      _chapter--;
                      _futureA = _load(_book, _versionA);
                      _futureB = _load(_book, _versionB);
                    })
                : null,
            child: Icon(
              CupertinoIcons.chevron_left,
              color: _chapter > 0 ? primary : secondaryLabel.withValues(alpha: 0.4),
            ),
          ),
          const Spacer(),
          Text(
            'Chapter ${_chapter + 1}',
            style: TextStyle(
              fontSize: AppFontSize.caption + 1,
              fontWeight: AppFontWeight.semibold,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          const Spacer(),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            onPressed: () => setState(() {
              _chapter++;
              _futureA = _load(_book, _versionA);
              _futureB = _load(_book, _versionB);
            }),
            child: Icon(
              CupertinoIcons.chevron_right,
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
          height: 38,
          color: surface,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _pickBook(isA),
                  child: FutureBuilder<BibleBook>(
                    future: future,
                    builder: (_, snap) {
                      final title = snap.data?.title ?? '\u2014';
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
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                onPressed: () => _pickVersion(isA),
                minimumSize: const Size(30, 30),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    versionLabel,
                    style: TextStyle(
                      fontSize: AppFontSize.caption - 1,
                      fontWeight: AppFontWeight.semibold,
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
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.xxl,
                ),
                itemCount: chap.verses.length,
                itemBuilder: (_, i) {
                  final v = chap.verses[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            v.verse,
                            style: TextStyle(
                              fontSize: AppFontSize.caption - 1,
                              fontWeight: AppFontWeight.bold,
                              color: primary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                                style: TextStyle(
                                  fontSize: AppFontSize.caption + 1,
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
