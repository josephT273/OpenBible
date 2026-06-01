import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart';
import 'package:openbible/models/update_info.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/utils/installer.dart';
import 'package:openbible/utils/update_service.dart';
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
  final until = DateTime.now().add(_snoozeDuration(count)).millisecondsSinceEpoch;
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
  showCupertinoDialog(
    context: ctx,
    barrierDismissible: false,
    builder: (context) => CupertinoAlertDialog(
      title: Text('Update Available (v${info.version})'),
      content: Text(info.releaseNotes),
      actions: [
        CupertinoDialogAction(
          onPressed: () {
            _isUpdateDialogShowing = false;
            _saveSnooze(info.version);
            Navigator.pop(context);
          },
          child: const Text('Later'),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () async {
            _isUpdateDialogShowing = false;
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
  _isUpdateDialogShowing = true;
  final progressNotifier = ValueNotifier<double>(0.0);

  final ctx = navigatorKey.currentContext;
  if (ctx == null) return;

  showCupertinoDialog(
    context: ctx,
    barrierDismissible: false,
    builder: (context) => CupertinoAlertDialog(
      title: const Text('Downloading update...'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          ValueListenableBuilder<double>(
            valueListenable: progressNotifier,
            builder: (context, value, child) {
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
                          child: Container(color: CupertinoColors.systemGrey5),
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
            builder: (context, value, child) =>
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
  showCupertinoDialog(
    context: ctx,
    builder: (context) => CupertinoAlertDialog(
      title: const Text('Update Failed'),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _recentNotes = [];
  bool _isLoadingNotes = true;
  int _streakCount = 0;
  bool _isBetaTester = false;

  @override
  void initState() {
    super.initState();
    _loadRecentNotes();
    _loadReadingStats();
    _loadBetaMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startBackgroundCheck();
    });
  }

  @override
  void dispose() {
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

  Future<void> _loadReadingStats() async {
    final box = await Hive.openBox("settings");
    final streak = box.get("readingStreak", defaultValue: 0) as int;
    final lastReadDate = box.get("lastReadDate") as String?;
    if (lastReadDate != null) {
      final last = DateTime.tryParse(lastReadDate);
      if (last != null) {
        final today = DateTime.now();
        if (DateTime(
              today.year,
              today.month,
              today.day,
            ).difference(DateTime(last.year, last.month, last.day)).inDays >
            1) {
          await box.put("readingStreak", 0);
        }
      }
    }
    if (mounted) setState(() => _streakCount = streak);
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

  Widget _buildRecentNotes(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final primary = theme.primaryColor;
    // secondarySystemGroupedBackground = card surface inside grouped bg
    final cardColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground
        .resolveFrom(context);
    final labelColor = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.doc_text, color: primary, size: 22),
              const SizedBox(width: 10),
              Text(
                "Recent Notes",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    CupertinoPageRoute(builder: (_) => const NoteEditScreen()),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    await _addNote(result);
                  }
                },
                minimumSize: Size(0, 0),
                child: Icon(
                  CupertinoIcons.add_circled,
                  color: primary,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingNotes)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CupertinoActivityIndicator(),
              ),
            )
          else if (_recentNotes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    CupertinoIcons.doc_text_fill,
                    size: 40,
                    color: secondaryLabel,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "No notes yet",
                    style: TextStyle(
                      fontSize: 14,
                      color: secondaryLabel,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 400),
              child: ListView(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                children: _recentNotes
                    .map(
                      (note) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    note.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: labelColor,
                                      decoration: TextDecoration.none,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (note.isBookmark)
                                  Icon(
                                    CupertinoIcons.bookmark_fill,
                                    size: 14,
                                    color: primary,
                                  ),
                              ],
                            ),
                            if (note.verseReference != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                note.verseReference!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: primary,
                                  fontStyle: FontStyle.italic,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                            const SizedBox(height: 3),
                            Text(
                              note.content,
                              style: TextStyle(
                                fontSize: 13,
                                color: secondaryLabel,
                                decoration: TextDecoration.none,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final primary = theme.primaryColor;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideContent = screenWidth > 800;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(
        context,
      ),
      navigationBar: CupertinoNavigationBar(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.flame_fill,
              color: CupertinoColors.systemOrange,
              size: 16,
            ),
            const SizedBox(width: 3),
            Text(
              '$_streakCount',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: CupertinoColors.systemOrange,
                decoration: TextDecoration.none,
                fontSize: 13,
              ),
            ),
          ],
        ),
        middle: _isBetaTester
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Welcome"),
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
            : const Text("Welcome"),
        trailing: GestureDetector(
          onTap: () => themeProvider.toggleTheme(!isDark),
          child: Icon(
            isDark ? CupertinoIcons.moon_fill : CupertinoIcons.sun_max_fill,
            color: primary,
            size: 22,
          ),
        ),
      ),
      child: SafeArea(
        child: isWideContent
            ? SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const DailyVerseWidget(),
                            const SizedBox(height: 8),
                            const ReadingPlanProgressWidget(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(flex: 1, child: _buildRecentNotes(context)),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DailyVerseWidget(),
                    const SizedBox(height: 8),
                    const ReadingPlanProgressWidget(),
                    _buildRecentNotes(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }
}
