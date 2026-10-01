import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/home_page.dart';
import 'package:openbible/models/update_info.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/walkthrough_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/installer.dart';
import 'package:openbible/utils/update_service.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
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

  bool testerModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
    _loadBetaMode();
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

  Future<void> _checkForUpdate() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AppDialog(
        title: Text('Checking...'),
        content: Center(heightFactor: 1.5, child: CircularProgressIndicator()),
        actions: [],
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
    showDialog(
      context: context,
      builder: (_) => AppDialog(
        title: Text('Update Available (v${info.version})'),
        content: Text(info.releaseNotes),
        actions: [
          AppDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          AppDialogAction(
            isDefaultAction: true,
            onPressed: () async {
              Navigator.pop(context);
              await _downloadAndInstall(info);
            },
            child: const Text('Install Now'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstall(UpdateInfo info) async {
    final progressNotifier = ValueNotifier<double>(0.0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppDialog(
        title: const Text('Downloading update...'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (_, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  borderRadius: BorderRadius.circular(4),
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
        actions: const [],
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
    showDialog(
      context: context,
      builder: (_) => AppDialog(
        title: const Text('Up to Date'),
        content: const Text('You are running the latest version.'),
        actions: [
          AppDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AppDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          AppDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _getDatabaseStatusSubtitle() {
    final registry = DatabaseRegistryService();
    const required = [
      'strongs.sqlite',
      'cross_references.sqlite',
      'catena_commentaries.sqlite',
      'ethiopian_orthodox_lectionary.sqlite',
      'mekane_eyesus_lectionary.sqlite',
      'amh_references.sqlite',
    ];
    final missing = registry.getMissing(required);
    if (missing.isEmpty) {
      return 'Translations, daily readings & study resources';
    }
    return '${missing.length} resource(s) need download \u2014 Tap to manage';
  }

  void _showBetaTesterDialog(BuildContext context) {
    bool localTesterMode = testerModeEnabled;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: ((context, setDialogState) {
          return AppDialog(
            title: const Text("Beta Tester"),
            content: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Beta tester mode"),
                Switch(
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
              AppDialogAction(
                child: const Text("Close"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return AppCard(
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
    bool isDestructive = false,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final errorColor = Theme.of(context).colorScheme.error;
    final iconColor = isDestructive ? errorColor : primary;

    return InkWell(
      onTap: onTap,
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
                      color: isDestructive ? errorColor : label,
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
              Icon(Icons.chevron_right, size: 20, color: secondaryLabel),
          ],
        ),
      ),
    );
  }


  void _showFeedbackSheet() {
    _FeedbackSheetContent.show(context);
  }

  void _showWalkthroughsSheet(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    AppBottomSheet.show(
      context,
      title: 'Feature Walkthroughs',
      subtitle: 'Spotlight tours & guides for OpenBible',
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Text(
            'Explore the essential tools and controls in OpenBible. Tap any tour to launch the interactive spotlight tutorial.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ...WalkthroughService.availableTours.map((tour) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    tour.icon,
                    color: colorScheme.onPrimaryContainer,
                    size: 22,
                  ),
                ),
                title: Text(
                  tour.title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    tour.description,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                trailing: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    await WalkthroughService.reset(tour.id);
                    if (!context.mounted) return;
                    final homeState = HomePageState.of(context);
                    if (homeState != null) {
                      homeState.replayTour(tour.id);
                    }
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Start'),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.error,
              ),
              onPressed: () async {
                await WalkthroughService.resetAll();
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'All feature walkthroughs reset. They will reappear when you visit each page.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset All Walkthroughs'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final primary = Theme.of(context).colorScheme.primary;
    final appThemeProvider = context.appThemeProvider;
    return [
      _buildSectionCard(
        children: [
          _buildRow(
            icon: Icons.palette_outlined,
            title: 'Theme',
            subtitle: '${appThemeProvider.type.displayName} — Tap to browse',
            onTap: () => Navigator.pushNamed(context, AppRoutes.themeGallery),
            trailing: Icon(Icons.chevron_right, color: primary, size: 20),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.format_size_rounded,
            title: 'Font & Typography',
            subtitle:
                '${fontSettings.fontFamily} · ${fontSettings.fontSize.toStringAsFixed(1)} pt',
            onTap: () => Navigator.pushNamed(context, AppRoutes.fontSettings),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.visibility_outlined,
            title: 'Reading Mode',
            subtitle: 'Keep screen awake and reduce distractions',
            trailing: Consumer<ReadingModeProvider>(
              builder: (_, rm, _) => Switch(
                value: rm.isReadingMode,
                onChanged: (_) => rm.toggleReadingMode(),
              ),
            ),
          ),
        ],
      ),
      _buildSectionCard(
        children: [
          _buildRow(
            icon: Icons.auto_stories_rounded,
            title: 'Bibles & Study Resources',
            subtitle: _getDatabaseStatusSubtitle(),
            onTap: () => Navigator.pushNamed(context, AppRoutes.resourcesHub),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.sync_alt_rounded,
            title: 'Backup, Export & Share',
            subtitle: 'Share Bibles & resources, export/import databases & Hive data',
            onTap: () => Navigator.pushNamed(context, AppRoutes.backup),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Daily verse & reading plan reminders',
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.notificationSettings),
          ),
        ],
      ),
      _buildSectionCard(
        children: [
          _buildRow(
            icon: Icons.tour_outlined,
            title: 'Feature Walkthroughs',
            subtitle: 'Replay in-app spotlight guides & tutorials',
            onTap: () => _showWalkthroughsSheet(context),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.info_outline,
            title: 'About OpenBible',
            subtitle: 'Developer, designer & app information',
            onTap: () => Navigator.pushNamed(context, AppRoutes.about),
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.download_outlined,
            title: 'Check for Update',
            subtitle: 'Check if a new version is available',
            onTap: _checkForUpdate,
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.help_outline,
            title: 'Feedback',
            subtitle: 'Send feedback for developer',
            onTap: _showFeedbackSheet,
          ),
          Container(height: 0.5, color: context.appThemeColors.divider),
          _buildRow(
            icon: Icons.favorite_outline,
            title: 'Support the Developer',
            subtitle: 'Buy me a coffee via Gursha',
            onTap: () => launchUrl(
              Uri.parse('https://www.gurshaplus.com/josepht273'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
      const SizedBox(height: 160),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: GestureDetector(
          onTap: () => _showBetaTesterDialog(context),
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
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "BETA",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                )
              : const Text("Settings"),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            if (isWide) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: context.appThemeColors.textPrimary,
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

class _FeedbackSheetContent extends StatefulWidget {
  const _FeedbackSheetContent();

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show(
      context,
      title: 'Feedback',
      maxHeight: MediaQuery.of(context).size.height * 0.75,
      child: const _FeedbackSheetContent(),
    );
  }

  @override
  State<_FeedbackSheetContent> createState() => _FeedbackSheetContentState();
}

class _FeedbackSheetContentState extends State<_FeedbackSheetContent> {
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  int _rating = 0;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String _getPlatform() {
    try {
      if (Platform.isAndroid) return "android";
      if (Platform.isIOS) return "ios";
      if (Platform.isLinux) return "linux";
      if (Platform.isMacOS) return "macos";
      if (Platform.isWindows) return "windows";
    } catch (_) {}
    return "web";
  }

  Future<void> _submit() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final body = <String, String>{
        "message": message,
        "platform": _getPlatform(),
      };
      if (_rating > 0) body["rating"] = _rating.toString();
      final email = _emailController.text.trim();
      if (email.isNotEmpty) body["email"] = email;

      final response = await http.post(
        Uri.parse("https://open-bible-mu.vercel.app/api/feedback"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (mounted) {
        if (response.statusCode == 200) {
          setState(() => _sent = true);
        } else {
          setState(
            () => _error = "Server returned error (${response.statusCode}).",
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = "Could not connect. Please check your connection.",
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final bg = context.appThemeColors.cardBackground;
    final errorColor = Theme.of(context).colorScheme.error;

    if (_sent) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 64, color: primary),
            const SizedBox(height: 16),
            const Text(
              "Thank you!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Your feedback has been sent.",
              style: TextStyle(fontSize: 15, decoration: TextDecoration.none),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Done"),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _rating;
              return IconButton(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onPressed: () => setState(() => _rating = filled ? i : i + 1),
                icon: Icon(
                  filled ? Icons.star : Icons.star_border,
                  size: 32,
                  color: filled ? Colors.amber : Colors.grey,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: "Email (optional)",
              filled: true,
              fillColor: bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _messageController,
            keyboardType: TextInputType.multiline,
            maxLines: 4,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              hintText: "Describe your feedback...",
              filled: true,
              fillColor: bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          if (_error != null) ...[
            Text(
              _error!,
              style: TextStyle(
                color: errorColor,
                fontSize: 13,
                decoration: TextDecoration.none,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _sending ? null : _submit,
            child: _sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("Send Feedback"),
          ),
        ],
      ),
    );
  }
}
