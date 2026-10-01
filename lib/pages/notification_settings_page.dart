import 'package:flutter/material.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _dailyVerseEnabled = false;
  int _notificationHour = 7;
  int _notificationMinute = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isNotificationEnabled();
    final time = await service.getNotificationTime();
    if (mounted) {
      setState(() {
        _dailyVerseEnabled = enabled;
        _notificationHour = time.hour;
        _notificationMinute = time.minute;
      });
    }
  }

  Future<void> _onDailyVerseToggled(bool value) async {
    final service = NotificationService.instance;
    await service.setNotificationEnabled(value);
    if (mounted) setState(() => _dailyVerseEnabled = value);

    if (value) {
      final granted = await service.requestPermissions();
      if (granted) {
        await service.scheduleDailyVerseNotification(force: true);
      } else {
        if (mounted) {
          setState(() => _dailyVerseEnabled = false);
          await service.setNotificationEnabled(false);
          _showPermissionRationale();
        }
      }
    } else {
      await service.cancelDailyVerseNotification();
    }
  }

  void _showPermissionRationale() {
    AppDialog.show(
      context,
      title: const Text('Permission Required'),
      content: const Text(
        'Notification permission is needed to send daily verse alerts. '
        'Please enable it in Settings.',
      ),
      actions: [
        AppDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    );
  }

  Future<void> _showTimePicker() async {
    final service = NotificationService.instance;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _notificationHour, minute: _notificationMinute),
    );

    if (picked != null) {
      _notificationHour = picked.hour;
      _notificationMinute = picked.minute;
      await service.setNotificationTime(
        hour: picked.hour,
        minute: picked.minute,
      );
      await service.scheduleDailyVerseNotification(force: true);
      setState(() {});
    }
  }

  Future<void> _testNotification() async {
    final service = NotificationService.instance;
    await service.showTestNotification();
  }

  void _navigateToPlanDetail(ReadingPlan plan) {
    Navigator.pushNamed(
      context,
      AppRoutes.readingPlanDetail,
      arguments: {'plan': plan.toJson()},
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      borderRadius: 16,
      child: Column(children: children),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: primary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: label,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryLabel,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
            if (onTap != null && trailing == null)
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: secondaryLabel,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(
        titleText: 'Notifications',
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, constraints) {
            if (constraints.maxWidth > 600) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDailyVerseSection(),
                        const SizedBox(height: 16),
                        _buildReadingPlanSection(),
                      ],
                    ),
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                children: [
                  _buildDailyVerseSection(),
                  const SizedBox(height: 8),
                  _buildReadingPlanSection(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDailyVerseSection() {
    return _buildSectionCard(
      children: [
        _buildRow(
          icon: Icons.notifications_active_outlined,
          title: 'Daily Verse',
          subtitle: 'Receive a daily Bible verse notification',
          trailing: Switch(
            value: _dailyVerseEnabled,
            onChanged: _onDailyVerseToggled,
          ),
        ),
        Divider(height: 1, color: context.appThemeColors.divider.withValues(alpha: 0.3)),
        _buildRow(
          icon: Icons.schedule_rounded,
          title: 'Notification Time',
          subtitle:
              '${_notificationHour.toString().padLeft(2, '0')}:${_notificationMinute.toString().padLeft(2, '0')}',
          onTap: _dailyVerseEnabled ? _showTimePicker : null,
        ),
        Divider(height: 1, color: context.appThemeColors.divider.withValues(alpha: 0.3)),
        _buildRow(
          icon: Icons.send_outlined,
          title: 'Test Notification',
          subtitle: 'Send a test notification now',
          onTap: _dailyVerseEnabled ? _testNotification : null,
        ),
      ],
    );
  }

  Widget _buildReadingPlanSection() {
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Consumer<ReadingPlanProvider>(
      builder: (context, provider, _) {
        final plansWithReminders = provider.plans
            .where((p) => p.reminderEnabled)
            .toList();

        return _buildSectionCard(
          children: [
            _buildRow(
              icon: Icons.menu_book_rounded,
              title: 'Reading Plan Reminders',
              subtitle: plansWithReminders.isEmpty
                  ? 'No reminders set'
                  : '${plansWithReminders.length} reminder(s) active',
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.readingPlanNew),
            ),
            if (plansWithReminders.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 40,
                      color: secondaryLabel.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No reading plan reminders yet.\nCreate a reading plan with reminders enabled.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: secondaryLabel,
                      ),
                    ),
                  ],
                ),
              ),
            for (int i = 0; i < plansWithReminders.length; i++) ...[
              if (i > 0)
                Divider(height: 1, color: context.appThemeColors.divider.withValues(alpha: 0.3)),
              _buildPlanReminderRow(plansWithReminders[i]),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPlanReminderRow(ReadingPlan plan) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    final timeStr =
        '${plan.reminderHour.toString().padLeft(2, '0')}:${plan.reminderMinute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: () => _navigateToPlanDetail(plan),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(Icons.book_outlined, color: primary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: label,
                    ),
                  ),
                  Text(
                    'Daily at $timeStr',
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: secondaryLabel),
          ],
        ),
      ),
    );
  }
}
