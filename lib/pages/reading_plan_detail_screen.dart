import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/pages/reading_plan_reader_screen.dart';
import 'package:openbible/pages/reading_plan_setup_screen.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/glass_dialog.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:provider/provider.dart';

class ReadingPlanDetailScreen extends StatelessWidget {
  final ReadingPlan plan;

  const ReadingPlanDetailScreen({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        // Use the latest plan data from provider to reflect reminder edits
        final currentPlan = provider.plans.where((p) => p.id == plan.id).firstOrNull ?? plan;
        final entries = provider.getEntriesForPlan(currentPlan.id);
        final total = entries.length;
        final completed = entries.where((e) => e.status == EntryStatus.completed).length;
        final missed = entries.where((e) => e.status == EntryStatus.missed).length;
        final remaining = total - completed;

        return CupertinoPageScaffold(
          backgroundColor: context.appThemeColors.background,
          navigationBar: GlassNavigationBar(
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.back),
              onPressed: () => Navigator.pop(context),
            ),
            middle: Text(
              currentPlan.name,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: Icon(CupertinoIcons.pencil, size: 20, color: primary),
                  onPressed: () => _editReminder(context),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: Icon(CupertinoIcons.trash, size: 20, color: CupertinoColors.systemRed),
                  onPressed: () => _confirmDelete(context, provider),
                ),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildStatsHeader(context, currentPlan, completed, missed, remaining, total, primary, label, secondaryLabel),
                _buildReminderRow(context, currentPlan, provider, primary, label, secondaryLabel),
                Container(height: 1, color: context.appThemeColors.divider),
                Expanded(
                  child: entries.isEmpty
                      ? Center(
                          child: Text(
                            'No chapters assigned',
                            style: TextStyle(fontSize: 14, color: secondaryLabel, decoration: TextDecoration.none),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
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
                      style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor, decoration: TextDecoration.none),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _statCircle('$completed', 'Done', CupertinoColors.systemGreen, label),
              const SizedBox(width: 8),
              _statCircle('$missed', 'Missed', CupertinoColors.systemRed, label),
              const SizedBox(width: 8),
              _statCircle('$remaining', 'Left', primary, label),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 6,
              decoration: BoxDecoration(color: context.appThemeColors.cardBackground),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(decoration: BoxDecoration(color: primary)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                '${(progress * 100).toStringAsFixed(0)}% complete',
                style: TextStyle(fontSize: 11, color: secondaryLabel, decoration: TextDecoration.none),
              ),
              const Spacer(),
              Text(
                '$completed / $total chapters',
                style: TextStyle(fontSize: 11, color: secondaryLabel, decoration: TextDecoration.none),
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

    return GestureDetector(
      onTap: () => _showReminderDialog(context, currentPlan, provider),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: context.appThemeColors.surface,
        child: Row(
          children: [
            Icon(
              CupertinoIcons.bell_fill,
              size: 16,
              color: enabled ? primary : secondaryLabel,
            ),
            const SizedBox(width: 8),
            Text(
              'Reminder',
              style: TextStyle(
                fontSize: 13,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: enabled
                    ? CupertinoColors.systemGreen.withValues(alpha: 0.15)
                    : context.appThemeColors.divider.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                enabled ? 'On $timeStr' : 'Off',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: enabled ? CupertinoColors.systemGreen : secondaryLabel,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            const Spacer(),
            Icon(
              CupertinoIcons.chevron_right,
              size: 14,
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

    await showCupertinoModalPopup(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final surface = CupertinoTheme.of(ctx).scaffoldBackgroundColor;
          final primary = CupertinoTheme.of(ctx).primaryColor;
          final label = ctx.appThemeColors.textPrimary;

          return ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(GlassRadius.xl),
              topRight: Radius.circular(GlassRadius.xl),
            ),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: GlassTokens.blurSigma, sigmaY: GlassTokens.blurSigma),
              child: Container(
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: GlassTokens.opacity),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(GlassRadius.xl),
                    topRight: Radius.circular(GlassRadius.xl),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 44,
                      alignment: Alignment.centerRight,
                      child: Row(
                        children: [
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          const Spacer(),
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            onPressed: () {
                              Navigator.pop(ctx);
                              provider.updatePlanReminder(
                                planId: currentPlan.id,
                                reminderEnabled: localEnabled,
                                reminderHour: localHour,
                                reminderMinute: localMinute,
                              );
                            },
                            child: Text('Save', style: TextStyle(color: primary)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 0.5,
                      color: context.appThemeColors.divider,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            'Enable Reminder',
                            style: TextStyle(
                              fontSize: 16,
                              color: label,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const Spacer(),
                          CupertinoSwitch(
                            value: localEnabled,
                            onChanged: (v) =>
                                setDialogState(() => localEnabled = v),
                            activeTrackColor: primary,
                          ),
                        ],
                      ),
                    ),
                    if (localEnabled)
                      SizedBox(
                        height: 216,
                        child: CupertinoDatePicker(
                          mode: CupertinoDatePickerMode.time,
                          initialDateTime: DateTime(
                            2026, 1, 1, localHour, localMinute,
                          ),
                          onDateTimeChanged: (dt) {
                            setDialogState(() {
                              localHour = dt.hour;
                              localMinute = dt.minute;
                            });
                          },
                        ),
                      ),
                  ],
                ),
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color, decoration: TextDecoration.none),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: labelColor, decoration: TextDecoration.none),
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
      statusColor = CupertinoColors.systemGreen;
      statusText = 'Completed';
      statusIcon = CupertinoIcons.check_mark_circled_solid;
    } else if (entry.status == EntryStatus.missed) {
      statusColor = CupertinoColors.systemRed;
      statusText = 'Missed';
      statusIcon = CupertinoIcons.exclamationmark_circle_fill;
    } else if (entryDate == todayDate) {
      statusColor = CupertinoColors.systemBlue;
      statusText = 'Today';
      statusIcon = CupertinoIcons.circle_filled;
    } else {
      statusColor = context.appThemeColors.textSecondary;
      statusText = 'Upcoming';
      statusIcon = CupertinoIcons.circle;
    }

    return GestureDetector(
      onTap: () => _navigateToChapter(context, entry.book, entry.chapter),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 48,
              child: Column(
                children: [
                  if (index > 0)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: context.appThemeColors.divider,
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(statusIcon, size: 14, color: statusColor),
                  ),
                  if (index < total - 1)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: context.appThemeColors.divider,
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                ],
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                margin: const EdgeInsets.fromLTRB(0, 0, 16, 8),
                decoration: BoxDecoration(
      color: context.appThemeColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: entryDate == todayDate
                        ? CupertinoColors.systemBlue.withValues(alpha: 0.4)
                        : context.appThemeColors.divider,
                  ),
                ),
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
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${entry.date.month}/${entry.date.day}/${entry.date.year}',
                            style: TextStyle(fontSize: 11, color: secondaryLabel, decoration: TextDecoration.none),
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
                            fontWeight: FontWeight.w500,
                            color: statusColor,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Text(
                          entry.status == EntryStatus.completed
                              ? 'Open →'
                              : 'Tap to read →',
                          style: TextStyle(fontSize: 10, color: primary, decoration: TextDecoration.none),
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
    if (total > 0 && completed == total) return CupertinoColors.systemGreen;
    if (_isOverdue(plan)) return CupertinoColors.systemRed;
    if (completed > 0) return CupertinoColors.systemBlue;
    return CupertinoColors.systemOrange;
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
      CupertinoPageRoute(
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
    GlassDialog.show(
      context,
      title: Text('Delete "${plan.name}"?'),
      content: const Text('This will remove the plan and all its progress.'),
      actions: [
        GlassDialogAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
        GlassDialogAction(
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
      CupertinoPageRoute(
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
