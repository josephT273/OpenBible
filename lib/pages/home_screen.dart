import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/update_info.dart';
import 'package:openbible/models/walkthrough_step.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/services/walkthrough_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/installer.dart';
import 'package:openbible/utils/update_service.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:openbible/widgets/daily_verse_widget.dart';
import 'package:openbible/widgets/reading_plan_progress_widget.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
bool _isUpdateDialogShowing = false;

/// Hive keys for update snooze
const String _snoozeUntilKey = 'update_snooze_until';
const String _snoozeCountKey = 'update_snooze_count';
const String _snoozeVersionKey = 'update_snooze_version';

/// Snooze duration that grows with each dismiss
Duration _snoozeDuration(int count) {
  const durations = [
    Duration(days: 1),
    Duration(days: 3),
    Duration(days: 7),
    Duration(days: 30),
  ];
  return durations[count.clamp(0, durations.length - 1)];
}

Future<Box> _settingsBox() => Hive.openBox('settings');

Future<void> _saveSnooze(String version) async {
  final box = await _settingsBox();
  final count = (box.get(_snoozeCountKey, defaultValue: 0) as int) + 1;
  final until = DateTime.now()
      .add(_snoozeDuration(count))
      .millisecondsSinceEpoch;
  await box.put(_snoozeUntilKey, until);
  await box.put(_snoozeCountKey, count);
  await box.put(_snoozeVersionKey, version);
}

Future<bool> _isSnoozed(String version) async {
  final box = await _settingsBox();
  final savedVersion = box.get(_snoozeVersionKey) as String?;
  // Reset snooze if the available version changed
  if (savedVersion != version) return false;
  final until = box.get(_snoozeUntilKey) as int?;
  if (until == null) return false;
  return DateTime.now().millisecondsSinceEpoch < until;
}

Timer? _backgroundTimer;

void _startBackgroundCheck() {
  _backgroundTimer?.cancel();
  Future.delayed(const Duration(seconds: 3), _checkForUpdateAndPrompt);
  _backgroundTimer = Timer.periodic(const Duration(hours: 4), (timer) async {
    await _checkForUpdateAndPrompt();
  });
}

Future<void> _checkForUpdateAndPrompt() async {
  if (navigatorKey.currentContext == null) return;
  try {
    final box = await _settingsBox();
    final isBeta = box.get('beta_tester_mode', defaultValue: false) as bool;
    final current = await UpdateService.getCurrentVersion();
    final updateInfo = await UpdateService.fetchUpdateInfo(isBeta: isBeta);

    if (updateInfo != null &&
        UpdateService.isNewerVersion(current, updateInfo.version)) {
      if (!_isUpdateDialogShowing && !await _isSnoozed(updateInfo.version)) {
        _isUpdateDialogShowing = true;
        _showUpdateDialog(updateInfo);
      }
    }
  } catch (e) {
    debugPrint('Update check failed: $e');
  }
}

void _showUpdateDialog(UpdateInfo info) {
  final ctx = navigatorKey.currentContext;
  if (ctx == null) return;
  _isUpdateDialogShowing = true;
  showDialog(
    context: ctx,
    builder: (_) => AppDialog(
      title: Text('Update Available (v${info.version})'),
      content: Text(info.releaseNotes),
      actions: [
        AppDialogAction(
          onPressed: () {
            _isUpdateDialogShowing = false;
            _saveSnooze(info.version);
            Navigator.pop(ctx);
          },
          child: const Text('Later'),
        ),
        AppDialogAction(
          isDefaultAction: true,
          onPressed: () async {
            _isUpdateDialogShowing = false;
            Navigator.pop(ctx);
            await _downloadAndInstall(info);
          },
          child: const Text('Install Now'),
        ),
      ],
    ),
  );
}

Future<void> _downloadAndInstall(UpdateInfo info) async {
  _isUpdateDialogShowing = true;
  final progressNotifier = ValueNotifier<double>(0.0);

  final ctx = navigatorKey.currentContext;
  if (ctx == null) return;

  showDialog(
    context: ctx,
    barrierDismissible: false,
    builder: (_) => AppDialog(
      title: const Text('Downloading update...'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          ValueListenableBuilder<double>(
            valueListenable: progressNotifier,
            builder: (context, value, child) {
              return LinearProgressIndicator(
                value: value,
                borderRadius: BorderRadius.circular(4),
              );
            },
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<double>(
            valueListenable: progressNotifier,
            builder: (context, value, child) =>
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

  if (navigatorKey.currentContext != null) {
    Navigator.pop(navigatorKey.currentContext!);
  }

  if (localPath == null) {
    _isUpdateDialogShowing = false;
    _showErrorDialog('Download failed. Please try again later.');
    return;
  }

  final isValid = await UpdateService.verifyFileHash(localPath, info.fileHash);
  if (!isValid) {
    _isUpdateDialogShowing = false;
    _showErrorDialog('Downloaded file is corrupted. Please try again.');
    return;
  }

  try {
    await PlatformInstaller.installUpdate(localPath);
  } catch (e) {
    _isUpdateDialogShowing = false;
    _showErrorDialog('Installation failed: $e');
  }
}

void _showErrorDialog(String message) {
  final ctx = navigatorKey.currentContext;
  if (ctx == null) return;
  showDialog(
    context: ctx,
    builder: (_) => AppDialog(
      title: const Text('Update Failed'),
      content: Text(message),
      actions: [
        AppDialogAction(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  List<Note> _recentNotes = [];
  bool _isLoadingNotes = true;
  bool _isBetaTester = false;

  final GlobalKey _streakKey = GlobalKey();
  final GlobalKey _quickActionsKey = GlobalKey();
  final GlobalKey _dailyVerseKey = GlobalKey();
  final GlobalKey _readingPlanKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadRecentNotes();
    NoteDatabase().addListener(_loadRecentNotes);
    _loadBetaMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startBackgroundCheck();
    });
  }

  Future<void> _triggerWalkthroughIfFirstTime() async {
    if (!mounted) return;
    final homeState = HomePageState.of(context);
    if (homeState != null && homeState.currentIndex != 0) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    await WalkthroughService.showIfFirstTime(
      context,
      featureId: WalkthroughService.tourHome,
      steps: _buildHomeWalkthroughSteps(),
      initialDelay: const Duration(milliseconds: 1000),
    );
  }

  /// Triggers or replays the Home screen feature walkthrough.
  Future<void> startTour({bool force = true}) async {
    if (!mounted) return;
    if (force) {
      await WalkthroughService.reset(WalkthroughService.tourHome);
      await WalkthroughService.show(
        context,
        featureId: WalkthroughService.tourHome,
        steps: _buildHomeWalkthroughSteps(),
      );
    } else {
      await _triggerWalkthroughIfFirstTime();
    }
  }

  List<WalkthroughStep> _buildHomeWalkthroughSteps() {
    return [
      WalkthroughStep(
        targetKey: _streakKey,
        title: 'Daily Reading Streak',
        description:
            'Keep your Bible habit strong! Read scripture every day to build your streak and stay motivated.',
        icon: Icons.local_fire_department_rounded,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 20,
      ),
      WalkthroughStep(
        targetKey: _quickActionsKey,
        title: 'Quick Access',
        description:
            'Quickly jump into Bible reading, reading plans, church lectionaries, or the study resources hub.',
        icon: Icons.explore_rounded,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 16,
      ),
      WalkthroughStep(
        targetKey: _dailyVerseKey,
        title: 'Verse of the Day',
        description:
            'Receive daily inspiration from God\'s Word. Tap to open in context, bookmark, or share with friends.',
        icon: Icons.auto_awesome_rounded,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 16,
      ),
      WalkthroughStep(
        targetKey: _readingPlanKey,
        title: 'Reading Progress',
        description:
            'Follow structured Bible reading plans, track daily chapters, and monitor your spiritual journey.',
        icon: Icons.track_changes_rounded,
        shape: WalkthroughShape.roundedRectangle,
        borderRadius: 16,
      ),
    ];
  }

  @override
  void dispose() {
    NoteDatabase().removeListener(_loadRecentNotes);
    _backgroundTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadBetaMode() async {
    final box = await Hive.openBox('settings');
    final enabled = box.get('beta_tester_mode', defaultValue: false) as bool;
    if (mounted) setState(() => _isBetaTester = enabled);
  }

  Future<void> _loadRecentNotes() async {
    final allNotes = NoteDatabase().notes;
    final sorted = List<Note>.from(allNotes)
      ..sort((a, b) => b.lastModified.compareTo(a.lastModified));
    if (mounted) {
      setState(() {
        _recentNotes = sorted.take(3).toList();
        _isLoadingNotes = false;
      });
    }
  }

  Future<void> _addNote(Map<String, dynamic> result) async {
    final title = result["title"] as String? ?? "";
    final content = result["content"] as String? ?? "";
    if (title.isEmpty && content.isEmpty) return;
    final localId = result["localId"] as int?;
    final existingId = result["id"] as int?;
    final now = DateTime.now();
    if (localId != null) {
      await NoteDatabase().updateNote(
        Note(
          id: existingId,
          localId: localId,
          title: title,
          content: content,
          verse: result["verse"] as String?,
          verseReference: result["verseReference"] as String?,
          book: result["book"] as String?,
          chapter: result["chapter"] as int?,
          verseNumber: result["verseNumber"] as String?,
          date: now,
          lastModified: now,
          isBookmark: false,
          isLocalOnly: true,
        ),
      );
    } else {
      await NoteDatabase().addNote(
        Note(
          title: title,
          content: content,
          verse: result["verse"] as String?,
          verseReference: result["verseReference"] as String?,
          book: result["book"] as String?,
          chapter: result["chapter"] as int?,
          verseNumber: result["verseNumber"] as String?,
          date: now,
          isBookmark: false,
          isLocalOnly: true,
        ),
      );
    }
    await _loadRecentNotes();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  IconData get _greetingIcon {
    final hour = DateTime.now().hour;
    if (hour < 12) return Icons.wb_sunny_rounded;
    if (hour < 17) return Icons.wb_twilight_rounded;
    return Icons.nights_stay_rounded;
  }

  String _formattedDate() {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  Widget _buildDateHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(
        _formattedDate(),
        style: textTheme.labelLarge?.copyWith(
          color: secondaryLabel,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      key: _quickActionsKey,
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildQuickActionItem(
            context: context,
            icon: Icons.menu_book_rounded,
            title: 'Read Bible',
            subtitle: 'Open Scripture',
            iconColor: colorScheme.primary,
            containerColor: colorScheme.primary.withValues(alpha: 0.12),
            onTap: () => HomePageState.of(context)?.goToBible(),
          ),
          const SizedBox(width: 10),
          _buildQuickActionItem(
            context: context,
            icon: Icons.track_changes_rounded,
            title: 'Reading Plans',
            subtitle: 'Daily guidance',
            iconColor: Colors.teal,
            containerColor: Colors.teal.withValues(alpha: 0.12),
            onTap: () => Navigator.pushNamed(context, AppRoutes.readingPlans),
          ),
          const SizedBox(width: 10),
          _buildQuickActionItem(
            context: context,
            icon: Icons.calendar_today_rounded,
            title: 'Daily Readings',
            subtitle: 'Church Lectionary',
            iconColor: Colors.deepPurple,
            containerColor: Colors.deepPurple.withValues(alpha: 0.12),
            onTap: () => Navigator.pushNamed(context, AppRoutes.lectionary),
          ),
          const SizedBox(width: 10),
          _buildQuickActionItem(
            context: context,
            icon: Icons.school_rounded,
            title: 'Study Hub',
            subtitle: 'Resources & Tools',
            iconColor: Colors.indigo,
            containerColor: Colors.indigo.withValues(alpha: 0.12),
            onTap: () => Navigator.pushNamed(context, AppRoutes.resourcesHub),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color containerColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 136,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: context.appThemeColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final labelColor = context.appThemeColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: labelColor,
              letterSpacing: 0.2,
            ),
          ),
          if (trailing != null) ...[
            const Spacer(),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _buildStudyBanner(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.resourcesHub),
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary.withValues(alpha: 0.16),
                    colorScheme.secondary.withValues(alpha: 0.16),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                color: colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Study Resources Hub',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: context.appThemeColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Concordance, Catena commentaries, cross-references & translations.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: context.appThemeColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: context.appThemeColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentNotes(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final labelColor = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final theme = Theme.of(context);

    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: primary, size: 22),
              const SizedBox(width: 8),
              Text(
                "Personal Notes",
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                ),
              ),
              const Spacer(),
              if (_recentNotes.isNotEmpty)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => HomePageState.of(context)?.goToTab(3),
                  child: const Text('View All', style: TextStyle(fontSize: 12)),
                ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () async {
                  final result = await Navigator.pushNamed(
                    context,
                    AppRoutes.noteEdit,
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    await _addNote(result);
                  }
                },
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  color: primary,
                  size: 22,
                ),
                tooltip: 'Add note',
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_isLoadingNotes)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_recentNotes.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 20,
                horizontal: 16,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.25,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 34,
                    color: secondaryLabel.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "No personal notes yet",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "Jot down prayers, insights, or thoughts as you read.",
                    style: TextStyle(fontSize: 11.5, color: secondaryLabel),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.noteEdit,
                      );
                      if (result != null && result is Map<String, dynamic>) {
                        await _addNote(result);
                      }
                    },
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text("New Note"),
                  ),
                ],
              ),
            )
          else
            Column(
              children: _recentNotes.map((note) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () async {
                      final result = await Navigator.pushNamed(
                        context,
                        AppRoutes.noteEdit,
                        arguments: {'note': note.toJson()},
                      );
                      if (result != null && result is Map<String, dynamic>) {
                        await _addNote(result);
                      }
                      await _loadRecentNotes();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  note.title.isNotEmpty
                                      ? note.title
                                      : 'Untitled Note',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: labelColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (note.verseReference != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.bookmark_rounded,
                                        size: 11,
                                        color: primary,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        note.verseReference!,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (note.content.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(
                              note.content,
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryLabel,
                                height: 1.35,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideContent = screenWidth > 800;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: context.appThemeColors.background,
      appBar: AppTopBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_greetingIcon, size: 20, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              _greeting,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            if (_isBetaTester) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  border: Border.all(color: Colors.amber.shade700, width: 0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "BETA",
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.amber.shade900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search scripture',
            onPressed: () => HomePageState.of(context)?.goToTab(2),
          ),
          Consumer<AppStreakProvider>(
            builder: (context, provider, _) => KeyedSubtree(
              key: _streakKey,
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.deepOrange.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Colors.deepOrange,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.currentStreak}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: isWideContent
            ? SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildDateHeader(context),
                            const SizedBox(height: 8),
                            _buildSectionHeader(
                              context: context,
                              icon: Icons.auto_awesome_rounded,
                              title: 'Verse of the Day',
                            ),
                            DailyVerseWidget(key: _dailyVerseKey),
                            const SizedBox(height: 8),
                            _buildSectionHeader(
                              context: context,
                              icon: Icons.track_changes_rounded,
                              title: 'Reading Progress',
                              trailing: TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.readingPlans,
                                ),
                                child: const Text(
                                  'All Plans',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            ReadingPlanProgressWidget(key: _readingPlanKey),
                            const SizedBox(height: 8),
                            _buildStudyBanner(context),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildSectionHeader(
                              context: context,
                              icon: Icons.explore_rounded,
                              title: 'Quick Access',
                            ),
                            _buildQuickActions(context),
                            const SizedBox(height: 8),
                            _buildRecentNotes(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 4),
                    _buildDateHeader(context),
                    const SizedBox(height: 8),
                    _buildQuickActions(context),
                    const SizedBox(height: 8),
                    _buildSectionHeader(
                      context: context,
                      icon: Icons.auto_awesome_rounded,
                      title: 'Verse of the Day',
                    ),
                    DailyVerseWidget(key: _dailyVerseKey),
                    const SizedBox(height: 8),
                    _buildSectionHeader(
                      context: context,
                      icon: Icons.track_changes_rounded,
                      title: 'Reading Goals',
                      trailing: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.readingPlans,
                        ),
                        child: const Text(
                          'Manage',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    ReadingPlanProgressWidget(key: _readingPlanKey),
                    const SizedBox(height: 8),
                    _buildRecentNotes(context),
                    const SizedBox(height: 8),
                    _buildStudyBanner(context),
                    const SizedBox(height: 140),
                  ],
                ),
              ),
      ),
    );
  }
}
