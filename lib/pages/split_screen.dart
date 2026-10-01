import 'package:flutter/material.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/tokens.dart';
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fontSettings = context.watch<FontSettingsProvider>();
    final effectiveFontSize = fontSettings.fontSize;
    final fontFamily = fontSettings.getFontFamily() ?? '';

    return Scaffold(
      backgroundColor: context.appThemeColors.background,
      appBar: AppTopBar(
        titleText: 'Split Reading',
        actions: [
          IconButton(
            onPressed: () => setState(() => _isVertical = !_isVertical),
            icon: Icon(
              _isVertical
                  ? Icons.view_column_rounded
                  : Icons.view_agenda_rounded,
              color: primary,
            ),
            tooltip: _isVertical ? 'Side-by-side view' : 'Stacked view',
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
                        Expanded(
                          child: _buildPane(
                            true,
                            primary,
                            label,
                            secondaryLabel,
                            effectiveFontSize,
                            fontFamily,
                          ),
                        ),
                        _buildDivider(true),
                        Expanded(
                          child: _buildPane(
                            false,
                            primary,
                            label,
                            secondaryLabel,
                            effectiveFontSize,
                            fontFamily,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          flex: (_flexA * 1000).toInt(),
                          child: _buildPane(
                            true,
                            primary,
                            label,
                            secondaryLabel,
                            effectiveFontSize,
                            fontFamily,
                          ),
                        ),
                        _buildDivider(false),
                        Expanded(
                          flex: (_flexB * 1000).toInt(),
                          child: _buildPane(
                            false,
                            primary,
                            label,
                            secondaryLabel,
                            effectiveFontSize,
                            fontFamily,
                          ),
                        ),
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
    final colorScheme = Theme.of(context).colorScheme;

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
          height: 16,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            border: Border.symmetric(
              horizontal: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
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
        width: 16,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          border: Border.symmetric(
            vertical: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
        ),
        child: Center(
          child: Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(Color primary, Color secondaryLabel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            tooltip: 'Previous Chapter',
            onPressed: _chapter > 0
                ? () => setState(() {
                      _chapter--;
                      _futureA = _load(_book, _versionA);
                      _futureB = _load(_book, _versionB);
                    })
                : null,
            icon: Icon(
              Icons.chevron_left_rounded,
              color: _chapter > 0
                  ? primary
                  : colorScheme.onSurface.withValues(alpha: 0.38),
            ),
          ),
          const Spacer(),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.surfaceContainerHigh,
              foregroundColor: colorScheme.onSurface,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.fullBr,
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
            ),
            onPressed: null,
            child: Text(
              'Chapter ${_chapter + 1}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            tooltip: 'Next Chapter',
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

  Widget _buildPane(
    bool isA,
    Color primary,
    Color label,
    Color secondaryLabel,
    double effectiveFontSize,
    String fontFamily,
  ) {
    final future = isA ? _futureA : _futureB;
    final chapter = _chapter;
    final version = isA ? _versionA : _versionB;
    final versionLabel = version.replaceAll('.sqlite', '').toUpperCase();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            border: Border(
              bottom: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ActionChip(
                    avatar: Icon(
                      Icons.auto_stories_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    label: FutureBuilder<BibleBook>(
                      future: future,
                      builder: (_, snap) {
                        final title = snap.data?.title ?? '\u2014';
                        final chap = chapter + 1;
                        return Text(
                          title.isEmpty ? 'Select Book' : '$title $chap',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                    backgroundColor: colorScheme.surfaceContainerHigh,
                    side: BorderSide(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                      width: 0.5,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _pickBook(isA),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              ActionChip(
                avatar: Icon(
                  Icons.menu_book_rounded,
                  size: 14,
                  color: colorScheme.primary,
                ),
                label: Text(
                  versionLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                backgroundColor: colorScheme.surfaceContainerHigh,
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  width: 0.5,
                ),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onPressed: () => _pickVersion(isA),
              ),
            ],
          ),
        ),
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
                  child: FilledButton.tonal(
                    onPressed: () => _pickBook(isA),
                    child: const Text('Select a Book'),
                  ),
                );
              }
              final chap =
                  book.chapters[chapter.clamp(0, book.chapters.length - 1)];
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.lg,
                ),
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
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            v.verse,
                            style: TextStyle(
                              fontSize: effectiveFontSize * 0.75,
                              fontWeight: AppFontWeight.bold,
                              color: primary,
                              fontFamily:
                                  fontFamily.isNotEmpty ? fontFamily : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            v.text.replaceAll(RegExp(r'\{[HG]\d+\}'), ''),
                            style: TextStyle(
                              fontSize: effectiveFontSize,
                              color: label,
                              height: 1.5,
                              fontFamily:
                                  fontFamily.isNotEmpty ? fontFamily : null,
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
      ],
    );
  }
}
