import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/splash_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/utils/home_widget_updater.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  await NoteDatabase().init();

  // Create DailyVerse instance and add listener for home widget updates
  final dailyVerse = DailyVerse();
  dailyVerse.addListener(() {
    HomeWidgetUpdater.update(dailyVerse);
  });
  await dailyVerse.loadDailyVerse();

  // Load Bible versions
  final bibleProvider = BibleProvider();
  await bibleProvider.loadVersions();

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
      },
    );
  }
}
