import 'package:flutter/cupertino.dart';
import 'package:openbible/providers/strong_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:openbible/widgets/glass_search_bar.dart';
import 'package:provider/provider.dart';

class StrongPage extends StatefulWidget {
  const StrongPage({super.key});

  @override
  State<StrongPage> createState() => _StrongPageState();
}

class _StrongPageState extends State<StrongPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<StrongProvider>().search(query);
  }

  void _navigateToDetail(String strongsId) {
    Navigator.pushNamed(
      context,
      AppRoutes.strongDetail,
      arguments: {'strongsId': strongsId},
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return CupertinoPageScaffold(
      backgroundColor: context.appThemeColors.surface,
      navigationBar: GlassNavigationBar(
        middle: SizedBox(
          height: 50,
          child: GlassSearchBar(
            controller: _controller,
            placeholder: "Strong's Number, Word, Transliteration...",
            onChanged: _search,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Consumer<StrongProvider>(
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

            if (_controller.text.isEmpty) {
              return AppEmptyState(
                icon: CupertinoIcons.book,
                title: 'Search Strong\'s Concordance',
                subtitle:
                    'Search by Strong\'s number (H7225, G26), word, or transliteration',
              );
            }

            if (provider.searchResults.isEmpty) {
              return AppEmptyState(
                icon: CupertinoIcons.search,
                title: 'No results found',
                subtitle: 'Try a different search term',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                160,
              ),
              itemCount: provider.searchResults.length,
              itemBuilder: (context, index) {
                final entry = provider.searchResults[index];
                final lang = entry.isHebrew ? 'H' : 'G';
                return GlassCard(
                  onTap: () => _navigateToDetail(entry.id),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.1),
                          borderRadius: AppRadius.smBr,
                        ),
                        child: Center(
                          child: Text(
                            lang,
                            style: TextStyle(
                              fontSize: AppFontSize.headline,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.id,
                              style: TextStyle(
                                fontSize: AppFontSize.bodyLarge,
                                fontWeight: AppFontWeight.semibold,
                                color: label,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (entry.xlit != null && entry.xlit!.isNotEmpty)
                              Text(
                                entry.xlit!,
                                style: TextStyle(
                                  fontSize: AppFontSize.caption + 1,
                                  fontStyle: FontStyle.italic,
                                  color: primary,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            if (entry.strongsDef != null &&
                                entry.strongsDef!.isNotEmpty)
                              Text(
                                entry.strongsDef!,
                                style: TextStyle(
                                  fontSize: AppFontSize.caption,
                                  color: secondaryLabel,
                                  decoration: TextDecoration.none,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: AppIconSize.small + 2,
                        color: secondaryLabel,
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
