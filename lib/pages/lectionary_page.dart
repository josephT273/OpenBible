import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/lectionary_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/book_names.dart';
import 'package:openbible/widgets/app_empty_state.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';

class LectionaryPage extends StatefulWidget {
  const LectionaryPage({super.key});

  @override
  State<LectionaryPage> createState() => _LectionaryPageState();
}

class _LectionaryPageState extends State<LectionaryPage> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadToday();
    });
  }

  void _loadToday() {
    final now = DateTime.now();
    final dayOfYear = int.tryParse(now.format('DDD')) ?? now.day;
    final provider = context.read<LectionaryProvider>();
    provider.loadEotcReadings(1, now.day);
    provider.loadMekaneToday(dayOfYear);
  }

  void _navigateToVerse(int bookId, int chapter, int verse) {
    final bibleProvider = context.read<BibleProvider>();
    bibleProvider.triggerNavigation(bookId, chapter, '$verse');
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
          'Lectionary',
          style: TextStyle(
            fontWeight: AppFontWeight.semibold,
            color: label,
            decoration: TextDecoration.none,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Consumer<LectionaryProvider>(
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
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: context.appThemeColors.cardBackground.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: context.appThemeColors.divider.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      _tabButton('EOTC', 0),
                      _tabButton('EECMY', 1),
                    ],
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedTab,
                    children: [
                      _buildEotcTab(provider, primary, label),
                      _buildMekaneTab(provider, primary, label),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    final primary = CupertinoTheme.of(context).primaryColor;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: isSelected ? primary.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSize.caption + 1,
              fontWeight: isSelected ? AppFontWeight.semibold : AppFontWeight.regular,
              color: isSelected ? primary : context.appThemeColors.textSecondary,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEotcTab(LectionaryProvider provider, Color primary, Color label) {
    final readings = provider.eotcReadings;
    return readings.isEmpty
        ? AppEmptyState(
            icon: CupertinoIcons.calendar,
            title: 'No Readings Today',
            subtitle: 'Ethiopian Orthodox readings',
          )
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 160),
            itemCount: readings.length,
            itemBuilder: (context, index) {
              final r = readings[index];
              return GlassCard(
                onTap: () => _navigateToVerse(r.bookId, r.chapter, r.verseStart),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (r.slot.isNotEmpty)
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
                              r.slot,
                              style: TextStyle(
                                fontSize: AppFontSize.micro,
                                fontWeight: AppFontWeight.semibold,
                                color: primary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        if (r.category?.isNotEmpty == true) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            r.category!,
                            style: TextStyle(
                              fontSize: AppFontSize.caption,
                              color: context.appThemeColors.textSecondary,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${getEotcBookName(r.bookId, category: r.category ?? '')} · Chapter ${r.chapter} · Verse ${r.verseStart}${r.verseEnd != null ? '-${r.verseEnd}' : ''}',
                      style: TextStyle(
                        fontSize: AppFontSize.body,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
  }

  Widget _buildMekaneTab(
    LectionaryProvider provider,
    Color primary,
    Color label,
  ) {
    final day = provider.mekaneDay;
    final readings = provider.mekaneReadings;

    if (day == null) {
      return AppEmptyState(
        icon: CupertinoIcons.calendar,
        title: 'No Readings Today',
        subtitle: 'EECMY Mekane Yesus readings',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, 160),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (day.nameEng != null && day.nameEng!.isNotEmpty)
                Text(
                  day.nameEng!,
                  style: TextStyle(
                    fontSize: AppFontSize.title,
                    fontWeight: AppFontWeight.semibold,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
              if (day.themeEng != null && day.themeEng!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  day.themeEng!,
                  style: TextStyle(
                    fontSize: AppFontSize.body,
                    color: context.appThemeColors.textSecondary,
                    fontStyle: FontStyle.italic,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
              if (day.color != null && day.color!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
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
                    'Liturgical Color: ${day.color}',
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      color: primary,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ],
              if (day.prayerEng != null && day.prayerEng!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Prayer',
                  style: TextStyle(
                    fontSize: AppFontSize.caption + 1,
                    fontWeight: AppFontWeight.semibold,
                    color: context.appThemeColors.textSecondary,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  day.prayerEng!,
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
        ),
        const SizedBox(height: AppSpacing.md),
        ...readings.map((r) => GlassCard(
              onTap: r.bookId != null && r.chapter != null && r.verseStart != null
                  ? () => _navigateToVerse(r.bookId!, r.chapter!, r.verseStart!)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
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
                          r.section?.toUpperCase() ?? 'READING',
                          style: TextStyle(
                            fontSize: AppFontSize.micro,
                            fontWeight: AppFontWeight.semibold,
                            color: primary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '#${r.position}',
                        style: TextStyle(
                          fontSize: AppFontSize.caption,
                          color: context.appThemeColors.textSecondary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    r.reference,
                    style: TextStyle(
                      fontSize: AppFontSize.body,
                      color: label,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

extension on DateTime {
  String format(String pattern) {
    return pattern.replaceAll('DDD', '$day');
  }
}
