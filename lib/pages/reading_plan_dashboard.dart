import 'package:flutter/material.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:openbible/widgets/reading_heatmap_widget.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ReadingPlanDashboard extends StatelessWidget {
  const ReadingPlanDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final cardColor = context.appThemeColors.surface;
    final fillColor = context.appThemeColors.cardBackground;

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final plans = provider.plans;
        final stats = provider.stats;

        return Scaffold(
          backgroundColor: context.appThemeColors.background,
          appBar: AppTopBar(
            titleText: 'Reading Plans',
            actions: [
              if (plans.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => _shareOverallProgress(context, provider),
                  tooltip: 'Share Progress',
                ),
              IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.readingPlanNew),
                tooltip: 'Create Plan',
              ),
            ],
          ),
          body: SafeArea(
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
                              builder: (context, streakProvider, _) =>
                                  _buildStreakCard(
                                    context,
                                    streakProvider.currentStreak,
                                    streakProvider.longestStreak,
                                    primary,
                                    label,
                                    secondaryLabel,
                                    cardColor,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            ReadingHeatmapWidget(
                              records: provider.records,
                              onYearChanged: (_) {},
                            ),
                            const SizedBox(height: 16),
                            _buildStatsRow(
                              stats,
                              primary,
                              label,
                              secondaryLabel,
                              cardColor,
                            ),
                            const SizedBox(height: 16),
                            _buildPlansGrid(
                              context,
                              plans,
                              provider,
                              primary,
                              label,
                              secondaryLabel,
                              cardColor,
                              fillColor,
                            ),
                            const SizedBox(height: 20),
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

  Widget _buildEmpty(
    BuildContext context,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 72, color: secondaryLabel),
          const SizedBox(height: 16),
          Text(
            'No reading plans yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: label,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a plan to start your journey',
            style: TextStyle(
              fontSize: 14,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create Plan'),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.readingPlanNew),
          ),
        ],
      ),
    );
  }

  // ─── Plans Grid ─────────────────────────────────────────────────────────────

  Widget _buildPlansGrid(
    BuildContext context,
    List<ReadingPlan> plans,
    ReadingPlanProvider provider,
    Color primary,
    Color label,
    Color secondaryLabel,
    Color cardColor,
    Color fillColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Plans',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: label,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 500 ? 2 : 1;
            final childAspectRatio = constraints.maxWidth > 500 ? 1.1 : 2.4;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: plans.length,
              itemBuilder: (context, index) {
                final plan = plans[index];
                return _buildPlanCard(
                  context,
                  plan,
                  provider,
                  primary,
                  label,
                  secondaryLabel,
                  cardColor,
                  fillColor,
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlanCard(
    BuildContext context,
    ReadingPlan plan,
    ReadingPlanProvider provider,
    Color primary,
    Color label,
    Color secondaryLabel,
    Color cardColor,
    Color fillColor,
  ) {
    final completed = provider.getCompletedCount(plan.id);
    final total = provider.getTotalCount(plan.id);
    final progress = total > 0 ? completed / total : 0.0;
    final remaining = total - completed;
    final statusColor = _planStatusColor(plan, completed, total);
    final statusLabel = _planStatusLabel(plan, completed, total);

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      onTap: () => _openDetailScreen(context, plan),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  plan.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: fillColor,
              valueColor: AlwaysStoppedAnimation<Color>(primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$completed / $total chapters',
            style: TextStyle(
              fontSize: 12,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
          Text(
            '$remaining remaining',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: remaining > 0 ? Colors.orange.shade800 : Colors.green.shade700,
              decoration: TextDecoration.none,
            ),
          ),
          const Spacer(),
          Text(
            '${plan.startDate.month}/${plan.startDate.day} — ${plan.endDate.month}/${plan.endDate.day}',
            style: TextStyle(
              fontSize: 11,
              color: secondaryLabel,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Streak Card ────────────────────────────────────────────────────────────

  Widget _buildStreakCard(
    BuildContext context,
    int currentStreak,
    int longestStreak,
    Color primary,
    Color label,
    Color secondaryLabel,
    Color cardColor,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.deepOrange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.deepOrange,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$currentStreak-day Streak',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$longestStreak day longest streak',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryLabel,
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

  // ─── Stats Row ──────────────────────────────────────────────────────────────

  Widget _buildStatsRow(
    ReadingStats stats,
    Color primary,
    Color label,
    Color secondaryLabel,
    Color cardColor,
  ) {
    return Row(
      children: [
        _statTile(
          '${stats.totalChaptersRead}',
          'Chapters',
          label,
          secondaryLabel,
        ),
        const SizedBox(width: 8),
        _statTile(
          '${stats.totalBooksCompleted}',
          'Books',
          label,
          secondaryLabel,
        ),
        const SizedBox(width: 8),
        _statTile(
          '${stats.totalPlansCompleted}',
          'Plans Done',
          label,
          secondaryLabel,
        ),
      ],
    );
  }

  Widget _statTile(
    String value,
    String desc,
    Color label,
    Color secondaryLabel,
  ) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        borderRadius: 12,
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: label,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc,
              style: TextStyle(
                fontSize: 11,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  Color _planStatusColor(ReadingPlan plan, int completed, int total) {
    if (total > 0 && completed == total) return Colors.green.shade700;
    if (_isOverdue(plan)) return Colors.red.shade700;
    if (completed > 0) return Colors.blue.shade700;
    return Colors.orange.shade800;
  }

  String _planStatusLabel(ReadingPlan plan, int completed, int total) {
    if (total > 0 && completed == total) return 'Completed';
    if (_isOverdue(plan)) return 'Overdue';
    if (completed > 0) return 'Active';
    return 'Active';
  }

  bool _isOverdue(ReadingPlan plan) {
    final today = DateTime.now();
    final endDate = DateTime(
      plan.endDate.year,
      plan.endDate.month,
      plan.endDate.day,
    );
    return today.isAfter(endDate) && plan.startDate.isBefore(today);
  }

  Future<void> _openDetailScreen(BuildContext context, ReadingPlan plan) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.readingPlanDetail,
      arguments: {'plan': plan.toJson()},
    );
  }

  void _shareOverallProgress(
    BuildContext context,
    ReadingPlanProvider provider,
  ) {
    final plans = provider.plans;
    if (plans.isEmpty) return;
    final plan = plans.first;
    final entries = provider.getEntriesForPlan(plan.id);
    int progress = 0;
    if (entries.isNotEmpty) {
      final completed =
          entries.where((e) => e.status == EntryStatus.completed).length;
      progress = ((completed / entries.length) * 100).toInt();
    }

    final message = '📖 Bible Reading Plan on OpenBible\n\n'
        'Plan: ${plan.name}\n'
        'Duration: ${plan.totalDays} days\n'
        'Progress: $progress% completed\n\n'
        'Join me in reading God\'s Word every day with OpenBible app!';

    SharePlus.instance.share(
      ShareParams(
        text: message,
        title: 'OpenBible Reading Plan',
      ),
    );
  }
}
