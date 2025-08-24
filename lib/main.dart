import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/pages/choose_book_screen.dart';
import 'package:openbible/pages/note_edit_screen.dart';
import 'package:openbible/theme/open_bibile_theme.dart';
import 'package:provider/provider.dart';

void main() async {
  await Hive.initFlutter();
  runApp(
    ChangeNotifierProvider(create: (_) => ThemeProvider(), child: MainPage()),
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
    return MaterialApp(
      themeMode: themeProvider.themeMode,
      theme: OpenBibileTheme.lightTheme,
      darkTheme: OpenBibileTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: "/",
      routes: {
        "/": (context) => HomePage(),
        "/books": (context) => ChooseBookScreen(),
        "/notes": (context) => NoteEditScreen(),
      },
    );
  }
}
