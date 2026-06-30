import 'package:flutter/cupertino.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/glass_bottom_sheet.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_dialog.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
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
    GlassDialog.show(
      context,
      title: const Text('Permission Required'),
      content: const Text(
        'Notification permission is needed to send daily verse alerts. '
        'Please enable it in Settings.',
      ),
      actions: [
        GlassDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    );
  }

  Future<void> _showTimePicker() async {
    final service = NotificationService.instance;

    final picked = await GlassBottomSheet.show<({int hour, int minute})>(
      context,
      title: 'Select Time',
      child: SizedBox(
        height: 216,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.time,
          initialDateTime: DateTime(
            2026,
            1,
            1,
            _notificationHour,
            _notificationMinute,
          ),
          onDateTimeChanged: (dt) {
            _notificationHour = dt.hour;
            _notificationMinute = dt.minute;
          },
        ),
      ),
      bottom: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onPressed: () {
          Navigator.pop(context, (
            hour: _notificationHour,
            minute: _notificationMinute,
          ));
        },
        child: const Text('Done'),
      ),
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
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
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
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: label,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryLabel,
                        decoration: TextDecoration.none,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
            if (onTap != null && trailing == null)
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: secondaryLabel,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = context.appThemeColors.textPrimary;

    return CupertinoPageScaffold(
      backgroundColor: context.appThemeColors.surface,
      navigationBar: GlassNavigationBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.back),
          onPressed: () => Navigator.pop(context),
        ),
        middle: const Text('Notifications'),
      ),
      child: SafeArea(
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
                        Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 24),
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
    final primary = CupertinoTheme.of(context).primaryColor;

    return _buildSectionCard(
      children: [
        _buildRow(
          icon: CupertinoIcons.bell_fill,
          title: 'Daily Verse',
          subtitle: 'Receive a daily Bible verse notification',
          trailing: CupertinoSwitch(
            value: _dailyVerseEnabled,
            onChanged: _onDailyVerseToggled,
            activeTrackColor: primary,
          ),
        ),
        Container(height: 0.5, color: context.appThemeColors.divider),
        _buildRow(
          icon: CupertinoIcons.clock,
          title: 'Notification Time',
          subtitle:
              '${_notificationHour.toString().padLeft(2, '0')}:${_notificationMinute.toString().padLeft(2, '0')}',
          onTap: _dailyVerseEnabled ? _showTimePicker : null,
        ),
        Container(height: 0.5, color: context.appThemeColors.divider),
        _buildRow(
          icon: CupertinoIcons.bell,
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
              icon: CupertinoIcons.book_fill,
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
                      CupertinoIcons.bell_slash,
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
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            for (int i = 0; i < plansWithReminders.length; i++) ...[
              if (i > 0)
                Container(height: 0.5, color: context.appThemeColors.divider),
              _buildPlanReminderRow(plansWithReminders[i]),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPlanReminderRow(ReadingPlan plan) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    final timeStr =
        '${plan.reminderHour.toString().padLeft(2, '0')}:${plan.reminderMinute.toString().padLeft(2, '0')}';

    return GestureDetector(
      onTap: () => _navigateToPlanDetail(plan),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(CupertinoIcons.book, color: primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: TextStyle(
                      fontSize: 16,
                      color: label,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  Text(
                    'Daily at $timeStr',
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryLabel,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: 16, color: secondaryLabel),
          ],
        ),
      ),
    );
  }
}
