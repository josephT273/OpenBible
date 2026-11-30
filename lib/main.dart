import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/migration_screen.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/commentary_provider.dart';
import 'package:openbible/providers/lectionary_provider.dart';
import 'package:openbible/providers/reading_mode_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/providers/strong_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/migration_service.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/services/telemetry_config.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/utils/home_widget_updater.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:openbible/firebase_options.dart';

Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stackTrace) {
    debugPrint('Firebase unavailable, continuing without it: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

Future<Widget>? _appInitFuture;

Future<Widget> buildAppWithProviders() {
  return _appInitFuture ??= _buildAppWithProvidersInternal().catchError((
    Object error,
    StackTrace stackTrace,
  ) {
    _appInitFuture = null;
    Error.throwWithStackTrace(error, stackTrace);
  });
}

Future<Widget> _buildAppWithProvidersInternal() async {
  // 1. Mandatory core storage initialization before dependent features.
  await SettingsService.instance.init();

  final registry = DatabaseRegistryService();
  await registry.init();

  await NoteDatabase().init();

  // 2. Core providers that can initialize concurrently.
  final bibleProvider = BibleProvider();
  final appStreakProvider = AppStreakProvider();
  final readingPlanProvider = ReadingPlanProvider();
  final dailyVerse = DailyVerse();

  dailyVerse.addListener(() {
    HomeWidgetUpdater.update(dailyVerse);
  });
  bibleProvider.onVersionChanged = () {
    dailyVerse.loadDailyVerse();
  };

  await Future.wait([
    bibleProvider.loadVersions(),
    appStreakProvider.load().catchError((Object e) {
      debugPrint('AppStreakProvider load failed: $e');
    }),
    readingPlanProvider.load().catchError((Object e) {
      debugPrint('ReadingPlanProvider load failed: $e');
    }),
  ]);

  // 3. Optional / deferred initialization that should not block or crash startup.
  try {
    await dailyVerse.loadDailyVerse();
  } catch (e) {
    debugPrint('DailyVerse load failed, continuing: $e');
  }

  unawaited(
    NotificationService.instance
        .initialize()
        .then((_) => NotificationService.instance.rescheduleAll())
        .catchError((Object e) {
          debugPrint('NotificationService init failed, continuing: $e');
        }),
  );

  final appThemeProvider = AppThemeProvider();
  appThemeProvider.addListener(() {
    HomeWidgetUpdater.updateTheme(appThemeProvider.colors);
  });

  return MultiProvider(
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
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _initFirebase();

  // Initialize Hive compatibility engine so MigrationService can detect legacy boxes on upgrade
  await Hive.initFlutter();

  final needsMigration = await MigrationService.instance.isMigrationNeeded();

  Widget initialApp;
  if (!needsMigration) {
    initialApp = await buildAppWithProviders();
  } else {
    initialApp = const SizedBox.shrink();
  }

  await TelemetryConfig.initSentry(
    () => runApp(
      SentryWidget(
        child: AppRoot(
          needsMigration: needsMigration,
          prebuiltApp: !needsMigration ? initialApp : null,
        ),
      ),
    ),
  );
}

class AppRoot extends StatefulWidget {
  final bool needsMigration;
  final Widget? prebuiltApp;

  const AppRoot({
    super.key,
    required this.needsMigration,
    this.prebuiltApp,
  });

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late bool _needsMigration;
  Widget? _appWidget;

  @override
  void initState() {
    super.initState();
    _needsMigration = widget.needsMigration;
    _appWidget = widget.prebuiltApp;
  }

  Future<void> _handleMigrationComplete() async {
    final app = await buildAppWithProviders();
    if (mounted) {
      setState(() {
        _needsMigration = false;
        _appWidget = app;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_needsMigration) {
      return MaterialApp(
        title: 'OpenBible Upgrade',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true),
        home: MigrationScreen(
          onMigrationComplete: _handleMigrationComplete,
        ),
      );
    }

    if (_appWidget != null) {
      return _appWidget!;
    }

    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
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
