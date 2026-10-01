import 'package:flutter/material.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/reading_plan_reader_screen.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class ReadingPlanDetailScreen extends StatelessWidget {
  final ReadingPlan plan;

  const ReadingPlanDetailScreen({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final currentPlan = provider.plans.where((p) => p.id == plan.id).firstOrNull ?? plan;
        final entries = provider.getEntriesForPlan(currentPlan.id);
        final total = entries.length;
        final completed = entries.where((e) => e.status == EntryStatus.completed).length;
        final missed = entries.where((e) => e.status == EntryStatus.missed).length;
        final remaining = total - completed;

        return Scaffold(
          backgroundColor: context.appThemeColors.background,
          appBar: AppTopBar(
            titleText: currentPlan.name,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editReminder(context),
                tooltip: 'Edit Plan',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                onPressed: () => _confirmDelete(context, provider),
                tooltip: 'Delete Plan',
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                _buildStatsHeader(context, currentPlan, completed, missed, remaining, total, primary, label, secondaryLabel),
                _buildReminderRow(context, currentPlan, provider, primary, label, secondaryLabel),
                Container(height: 1, color: context.appThemeColors.divider.withValues(alpha: 0.3)),
                Expanded(
                  child: entries.isEmpty
                      ? Center(
                          child: Text(
                            'No chapters assigned',
                            style: TextStyle(fontSize: 14, color: secondaryLabel),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: entries.length,
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return _buildTimelineItem(context, entry, index, entries.length, primary, label, secondaryLabel);
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsHeader(
    BuildContext context,
    ReadingPlan plan,
    int completed,
    int missed,
    int remaining,
    int total,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    final progress = total > 0 ? completed / total : 0.0;
    final statusColor = _planStatusColor(plan, completed, total);
    final statusLabel = _planStatusLabel(plan, completed, total);

    return Container(
      padding: const EdgeInsets.all(16),
      color: context.appThemeColors.surface,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${plan.startDate.month}/${plan.startDate.day}/${plan.startDate.year} — ${plan.endDate.month}/${plan.endDate.day}/${plan.endDate.year}',
                      style: TextStyle(fontSize: 12, color: secondaryLabel),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _statCircle('$completed', 'Done', Colors.green.shade700, label),
              const SizedBox(width: 8),
              _statCircle('$missed', 'Missed', Colors.red.shade700, label),
              const SizedBox(width: 8),
              _statCircle('$remaining', 'Left', primary, label),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: context.appThemeColors.cardBackground,
              valueColor: AlwaysStoppedAnimation<Color>(primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '${(progress * 100).toStringAsFixed(0)}% complete',
                style: TextStyle(fontSize: 12, color: secondaryLabel),
              ),
              const Spacer(),
              Text(
                '$completed / $total chapters',
                style: TextStyle(fontSize: 12, color: secondaryLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderRow(
    BuildContext context,
    ReadingPlan currentPlan,
    ReadingPlanProvider provider,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    final enabled = currentPlan.reminderEnabled;
    final timeStr = '${currentPlan.reminderHour.toString().padLeft(2, '0')}:${currentPlan.reminderMinute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: () => _showReminderDialog(context, currentPlan, provider),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: context.appThemeColors.surface,
        child: Row(
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: 18,
              color: enabled ? primary : secondaryLabel,
            ),
            const SizedBox(width: 8),
            Text(
              'Reminder',
              style: TextStyle(
                fontSize: 13,
                color: secondaryLabel,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: enabled
                    ? Colors.green.withValues(alpha: 0.15)
                    : context.appThemeColors.divider.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                enabled ? 'On $timeStr' : 'Off',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: enabled ? Colors.green.shade800 : secondaryLabel,
                ),
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: secondaryLabel,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReminderDialog(
    BuildContext context,
    ReadingPlan currentPlan,
    ReadingPlanProvider provider,
  ) async {
    bool localEnabled = currentPlan.reminderEnabled;
    int localHour = currentPlan.reminderHour;
    int localMinute = currentPlan.reminderMinute;

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final primary = Theme.of(ctx).colorScheme.primary;
          final label = ctx.appThemeColors.textPrimary;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reminder Settings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: label,
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          provider.updatePlanReminder(
                            planId: currentPlan.id,
                            reminderEnabled: localEnabled,
                            reminderHour: localHour,
                            reminderMinute: localMinute,
                          );
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Enable Daily Reminder'),
                    value: localEnabled,
                    onChanged: (v) => setDialogState(() => localEnabled = v),
                  ),
                  if (localEnabled) ...[
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.schedule_rounded),
                      title: const Text('Reminder Time'),
                      trailing: Text(
                        '${localHour.toString().padLeft(2, '0')}:${localMinute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay(hour: localHour, minute: localMinute),
                        );
                        if (time != null) {
                          setDialogState(() {
                            localHour = time.hour;
                            localMinute = time.minute;
                          });
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statCircle(String value, String label, Color color, Color labelColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: labelColor),
        ),
      ],
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    ScheduleEntry entry,
    int index,
    int total,
    Color primary,
    Color label,
    Color secondaryLabel,
  ) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (entry.status == EntryStatus.completed) {
      statusColor = Colors.green.shade700;
      statusText = 'Completed';
      statusIcon = Icons.check_circle_rounded;
    } else if (entry.status == EntryStatus.missed) {
      statusColor = Colors.red.shade700;
      statusText = 'Missed';
      statusIcon = Icons.error_rounded;
    } else if (entryDate == todayDate) {
      statusColor = Colors.blue.shade700;
      statusText = 'Today';
      statusIcon = Icons.radio_button_checked_rounded;
    } else {
      statusColor = context.appThemeColors.textSecondary;
      statusText = 'Upcoming';
      statusIcon = Icons.radio_button_unchecked_rounded;
    }

    return InkWell(
      onTap: () => _navigateToChapter(context, entry.book, entry.chapter),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  if (index > 0)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: context.appThemeColors.divider.withValues(alpha: 0.4),
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(statusIcon, size: 16, color: statusColor),
                  ),
                  if (index < total - 1)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: context.appThemeColors.divider.withValues(alpha: 0.4),
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                borderRadius: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.book} ${entry.chapter}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: label,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${entry.date.month}/${entry.date.day}/${entry.date.year}',
                            style: TextStyle(fontSize: 12, color: secondaryLabel),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                        Text(
                          entry.status == EntryStatus.completed
                              ? 'Open →'
                              : 'Tap to read →',
                          style: TextStyle(fontSize: 11, color: primary, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
    return 'Started';
  }

  bool _isOverdue(ReadingPlan plan) {
    final today = DateTime.now();
    final endDate = DateTime(plan.endDate.year, plan.endDate.month, plan.endDate.day);
    return today.isAfter(endDate);
  }

  Future<void> _editReminder(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPlanSetupScreen(
          existingPlan: plan,
        ),
      ),
    );
    if (result == true && context.mounted) {
      Navigator.pop(context, 'updated');
    }
  }

  void _confirmDelete(BuildContext context, ReadingPlanProvider provider) {
    AppDialog.show(
      context,
      title: Text('Delete "${plan.name}"?'),
      content: const Text('This will remove the plan and all its progress.'),
      actions: [
        AppDialogAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
        AppDialogAction(
          isDestructiveAction: true,
          child: const Text('Delete'),
          onPressed: () {
            Navigator.pop(context);
            provider.deletePlan(plan.id);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  void _navigateToChapter(BuildContext context, String book, int chapter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPlanReaderScreen(
          planId: plan.id,
          planName: plan.name,
          book: book,
          chapter: chapter,
        ),
      ),
    );
  }
}
