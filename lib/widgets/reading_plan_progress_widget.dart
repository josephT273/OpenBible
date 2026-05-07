import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/pages/reading_plan_screen.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:provider/provider.dart';

class ReadingPlanProgressWidget extends StatelessWidget {
  const ReadingPlanProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final onPrimary = CupertinoTheme.of(context).primaryContrastingColor;
    final cardColor = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final plans = provider.plans;
        final todayPlans = provider.getAllTodaysPlans();
        final streak = provider.streak;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: plans.isEmpty
              ? _buildEmpty(context, primary, label, secondaryLabel)
              : _buildActive(context, provider, plans, todayPlans, streak, primary, onPrimary, label, secondaryLabel, fillColor),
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
    List<Map<String, dynamic>> plans,
    List<Map<String, dynamic>> todayPlans,

    int streak,
    Color primary,
    Color onPrimary,
    Color label,
    Color secondaryLabel,
    Color fillColor,
  ) {
    final totalComplete = plans.fold<int>(0, (sum, p) => sum + provider.getCompletedCount(p['id'] as String));
    final totalAll = plans.fold<int>(0, (sum, p) => sum + provider.getTotalCount(p['id'] as String));
    final overallProgress = totalAll > 0 ? totalComplete / totalAll : 0.0;

    final todayAssignments = todayPlans.expand((tp) => tp['assignments'] as List<Map<String, dynamic>>).toList();
    final pendingToday = todayAssignments.where((a) => !(a['completed'] as bool) && !(a['skipped'] as bool)).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => const ReadingPlanScreen()),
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
              if (streak > 0)
                Row(
                  children: [
                    const Icon(CupertinoIcons.flame_fill, color: CupertinoColors.systemOrange, size: 14),
                    const SizedBox(width: 3),
                    Text(
                      '$streak',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: CupertinoColors.systemOrange, decoration: TextDecoration.none),
                    ),
                  ],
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
            if (todayAssignments.isNotEmpty)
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
        if (todayAssignments.isNotEmpty && pendingToday > 0) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: todayAssignments.where((a) => !(a['completed'] as bool) && !(a['skipped'] as bool)).map((a) {
              return GestureDetector(
                onTap: () async {
                  final box = await Hive.openBox('settings');
                  await box.put('lastBook', a['book'] as String);
                  await box.put('lastChapter', a['chapter'] as int);
                  if (context.mounted) HomePageState.of(context)?.goToBible();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${a['book']} ${a['chapter']}',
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
