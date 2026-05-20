import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/models/update_info.dart';
import 'package:openbible/pages/bible_manager_screen.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/splash_screen.dart';
import 'package:openbible/pages/split_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/utils/home_widget_updater.dart';
import 'package:openbible/utils/installer.dart';
import 'package:openbible/utils/update_service.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
bool _isUpdateDialogShowing = false;

void startBackgroundCheck() {
  Timer.periodic(Duration(hours: 4), (timer) async {
    await checkForUpdateAndPrompt();
  });
}

Future<void> checkForUpdateAndPrompt() async {
  if (navigatorKey.currentContext == null) return;
  final current = await UpdateService.getCurrentVersion();
  final updateInfo = await UpdateService.fetchUpdateInfo();

  if (updateInfo != null &&
      UpdateService.isNewerVersion(current, updateInfo.version)) {
    if (!_isUpdateDialogShowing) {
      _isUpdateDialogShowing = true;
      showUpdateDialog(updateInfo);
    }
  }
}

void showUpdateDialog(UpdateInfo info) {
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
            Navigator.pop(context);
          },
          child: const Text('Later'),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () async {
            _isUpdateDialogShowing = false;
            Navigator.pop(context);
            await downloadAndInstall(info);
          },
          child: const Text('Install Now'),
        ),
      ],
    ),
  ).then((_) => _isUpdateDialogShowing = false);
}

Future<void> downloadAndInstall(UpdateInfo info) async {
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
                        child: Container(
                            color: CupertinoColors.activeBlue),
                      ),
                      if (value < 1.0)
                        Flexible(
                          flex: (100 - (value * 100).round()).clamp(0, 100),
                          child: Container(
                              color: CupertinoColors.systemGrey5),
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
    _showErrorDialog('Download failed. Please try again later.');
    return;
  }

  final isValid = await UpdateService.verifyFileHash(localPath, info.fileHash);
  if (!isValid) {
    _showErrorDialog('Downloaded file is corrupted. Please try again.');
    return;
  }

  await PlatformInstaller.installUpdate(localPath);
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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  await NoteDatabase().init();

  final dailyVerse = DailyVerse();
  dailyVerse.addListener(() {
    HomeWidgetUpdater.update(dailyVerse);
  });
  await dailyVerse.loadDailyVerse();

  final bibleProvider = BibleProvider();

  // Set up callback so daily verse updates when Bible version changes
  bibleProvider.onVersionChanged = () {
    dailyVerse.loadDailyVerse();
  };

  await bibleProvider.loadVersions();

  final readingPlanProvider = ReadingPlanProvider();
  await readingPlanProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FontSettingsProvider()),
        ChangeNotifierProvider(
          create: (_) => VerseBookmarkProvider()..initialize(),
        ),
        ChangeNotifierProvider.value(value: dailyVerse),
        ChangeNotifierProvider.value(value: bibleProvider),
        ChangeNotifierProvider.value(value: readingPlanProvider),
      ],
      child: const MainPage(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    startBackgroundCheck();
  });
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = OpenBibleTheme.getTheme(isDarkMode: themeProvider.isDarkMode);

    return CupertinoApp(
      title: 'OpenBible',
      theme: theme,
      debugShowCheckedModeBanner: false,
      initialRoute: "/splash",
      routes: {
        "/splash": (context) => const SplashScreen(),
        "/": (context) => const HomePage(),
        "/books": (context) => const ChooseBookScreen(),
        "/manager": (context) => const BibleManagerScreen(),
        "/split": (context) => const SplitScreenReader(),
      },
    );
  }
}
