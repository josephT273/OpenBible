import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/commentary_provider.dart';
import 'package:openbible/providers/lectionary_provider.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/providers/strong_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/services/resource_service.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/utils/home_widget_updater.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await Hive.initFlutter();

  final registry = DatabaseRegistryService();
  await registry.init();

  await NoteDatabase().init();

  final dailyVerse = DailyVerse();
  dailyVerse.addListener(() {
    HomeWidgetUpdater.update(dailyVerse);
  });
  await dailyVerse.loadDailyVerse();

  final bibleProvider = BibleProvider();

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

  final resourceService = ResourceService();
  await resourceService.copyAssets();

  final appThemeProvider = AppThemeProvider();
  appThemeProvider.addListener(() {
    HomeWidgetUpdater.updateTheme(appThemeProvider.colors);
  });

  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://11f0604ac023139b0854fd80d6f3dab9@o4511848834138112.ingest.us.sentry.io/4512255981387776';
      // Adds request headers and IP for users, for more info visit:
      // https://docs.sentry.io/platforms/dart/guides/flutter/data-management/data-collected/
      options.sendDefaultPii = true;
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for tracing.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
      // Note: sentry 10.x removed enableLogs (logs are always on) and
      // profilesSampleRate (SDK profiling was removed).
      // Configure Session Replay
      options.replay.sessionSampleRate = 0.1;
      options.replay.onErrorSampleRate = 1.0;
    },
    appRunner: () => runApp(
      SentryWidget(
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: appThemeProvider),
            ChangeNotifierProvider(create: (_) => FontSettingsProvider()),
            ChangeNotifierProvider(create: (_) => ReadingModeProvider()),
            ChangeNotifierProvider(
              create: (_) => VerseBookmarkProvider()..initialize(),
            ),
            ChangeNotifierProvider.value(value: NoteDatabase()),
            ChangeNotifierProvider.value(value: dailyVerse),
            ChangeNotifierProvider.value(value: bibleProvider),
            ChangeNotifierProvider.value(value: appStreakProvider),
            ChangeNotifierProvider.value(value: readingPlanProvider),
            ChangeNotifierProvider(create: (_) => StrongProvider()),
            ChangeNotifierProvider(create: (_) => CommentaryProvider()),
            ChangeNotifierProvider(create: (_) => LectionaryProvider()),
          ],
          child: const MainPage(),
        ),
      ),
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
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'OpenBible',
      theme: themeProvider.themeData,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      onGenerateInitialRoutes: (initialRoute) => [
        AppRoutes.onGenerateRoute(RouteSettings(name: initialRoute)),
      ],
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
