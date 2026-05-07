import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:provider/provider.dart';

class ReadingPlanScreen extends StatefulWidget {
  const ReadingPlanScreen({super.key});

  @override
  State<ReadingPlanScreen> createState() => _ReadingPlanScreenState();
}

class _ReadingPlanScreenState extends State<ReadingPlanScreen> {
  Future<void> _handleSkip(Map<String, dynamic> assignment) async {
    await context.read<ReadingPlanProvider>().markSkipped(
      assignment['planId'] as String,
      assignment['date'] as String,
      assignment['book'] as String,
      assignment['chapter'] as int,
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

  Future<void> _navigateToChapter(String book, int chapter) async {
    final settingsBox = await Hive.openBox('settings');
    await settingsBox.put('lastBook', book);
    await settingsBox.put('lastChapter', chapter);
    if (mounted) Navigator.pop(context, 'navigate');
  }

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
        final todayPlans = provider.getAllTodaysPlans();
        final streak = provider.streak;

        return CupertinoPageScaffold(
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
                ? Center(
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
                          child: const Text('Create Plan'),
                          onPressed: () => Navigator.push(
                            context,
                            CupertinoPageRoute(builder: (_) => const ReadingPlanSetupScreen()),
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Streak card
                        Container(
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
                                      '$streak-day Streak',
                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: label, decoration: TextDecoration.none),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${provider.longestStreak} day longest streak',
                                      style: TextStyle(fontSize: 13, color: secondaryLabel, decoration: TextDecoration.none),
                                    ),
                                    const SizedBox(height: 8),
                                    _progressBar(
                                      provider.getStreakProgressInMilestone() / provider.getMilestoneRange(),
                                      CupertinoColors.systemOrange,
                                      fillColor,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Next gift: ${provider.getNextMilestone()} days',
                                      style: TextStyle(fontSize: 11, color: secondaryLabel, decoration: TextDecoration.none),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Today's reading
                        if (todayPlans.isNotEmpty) ...[
                          Text(
                            "Today's Reading",
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
                          ),
                          const SizedBox(height: 10),
                          ...todayPlans.expand((tp) {
                            final plan = tp['plan'] as Map<String, dynamic>;
                            final assignments = tp['assignments'] as List<Map<String, dynamic>>;
                            return [
                              if (todayPlans.length > 1) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    plan['name'] as String,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: secondaryLabel, decoration: TextDecoration.none),
                                  ),
                                ),
                              ],
                              ...assignments.map((a) {
                                final completed = a['completed'] as bool;
                                final skipped = a['skipped'] as bool;
                                final statusColor = completed
                                    ? CupertinoColors.systemGreen
                                    : skipped
                                        ? CupertinoColors.systemRed
                                        : primary;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: completed
                                          ? CupertinoColors.systemGreen.withValues(alpha: 0.3)
                                          : CupertinoColors.separator,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        completed
                                            ? CupertinoIcons.check_mark_circled_solid
                                            : skipped
                                                ? CupertinoIcons.xmark_circle_fill
                                                : CupertinoIcons.circle,
                                        color: statusColor,
                                        size: 26,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => _navigateToChapter(a['book'] as String, a['chapter'] as int),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${a['book']} ${a['chapter']}',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: label,
                                                  decoration: TextDecoration.none,
                                                ),
                                              ),
                                              if (completed)
                                                Text(
                                                  'Completed',
                                                  style: TextStyle(fontSize: 12, color: CupertinoColors.systemGreen, decoration: TextDecoration.none),
                                                )
                                              else if (!skipped)
                                                Text(
                                                  'Tap to read →',
                                                  style: TextStyle(fontSize: 12, color: primary, decoration: TextDecoration.none),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (!completed && !skipped)
                                        CupertinoButton(
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          child: Text('Skip', style: TextStyle(fontSize: 13, color: CupertinoColors.systemRed, decoration: TextDecoration.none)),
                                          onPressed: () => _handleSkip(a),
                                        ),
                                    ],
                                  ),
                                );
                              }),
                              const SizedBox(height: 8),
                            ];
                          }),
                          const SizedBox(height: 12),
                        ],

                        // Plans list
                        Text(
                          'Your Plans',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: label, decoration: TextDecoration.none),
                        ),
                        const SizedBox(height: 10),
                        ...plans.map((plan) {
                          final planId = plan['id'] as String;
                          final progress = provider.getProgress(planId);
                          final completed = provider.getCompletedCount(planId);
                          final total = provider.getTotalCount(planId);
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
                                        plan['name'] as String,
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
                                        plan['type'] as String,
                                        style: TextStyle(fontSize: 11, color: primary, decoration: TextDecoration.none),
                                      ),
                                    ),
                                    CupertinoButton(
                                      padding: const EdgeInsets.only(left: 8),
                                      minimumSize: const Size(0, 0),
                                      onPressed: () => _confirmDelete(context, planId, plan['name'] as String),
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
                    ),
                  ),
                ),
              ),
          ),
        );
      },
    );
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
