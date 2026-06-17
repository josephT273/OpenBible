import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/models/update_info.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/installer.dart';
import 'package:openbible/utils/update_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String appName = '';
  String packageName = '';
  String version = '';
  String buildNumber = '';

  bool _notificationEnabled = false;
  int _notificationHour = 7;
  int _notificationMinute = 0;
  bool testerModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
    _loadBetaMode();
    _loadNotificationSettings();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        appName = info.appName;
        packageName = info.packageName;
        version = info.version;
        buildNumber = info.buildNumber;
      });
    }
  }

  Future<void> _loadBetaMode() async {
    final box = await Hive.openBox('settings');
    final enabled = box.get('beta_tester_mode', defaultValue: false) as bool;
    if (mounted) setState(() => testerModeEnabled = enabled);
  }

  Future<void> _loadNotificationSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isNotificationEnabled();
    final time = await service.getNotificationTime();
    if (mounted) {
      setState(() {
        _notificationEnabled = enabled;
        _notificationHour = time.hour;
        _notificationMinute = time.minute;
      });
    }
  }

  Future<void> _onNotificationEnabledChanged(bool value) async {
    final service = NotificationService.instance;
    await service.setNotificationEnabled(value);
    if (mounted) setState(() => _notificationEnabled = value);

    if (value) {
      await service.requestPermissions();
      await service.scheduleDailyVerseNotification(force: true);
    } else {
      await service.cancelDailyVerseNotification();
    }
  }

  Future<void> _showNotificationTimePicker() async {
    final service = NotificationService.instance;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final primary = CupertinoTheme.of(context).primaryColor;

    final picked = await showCupertinoModalPopup<({int hour, int minute})>(
      context: context,
      builder: (_) => Container(
        height: 280,
        color: surface,
        child: Column(
          children: [
            Container(
              height: 44,
              alignment: Alignment.centerRight,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                onPressed: () => Navigator.pop(context, (
                  hour: _notificationHour,
                  minute: _notificationMinute,
                )),
                child: Text('Done', style: TextStyle(color: primary)),
              ),
            ),
            Expanded(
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
          ],
        ),
      ),
    );

    if (picked != null) {
      await service.setNotificationTime(
        hour: picked.hour,
        minute: picked.minute,
      );
      if (mounted) {
        setState(() {
          _notificationHour = picked.hour;
          _notificationMinute = picked.minute;
        });
      }
      await service.scheduleDailyVerseNotification(force: true);
    }
  }

  Future<void> _testNotification() async {
    final service = NotificationService.instance;
    await service.showTestNotification();
  }

  Future<void> _checkForUpdate() async {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const CupertinoAlertDialog(
        title: Text('Checking...'),
        content: CupertinoActivityIndicator(),
      ),
    );

    try {
      final current = await UpdateService.getCurrentVersion();
      final updateInfo = await UpdateService.fetchUpdateInfo(
        isBeta: testerModeEnabled,
      );

      if (mounted) Navigator.pop(context);

      if (updateInfo != null &&
          UpdateService.isNewerVersion(current, updateInfo.version)) {
        _showManualUpdateDialog(updateInfo);
      } else {
        _showUpToDateDialog();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showError('Check failed: $e');
      }
    }
  }

  void _showManualUpdateDialog(UpdateInfo info) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('Update Available (v${info.version})'),
        content: Text(info.releaseNotes),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Later'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              _downloadAndInstall(info);
            },
            child: const Text('Install Now'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstall(UpdateInfo info) async {
    final progressNotifier = ValueNotifier<double>(0.0);

    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Downloading update...'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (_, value, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 6,
                    child: Row(
                      children: [
                        Flexible(
                          flex: (value * 100).round().clamp(0, 100),
                          child: Container(color: CupertinoColors.activeBlue),
                        ),
                        if (value < 1.0)
                          Flexible(
                            flex: (100 - (value * 100).round()).clamp(0, 100),
                            child: Container(
                              color: CupertinoColors.systemGrey5,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (_, value, _) =>
                  Text('${(value * 100).toStringAsFixed(0)}%'),
            ),
          ],
        ),
      ),
    );

    final localPath = await UpdateService.downloadUpdate(
      info,
      onProgress: (p) => progressNotifier.value = p,
    );

    if (mounted) Navigator.pop(context);

    if (localPath == null) {
      _showError('Download failed. Please try again later.');
      return;
    }

    final isValid = await UpdateService.verifyFileHash(
      localPath,
      info.fileHash,
    );
    if (!isValid) {
      _showError('Downloaded file is corrupted. Please try again.');
      return;
    }

    try {
      await PlatformInstaller.installUpdate(localPath);
    } catch (e) {
      _showError('Installation failed: $e');
    }
  }

  void _showUpToDateDialog() {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Up to Date'),
        content: const Text('You are running the latest version.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showBetaTesterDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) {
        bool localTesterMode = testerModeEnabled;

        return StatefulBuilder(
          builder: ((context, setDialogState) {
            return CupertinoAlertDialog(
              title: const Text("Want to be Tester?"),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Beta tester mode"),
                  CupertinoSwitch(
                    value: localTesterMode,
                    onChanged: (value) {
                      setDialogState(() {
                        localTesterMode = value;
                      });
                      setState(() {
                        testerModeEnabled = value;
                      });
                      Hive.openBox(
                        'settings',
                      ).then((box) => box.put('beta_tester_mode', value));
                    },
                  ),
                ],
              ),
              actions: [
                CupertinoDialogAction(
                  child: const Text("Close"),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            );
          }),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text("About"),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'App Name: $appName',
              style: TextStyle(decoration: TextDecoration.none),
            ),
            Text(
              'Package: $packageName',
              style: TextStyle(decoration: TextDecoration.none),
            ),
            Text(
              'Version: $version',
              style: TextStyle(decoration: TextDecoration.none),
            ),
            Text(
              'Build: $buildNumber',
              style: TextStyle(decoration: TextDecoration.none),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(
    BuildContext context,
    FontSettingsProvider fontSettings,
  ) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Reset Font Settings'),
        content: const Text(
          'Are you sure you want to reset all font settings to default?',
          style: TextStyle(decoration: TextDecoration.none),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              fontSettings.resetToDefaults();
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.appThemeColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final iconColor = isDestructive ? CupertinoColors.destructiveRed : primary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: isDestructive
                          ? CupertinoColors.destructiveRed
                          : label,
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

  Widget _buildFontPreview(FontSettingsProvider fontSettings) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final fillColor = context.appThemeColors.surface;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final primary = CupertinoTheme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.appThemeColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.textformat, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Preview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: context.appThemeColors.divider.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The Lord is my shepherd; I shall not want.',
                  style: TextStyle(
                    fontSize: fontSettings.fontSize + 2,
                    fontWeight: fontSettings.fontWeight,
                    color: label,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Psalm 23:1',
                  style: TextStyle(
                    fontSize: fontSettings.fontSize - 2,
                    fontWeight: FontWeight.w400,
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

  Widget _buildFontSizeSlider(FontSettingsProvider fontSettings) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final primary = CupertinoTheme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.appThemeColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.textformat_size, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Size',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              Text(
                '${fontSettings.fontSize.round()}px',
                style: TextStyle(
                  fontSize: 14,
                  color: primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CupertinoSlider(
            value: fontSettings.fontSize,
            min: FontSettingsProvider.minFontSize,
            max: FontSettingsProvider.maxFontSize,
            divisions:
                ((FontSettingsProvider.maxFontSize -
                            FontSettingsProvider.minFontSize) /
                        0.5)
                    .round(),
            activeColor: primary,
            onChanged: (double value) => fontSettings.setFontSize(value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Small',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryLabel,
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                'Large',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryLabel,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFontWeightSelector(FontSettingsProvider fontSettings) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;
    final primary = CupertinoTheme.of(context).primaryColor;
    final onPrimary = CupertinoTheme.of(context).primaryContrastingColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.appThemeColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.bold, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Weight',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FontSettingsProvider.availableFontWeights.map((
              FontWeight weight,
            ) {
              final isSelected = fontSettings.fontWeight == weight;
              return GestureDetector(
                onTap: () => fontSettings.setFontWeight(weight),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primary
                        : context.appThemeColors.divider.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    fontSettings.getFontWeightName(weight),
                    style: TextStyle(
                      fontWeight: weight,
                      color: isSelected ? onPrimary : label,
                      fontSize: 13,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFontFamilySelector(FontSettingsProvider fontSettings) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = context.appThemeColors.textPrimary;
    final primary = CupertinoTheme.of(context).primaryColor;
    final onPrimary = CupertinoTheme.of(context).primaryContrastingColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.appThemeColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.textformat, color: primary),
              const SizedBox(width: 8),
              Text(
                'Font Family',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FontSettingsProvider.availableFonts.map((font) {
              final name = font['name']!;
              final isSelected = fontSettings.fontFamily == name;
              return GestureDetector(
                onTap: () => fontSettings.setFontFamily(name),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primary
                        : context.appThemeColors.divider.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    name,
                    style: TextStyle(
                      color: isSelected ? onPrimary : label,
                      fontSize: 13,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final primary = CupertinoTheme.of(context).primaryColor;
    final appThemeProvider = context.appThemeProvider;
    return [
      _buildFontPreview(fontSettings),
      _buildFontFamilySelector(fontSettings),
      _buildFontSizeSlider(fontSettings),
      _buildFontWeightSelector(fontSettings),

      _buildSectionCard(
        children: [
          _buildRow(
            icon: CupertinoIcons.paintbrush_fill,
            title: 'Theme',
            subtitle: '${appThemeProvider.type.displayName} — Tap to browse',
            onTap: () => Navigator.pushNamed(context, AppRoutes.themeGallery),
            trailing: Icon(
              CupertinoIcons.chevron_forward,
              color: primary,
              size: 18,
            ),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),

          _buildRow(
            icon: CupertinoIcons.eye_fill,
            title: 'Reading Mode',
            subtitle: 'Keep screen awake and reduce distractions',
            trailing: Consumer<ReadingModeProvider>(
              builder: (_, rm, _) => CupertinoSwitch(
                value: rm.isReadingMode,
                onChanged: (_) => rm.toggleReadingMode(),
                activeTrackColor: primary,
              ),
            ),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),

          _buildRow(
            icon: CupertinoIcons.book_fill,
            title: 'Bible Manager',
            subtitle: 'Download and manage Bible versions',
            onTap: () => Navigator.pushNamed(context, AppRoutes.manager),
          ),

          if (testerModeEnabled) ...[
            Container(height: 0.5, color: context.appThemeColors.divider),

            _buildRow(
              icon: CupertinoIcons.bell_fill,
              title: 'Enable Notifications',
              subtitle: 'Receive a daily Bible verse notification',
              trailing: CupertinoSwitch(
                value: _notificationEnabled,
                onChanged: _onNotificationEnabledChanged,
                activeTrackColor: primary,
              ),
            ),
            Container(height: 0.5, color: context.appThemeColors.divider),
            _buildRow(
              icon: CupertinoIcons.clock,
              title: 'Notification Time',
              subtitle:
                  '${_notificationHour.toString().padLeft(2, '0')}:${_notificationMinute.toString().padLeft(2, '0')}',
              onTap: _notificationEnabled ? _showNotificationTimePicker : null,
            ),
            Container(height: 0.5, color: context.appThemeColors.divider),
            _buildRow(
              icon: CupertinoIcons.bell,
              title: 'Test Notification',
              subtitle: 'Send a test notification now',
              onTap: _notificationEnabled ? _testNotification : null,
            ),
          ],
        ],
      ),
      _buildSectionCard(
        children: [
          _buildRow(
            icon: CupertinoIcons.info_circle,
            title: 'About',
            subtitle: 'App version and information',
            onTap: () => _showAboutDialog(context),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: CupertinoIcons.cloud_download,
            title: 'Check for Update',
            subtitle: 'Check if a new version is available',
            onTap: _checkForUpdate,
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: CupertinoIcons.question_circle,
            title: 'Feedback',
            subtitle: 'Send feedback for developer',
            onTap: () => Navigator.pushNamed(context, AppRoutes.feedback),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: CupertinoIcons.heart_fill,
            title: 'Support the Developer',
            subtitle: 'Buy me a coffee via Gursha',
            onTap: () => launchUrl(
              Uri.parse('https://www.gurshaplus.com/josepht273'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
      _buildSectionCard(
        children: [
          _buildRow(
            icon: CupertinoIcons.arrow_counterclockwise,
            title: 'Reset Font Settings',
            subtitle: 'Restore default font settings',
            onTap: () => _showResetDialog(context, fontSettings),
            isDestructive: true,
          ),
        ],
      ),
      const SizedBox(height: 160),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final label = context.appThemeColors.textPrimary;

    return CupertinoPageScaffold(
      backgroundColor: context.appThemeColors.surface,
      navigationBar: CupertinoNavigationBar(
        middle: GestureDetector(
          child: testerModeEnabled
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Settings"),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemYellow,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "BETA",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                )
              : const Text("Settings"),
          onLongPress: () => _showBetaTesterDialog(context),
        ),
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
                          'Settings',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: label,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ..._buildContent(context),
                      ],
                    ),
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              child: Column(children: _buildContent(context)),
            );
          },
        ),
      ),
    );
  }
}
