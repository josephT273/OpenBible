import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:openbible/providers/commentary_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';

class CommentaryPage extends StatefulWidget {
  final int bookId;
  final int chapter;
  final int verse;
  final String verseReference;

  const CommentaryPage({
    super.key,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.verseReference,
  });

  @override
  State<CommentaryPage> createState() => _CommentaryPageState();
}

class _CommentaryPageState extends State<CommentaryPage> {
  String? _selectedSource;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommentaryProvider>().loadForVerse(
        widget.bookId,
        widget.chapter,
        widget.verse,
      );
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
          'Commentary',
          style: TextStyle(
            fontWeight: AppFontWeight.semibold,
            color: label,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Consumer<CommentaryProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CupertinoActivityIndicator());
            }

            if (provider.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.exclamationmark_triangle,
                        size: AppIconSize.hero,
                        color: secondaryLabel,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSize.body,
                          color: secondaryLabel,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CupertinoButton.filled(
                        child: const Text('Open Study Resources'),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.studyResources,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: GlassCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      widget.verseReference,
                      style: TextStyle(
                        fontSize: AppFontSize.title,
                        fontWeight: AppFontWeight.semibold,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
                if (provider.availableSources.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _sourceChip('All', _selectedSource == null, () {
                            setState(() => _selectedSource = null);
                          }),
                          ...provider.availableSources.map((source) =>
                            _sourceChip(source, _selectedSource == source, () {
                              setState(() => _selectedSource = source);
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (provider.entries.isEmpty)
                  Expanded(
                    child: AppEmptyState(
                      icon: CupertinoIcons.doc_text,
                      title: 'No Commentary',
                      subtitle: 'No commentary available for this verse',
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        160,
                      ),
                      itemCount: _filteredEntries(provider).length,
                      itemBuilder: (context, index) {
                        final entry = _filteredEntries(provider)[index];
                        return GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: primary.withValues(alpha: 0.1),
                                      borderRadius: AppRadius.smBr,
                                    ),
                                    child: Center(
                                      child: Text(
                                        entry.fatherCode.isNotEmpty
                                            ? entry.fatherCode[0]
                                            : '?',
                                        style: TextStyle(
                                          fontSize: AppFontSize.body,
                                          fontWeight: AppFontWeight.bold,
                                          color: primary,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.fatherName,
                                          style: TextStyle(
                                            fontSize: AppFontSize.body,
                                            fontWeight: AppFontWeight.semibold,
                                            color: label,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                        if (entry.fatherDate != null)
                                          Text(
                                            '~${entry.fatherDate}',
                                            style: TextStyle(
                                              fontSize: AppFontSize.caption,
                                              color: secondaryLabel,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (entry.source != null &&
                                      entry.source!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primary.withValues(alpha: 0.08),
                                        borderRadius: AppRadius.xsBr,
                                      ),
                                      child: Text(
                                        entry.source!,
                                        style: TextStyle(
                                          fontSize: AppFontSize.micro,
                                          fontWeight: AppFontWeight.semibold,
                                          color: primary,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                entry.commentaryText,
                                style: TextStyle(
                                  fontSize: AppFontSize.body,
                                  color: label,
                                  height: 1.6,
                                  decoration: TextDecoration.none,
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
    );
  }

  List _filteredEntries(CommentaryProvider provider) {
    if (_selectedSource == null) return provider.entries;
    return provider.entries
        .where((e) => e.source == _selectedSource)
        .toList();
  }

  Widget _sourceChip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs + 2,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? CupertinoTheme.of(context).primaryColor.withValues(alpha: 0.15)
                : context.appThemeColors.cardBackground.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: context.appThemeColors.divider.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppFontSize.caption + 1,
              fontWeight: isSelected ? AppFontWeight.semibold : AppFontWeight.regular,
              color: isSelected
                  ? CupertinoTheme.of(context).primaryColor
                  : context.appThemeColors.textPrimary,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
