import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:openbible/models/cross_reference.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/cross_reference_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';

class CrossReferencePage extends StatefulWidget {
  final int bookId;
  final int chapter;
  final int verse;
  final String verseReference;

  const CrossReferencePage({
    super.key,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.verseReference,
  });

  @override
  State<CrossReferencePage> createState() => _CrossReferencePageState();
}
class _CrossReferencePageState extends State<CrossReferencePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CrossReferenceProvider>().loadForVerse(
        widget.bookId,
        widget.chapter,
        widget.verse,
      );
    });
  }

  void _navigateToRef(ParsedReference ref) {
    final provider = context.read<BibleProvider>();
    provider.triggerNavigation(
      ref.bookId,
      ref.chapter,
      '${ref.verse}',
    );
    Navigator.pop(context);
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
          'Cross References',
          style: TextStyle(
            fontWeight: AppFontWeight.semibold,
            color: label,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Consumer<CrossReferenceProvider>(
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

            final targets = provider.currentRef?.targets ?? [];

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.verseReference,
                          style: TextStyle(
                            fontSize: AppFontSize.title,
                            fontWeight: AppFontWeight.semibold,
                            color: label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            '${targets.length} references',
                            style: TextStyle(
                              fontSize: AppFontSize.caption + 1,
                              color: provider.currentRef != null ? primary : secondaryLabel,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (targets.isEmpty)
                  Expanded(
                    child: AppEmptyState(
                      icon: CupertinoIcons.link,
                      title: 'No Cross References',
                      subtitle: 'No cross references found for this verse',
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        160,
                      ),
                      itemCount: targets.length,
                      itemBuilder: (context, index) {
                        final ref = targets[index];
                        return GlassCard(
                          onTap: () => _navigateToRef(ref),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.link,
                                    size: AppIconSize.small + 2,
                                    color: primary,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Text(
                                      ref.display,
                                      style: TextStyle(
                                        fontSize: AppFontSize.body,
                                        fontWeight: AppFontWeight.semibold,
                                        color: label,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    CupertinoIcons.chevron_right,
                                    size: AppIconSize.small,
                                    color: secondaryLabel,
                                  ),
                                ],
                              ),
                              if (ref.text != null && ref.text!.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Padding(
                                  padding: const EdgeInsets.only(left: AppIconSize.small + 2 + AppSpacing.md),
                                  child: Text(
                                    ref.text!,
                                    style: TextStyle(
                                      fontSize: AppFontSize.caption,
                                      color: secondaryLabel,
                                      height: 1.4,
                                      decoration: TextDecoration.none,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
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
}
