import 'package:flutter/material.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:provider/provider.dart';

class ReadingPlanProgressWidget extends StatelessWidget {
  const ReadingPlanProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final fillColor = context.appThemeColors.cardBackground;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final plans = provider.plans;
        final todaySchedule = provider.getTodaySchedule();
        final stats = provider.stats;

        return AppCard(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.all(16),
          borderRadius: 16,
          child: plans.isEmpty
              ? _buildEmpty(context, primary, label, secondaryLabel)
              : _buildActive(
                  context, provider, plans, todaySchedule, stats,
                  primary, label, secondaryLabel, fillColor,
                ),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, Color primary, Color label, Color secondaryLabel) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.menu_book_rounded, color: primary, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reading Plan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
              ),
              Text(
                'Create a plan to read through the Bible',
                style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
              ),
            ],
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.readingPlanNew),
          child: const Text('Create', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildActive(
    BuildContext context,
    ReadingPlanProvider provider,
    List<ReadingPlan> plans,
    DaySchedule? todaySchedule,
    ReadingStats stats,
    Color primary,
    Color label,
    Color secondaryLabel,
    Color fillColor,
  ) {
    final totalComplete = plans.fold<int>(0, (sum, p) => sum + provider.getCompletedCount(p.id));
    final totalAll = plans.fold<int>(0, (sum, p) => sum + provider.getTotalCount(p.id));
    final overallProgress = totalAll > 0 ? totalComplete / totalAll : 0.0;

    final todayEntries = todaySchedule?.entries ?? [];
    final pendingToday = todayEntries.where((e) => e.status == EntryStatus.pending).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () async {
            final result = await Navigator.pushNamed(
              context,
              AppRoutes.readingPlans,
            );
            if (result == 'navigate' && context.mounted) {
              HomePageState.of(context)?.goToBible();
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.menu_book_rounded, color: primary, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  'Reading Plan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
                ),
                const Spacer(),
                Consumer<AppStreakProvider>(
                  builder: (context, streakProvider, _) {
                    if (streakProvider.currentStreak <= 0) return const SizedBox.shrink();
                    return Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded, color: Colors.deepOrange, size: 16),
                        const SizedBox(width: 3),
                        Text(
                          '${streakProvider.currentStreak}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.deepOrange, decoration: TextDecoration.none),
                        ),
                      ],
                    );
                  },
                ),
                Icon(Icons.chevron_right_rounded, size: 18, color: secondaryLabel),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: overallProgress.clamp(0.0, 1.0),
            backgroundColor: fillColor,
            valueColor: AlwaysStoppedAnimation<Color>(primary),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '$totalComplete / $totalAll chapters',
              style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
            ),
            const Spacer(),
            if (todayEntries.isNotEmpty)
              Text(
                pendingToday > 0 ? '$pendingToday pending today' : 'All done today!',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: pendingToday > 0 ? Colors.orange.shade800 : Colors.green.shade700,
                  decoration: TextDecoration.none,
                ),
              ),
          ],
        ),
        if (todayEntries.isNotEmpty && pendingToday > 0) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: todayEntries.where((e) => e.status == EntryStatus.pending).map((entry) {
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final settings = SettingsService.instance;
                    await settings.put('lastBook', entry.book);
                    await settings.put('lastChapter', entry.chapter);
                    if (context.mounted) HomePageState.of(context)?.goToBible();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entry.book} ${entry.chapter}',
                      style: TextStyle(fontSize: 12, color: primary, fontWeight: FontWeight.w600, decoration: TextDecoration.none),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
