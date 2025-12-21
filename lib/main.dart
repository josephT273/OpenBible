import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/pages/auth_screen.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/splash_screen.dart';
import 'package:openbible/services/sync_service.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/utils/home_widget_updater.dart';

class SupabaseConfig {
  static const String url =
      String.fromEnvironment('SUPABASE_URL');

  static const String anonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Initialize the NoteDatabase singleton
  await NoteDatabase().init();
  
  // Load environment variables

  // Initialize Supabase
  final supabaseUrl = SupabaseConfig.url;
  final supabaseAnonKey = SupabaseConfig.anonKey;
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
    storageOptions: const StorageClientOptions(retryAttempts: 10),
  );

  // Create DailyVerse instance and add listener for home widget updates
  final dailyVerse = DailyVerse();
  dailyVerse.addListener(() {
    HomeWidgetUpdater.update(dailyVerse);
  });
  await dailyVerse.loadDailyVerse();


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => FontSettingsProvider()),
        ChangeNotifierProvider(create: (_) => VerseBookmarkProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => SyncService()),
        ChangeNotifierProvider.value(value: dailyVerse),
      ],
      child: MainPage(),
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
    final fontSettingsProvider = Provider.of<FontSettingsProvider>(context);
    
    return MaterialApp(
      title: 'OpenBible',
      themeMode: themeProvider.themeMode,
      theme: OpenBibleTheme.getTheme(
        isDarkMode: false,
        fontSettings: fontSettingsProvider,
      ),
      darkTheme: OpenBibleTheme.getTheme(
        isDarkMode: true,
        fontSettings: fontSettingsProvider,
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: "/splash",
      routes: {
        "/splash": (context) => const SplashScreen(),
        "/": (context) => const HomePage(),
        "/books": (context) => const ChooseBookScreen(),
        "/auth": (context) => const AuthScreen(),
      },
    );
  }
}
