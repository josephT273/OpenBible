import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/utils/home_widget_updater.dart';
import 'package:provider/provider.dart';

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

  final appStreakProvider = AppStreakProvider();
  await appStreakProvider.load();

  final readingPlanProvider = ReadingPlanProvider();
  await readingPlanProvider.load();

  final notificationService = NotificationService.instance;
  await notificationService.initialize();
  await notificationService.rescheduleAll();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FontSettingsProvider()),
        ChangeNotifierProvider(create: (_) => ReadingModeProvider()),
        ChangeNotifierProvider(
          create: (_) => VerseBookmarkProvider()..initialize(),
        ),
        ChangeNotifierProvider.value(value: dailyVerse),
        ChangeNotifierProvider.value(value: bibleProvider),
        ChangeNotifierProvider.value(value: appStreakProvider),
        ChangeNotifierProvider.value(value: readingPlanProvider),
      ],
      child: const MainPage(),
    ),
  );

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
      navigatorKey: navigatorKey,
      title: 'OpenBible',
      theme: theme,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
