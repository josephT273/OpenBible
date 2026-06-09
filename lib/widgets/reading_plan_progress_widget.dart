import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/reading_plan_dashboard.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:provider/provider.dart';

class ReadingPlanProgressWidget extends StatelessWidget {
  const ReadingPlanProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final cardColor = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final plans = provider.plans;
        final todaySchedule = provider.getTodaySchedule();
        final stats = provider.stats;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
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
          child: Icon(CupertinoIcons.book_circle, color: primary, size: 24),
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
        CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          color: primary,
          borderRadius: BorderRadius.circular(12),
          child: Text('Create', style: TextStyle(color: CupertinoColors.white, fontSize: 13, decoration: TextDecoration.none)),
          onPressed: () => Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const ReadingPlanSetupScreen()),
          ),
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
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => const ReadingPlanDashboard()),
            );
            if (result == 'navigate' && context.mounted) {
              HomePageState.of(context)?.goToBible();
            }
          },
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(CupertinoIcons.book_circle, color: primary, size: 20),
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
                      const Icon(CupertinoIcons.flame_fill, color: CupertinoColors.systemOrange, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        '${streakProvider.currentStreak}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: CupertinoColors.systemOrange, decoration: TextDecoration.none),
                      ),
                    ],
                  );
                },
              ),
              Icon(CupertinoIcons.chevron_right, size: 14, color: secondaryLabel),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _progressBar(overallProgress, primary, fillColor),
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
                  fontWeight: FontWeight.w500,
                  color: pendingToday > 0 ? CupertinoColors.systemOrange : CupertinoColors.systemGreen,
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
              return GestureDetector(
                onTap: () async {
                  final box = await Hive.openBox('settings');
                  await box.put('lastBook', entry.book);
                  await box.put('lastChapter', entry.chapter);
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
                    style: TextStyle(fontSize: 12, color: primary, fontWeight: FontWeight.w500, decoration: TextDecoration.none),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  static Widget _progressBar(double value, Color activeColor, Color trackColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 6,
        decoration: BoxDecoration(color: trackColor),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(decoration: BoxDecoration(color: activeColor)),
        ),
      ),
    );
  }
}
