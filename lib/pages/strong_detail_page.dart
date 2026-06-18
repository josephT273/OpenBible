import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:openbible/models/strongs.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/strong_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/book_names.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';

class StrongDetailPage extends StatefulWidget {
  final String strongsId;

  const StrongDetailPage({super.key, required this.strongsId});

  @override
  State<StrongDetailPage> createState() => _StrongDetailPageState();
}

class _StrongDetailPageState extends State<StrongDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StrongProvider>().loadById(widget.strongsId);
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
          widget.strongsId,
          style: TextStyle(
            fontWeight: AppFontWeight.semibold,
            color: label,
            decoration: TextDecoration.none,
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

            final entry = provider.selectedEntry;
            if (entry == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      provider.error ?? 'Entry not found',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryLabel,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    if (provider.error != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      CupertinoButton.filled(
                        child: const Text('Open Study Resources'),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.studyResources,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                160,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(entry, primary, label),
                  const SizedBox(height: AppSpacing.lg),
                  _buildInfoCard(entry, primary, label, secondaryLabel),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDefinitionCard(entry, label, secondaryLabel),
                  const SizedBox(height: AppSpacing.lg),
                  _buildOccurrencesCard(
                    provider,
                    primary,
                    label,
                    secondaryLabel,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(
    StrongsEntry entry,
    Color primary,
    Color label,
  ) {
    final lang = entry.isHebrew ? 'Hebrew' : 'Greek';
    final langCode = entry.isHebrew ? 'H' : 'G';
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.mdBr,
            ),
            child: Center(
              child: Text(
                langCode,
                style: TextStyle(
                  fontSize: AppFontSize.headline + 4,
                  fontWeight: AppFontWeight.bold,
                  color: primary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.id,
                  style: TextStyle(
                    fontSize: AppFontSize.headline + 2,
                    fontWeight: AppFontWeight.bold,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lang,
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    color: primary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    StrongsEntry entry,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.lemma != null && entry.lemma!.isNotEmpty) ...[
            _infoRow('Word', entry.lemma!, label, secondaryLabel),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (entry.xlit != null && entry.xlit!.isNotEmpty) ...[
            _infoRow('Transliteration', entry.xlit!, label, secondaryLabel),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (entry.pron != null && entry.pron!.isNotEmpty) ...[
            _infoRow('Pronunciation', entry.pron!, label, secondaryLabel),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (entry.derivation != null && entry.derivation!.isNotEmpty) ...[
            _infoRow('Derivation', entry.derivation!, label, secondaryLabel),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(
    String title,
    String value,
    Color label,
    Color secondaryLabel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppFontSize.caption,
            fontWeight: AppFontWeight.semibold,
            color: secondaryLabel,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: AppFontSize.bodyLarge,
            color: label,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }

  Widget _buildDefinitionCard(
    StrongsEntry entry,
    Color label,
    Color secondaryLabel,
  ) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Strong\'s Definition',
            style: TextStyle(
              fontSize: AppFontSize.caption + 1,
              fontWeight: AppFontWeight.semibold,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (entry.strongsDef != null && entry.strongsDef!.isNotEmpty)
            Text(
              entry.strongsDef!,
              style: TextStyle(
                fontSize: AppFontSize.body,
                color: label,
                height: 1.5,
                decoration: TextDecoration.none,
              ),
            ),
          if (entry.kjvDef != null && entry.kjvDef!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              'KJV Translation',
              style: TextStyle(
                fontSize: AppFontSize.caption + 1,
                fontWeight: AppFontWeight.semibold,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              entry.kjvDef!,
              style: TextStyle(
                fontSize: AppFontSize.body,
                color: label,
                height: 1.5,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOccurrencesCard(
    StrongProvider provider,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Occurrences',
                style: TextStyle(
                  fontSize: AppFontSize.caption + 1,
                  fontWeight: AppFontWeight.semibold,
                  color: secondaryLabel,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.xsBr,
                ),
                child: Text(
                  '${provider.occurrenceCount}',
                  style: TextStyle(
                    fontSize: AppFontSize.caption,
                    fontWeight: AppFontWeight.semibold,
                    color: primary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
          if (provider.occurrences.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ...provider.occurrences.take(20).map((occ) {
              final refText = occ.bookId != null
                  ? formatBookChapterVerse(
                      occ.bookId!, occ.chapter ?? 1, occ.verse ?? 1)
                  : occ.reference;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: GestureDetector(
                  onTap: () {
                    if (occ.bookId != null) {
                      context
                          .read<BibleProvider>()
                          .triggerNavigation(occ.bookId!, occ.chapter ?? 1,
                              '${occ.verse ?? 1}');
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    refText,
                    style: TextStyle(
                      fontSize: AppFontSize.body,
                      color: primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              );
            }),
            if (provider.occurrences.length > 20)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '+${provider.occurrences.length - 20} more',
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      color: primary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
