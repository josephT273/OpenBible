import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/widgets/reading_heatmap_widget.dart';
import 'package:provider/provider.dart';

class ReadingPlanDashboard extends StatelessWidget {
  const ReadingPlanDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final cardColor = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context);

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final plans = provider.plans;
        final todaySchedule = provider.getTodaySchedule();
        final stats = provider.stats;
        final missed = provider.getMissedEntries();
        final upcoming = provider.getUpcomingSchedules(days: 7);

        return CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
          navigationBar: CupertinoNavigationBar(
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.back),
              onPressed: () => Navigator.pop(context),
            ),
            middle: const Text('Reading Plan'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.add),
              onPressed: () => Navigator.push(
                context,
                CupertinoPageRoute(builder: (_) => const ReadingPlanSetupScreen()),
              ),
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: plans.isEmpty
                    ? _buildEmpty(context, primary, label, secondaryLabel)
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Consumer<AppStreakProvider>(
                              builder: (context, streakProvider, _) => _buildStreakCard(
                                context, streakProvider.currentStreak, streakProvider.longestStreak,
                                primary, label, secondaryLabel, cardColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ReadingHeatmapWidget(
                              records: provider.records,
                              onYearChanged: (_) {},
                            ),
                            const SizedBox(height: 16),
                            _buildStatsRow(stats, primary, label, secondaryLabel, cardColor),
                            const SizedBox(height: 20),
                            if (todaySchedule != null)
                              _buildTodayReading(context, todaySchedule, primary, label, secondaryLabel, cardColor),
                            if (missed.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              _buildMissedReadings(context, missed, primary, label, secondaryLabel, cardColor, fillColor),
                            ],
                            const SizedBox(height: 20),
                            _buildPlansList(context, plans, provider, primary, label, secondaryLabel, cardColor, fillColor),
                            if (upcoming.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              _buildUpcoming(context, upcoming, primary, label, secondaryLabel, cardColor),
                            ],
                          ],
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context, Color primary, Color label, Color secondaryLabel) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(CupertinoIcons.book_circle, size: 72, color: secondaryLabel),
          const SizedBox(height: 16),
          Text(
            'No reading plans yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a plan to start your journey',
            style: TextStyle(fontSize: 14, color: secondaryLabel, decoration: TextDecoration.none),
          ),
          const SizedBox(height: 24),
          CupertinoButton(
            color: primary,
            borderRadius: BorderRadius.circular(12),
            child: Text('Create Plan', style: TextStyle(color: CupertinoColors.white, decoration: TextDecoration.none)),
            onPressed: () => Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => const ReadingPlanSetupScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, int currentStreak, int longestStreak, Color primary, Color label, Color secondaryLabel, Color cardColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CupertinoColors.systemOrange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(CupertinoIcons.flame_fill, color: CupertinoColors.systemOrange, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$currentStreak-day Streak',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: label, decoration: TextDecoration.none),
                ),
                const SizedBox(height: 4),
                Text(
                  '$longestStreak day longest streak',
                  style: TextStyle(fontSize: 13, color: secondaryLabel, decoration: TextDecoration.none),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(ReadingStats stats, Color primary, Color label, Color secondaryLabel, Color cardColor) {
    return Row(
      children: [
        _statTile('${stats.totalChaptersRead}', 'Chapters', label, secondaryLabel, cardColor),
        const SizedBox(width: 8),
        _statTile('${stats.totalBooksCompleted}', 'Books', label, secondaryLabel, cardColor),
        const SizedBox(width: 8),
        _statTile('${(stats.consistency * 100).toStringAsFixed(0)}%', 'Consistency', label, secondaryLabel, cardColor),
      ],
    );
  }

  Widget _statTile(String value, String desc, Color label, Color secondaryLabel, Color cardColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: label, decoration: TextDecoration.none),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: TextStyle(fontSize: 11, color: secondaryLabel, decoration: TextDecoration.none),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayReading(BuildContext context, DaySchedule today, Color primary, Color label, Color secondaryLabel, Color cardColor) {
    final done = today.entries.where((e) => e.status == EntryStatus.completed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Today's Reading",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
            ),
            const Spacer(),
            Text(
              '$done/${today.totalCount}',
              style: TextStyle(fontSize: 13, color: secondaryLabel, decoration: TextDecoration.none),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...today.entries.map((entry) {
          final isDone = entry.status == EntryStatus.completed;
          final isPending = entry.status == EntryStatus.pending;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDone
                    ? CupertinoColors.systemGreen.withValues(alpha: 0.3)
                    : CupertinoColors.separator,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isDone
                      ? CupertinoIcons.check_mark_circled_solid
                      : isPending
                          ? CupertinoIcons.circle
                          : CupertinoIcons.exclamationmark_circle_fill,
                  color: isDone
                      ? CupertinoColors.systemGreen
                      : isPending
                          ? primary
                          : CupertinoColors.systemRed,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigateToChapter(context, entry.book, entry.chapter),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.book} ${entry.chapter}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Text(
                          isDone ? 'Completed' : isPending ? 'Tap to read →' : 'Missed',
                          style: TextStyle(fontSize: 12, color: isDone ? CupertinoColors.systemGreen : isPending ? primary : CupertinoColors.systemRed, decoration: TextDecoration.none),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMissedReadings(BuildContext context, List<ScheduleEntry> missed, Color primary, Color label, Color secondaryLabel, Color cardColor, Color fillColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(CupertinoIcons.exclamationmark_triangle_fill, color: CupertinoColors.systemRed, size: 16),
            const SizedBox(width: 6),
            Text(
              'Missed Readings (${missed.length})',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: CupertinoColors.systemRed, decoration: TextDecoration.none),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...missed.take(10).map((entry) {
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: CupertinoColors.systemRed.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.book} ${entry.chapter} — ${entry.date.month}/${entry.date.day}',
                    style: TextStyle(fontSize: 14, color: label, decoration: TextDecoration.none),
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('Catch Up', style: TextStyle(fontSize: 12, color: primary, decoration: TextDecoration.none)),
                  onPressed: () => _navigateToChapter(context, entry.book, entry.chapter),
                ),
              ],
            ),
          );
        }),
        if (missed.length > 10)
          Text(
            '+${missed.length - 10} more',
            style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
          ),
      ],
    );
  }

  Widget _buildPlansList(BuildContext context, List<ReadingPlan> plans, ReadingPlanProvider provider, Color primary, Color label, Color secondaryLabel, Color cardColor, Color fillColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Plans',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
        ),
        const SizedBox(height: 10),
        ...plans.map((plan) {
          final progress = provider.getProgress(plan.id);
          final completed = provider.getCompletedCount(plan.id);
          final total = provider.getTotalCount(plan.id);
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(CupertinoIcons.book_circle, color: primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        plan.name,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        plan.type.name,
                        style: TextStyle(fontSize: 11, color: primary, decoration: TextDecoration.none),
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.only(left: 8),
                      minimumSize: const Size(0, 0),
                      onPressed: () => _confirmDelete(context, plan.id, plan.name),
                      child: Icon(CupertinoIcons.trash, size: 16, color: CupertinoColors.systemRed),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _progressBar(progress, primary, fillColor),
                const SizedBox(height: 6),
                Text(
                  '$completed / $total chapters',
                  style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildUpcoming(BuildContext context, List<DaySchedule> upcoming, Color primary, Color label, Color secondaryLabel, Color cardColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upcoming',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
        ),
        const SizedBox(height: 10),
        ...upcoming.map((day) {
          final dayStr = day.date == DateTime.now() ? 'Today' : '${day.date.month}/${day.date.day}';
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Text(
                  dayStr,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secondaryLabel, decoration: TextDecoration.none),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    day.entries.map((e) => '${e.book} ${e.chapter}').join(', '),
                    style: TextStyle(fontSize: 13, color: label, decoration: TextDecoration.none),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${day.completedCount}/${day.totalCount}',
                  style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String planId, String planName) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Delete "$planName"?'),
        content: const Text('This will remove the plan and all its progress.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ReadingPlanProvider>().deletePlan(planId);
            },
          ),
        ],
      ),
    );
  }

  void _navigateToChapter(BuildContext context, String book, int chapter) async {
    final settingsBox = await Hive.openBox('settings');
    await settingsBox.put('lastBook', book);
    await settingsBox.put('lastChapter', chapter);
    if (context.mounted) {
      Navigator.pop(context, 'navigate');
    }
  }

  Widget _progressBar(double value, Color active, Color track) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 6,
        decoration: BoxDecoration(color: track),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(decoration: BoxDecoration(color: active)),
        ),
      ),
    );
  }
}
