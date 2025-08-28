import 'package:flutter/material.dart';
import 'package:openbible/theme/open_bibile_theme.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? user;
  final supabase = Supabase.instance.client;
  String title = "Home";
  Map<String, String> todayVerse = {"verse": "", "text": ""};

  @override
  void initState() {
    super.initState();
    user = supabase.auth.currentUser;
    title = user?.userMetadata?["username"] ?? "Home";
    _loadVerse();
  }

  Future<void> _loadVerse() async {
    await DailyVerse.loadDailyVerse();
    setState(() {
      todayVerse = DailyVerse.getTodayVerse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, $title"),
        actions: [
          IconButton(
            onPressed: () {
              themeProvider.toggleTheme(!themeProvider.isDarkMode);
            },
            icon: Icon(
              themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView(
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Theme.of(context).colorScheme.secondaryContainer,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Verse of the Day"),
                    SizedBox(height: 20),
                    Text(
                      todayVerse["text"]!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(todayVerse["verse"]!),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Reading Plan Progress",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.start,
                ),
                SizedBox(height: 10),
                LinearProgressIndicator(
                  value: 0.50,
                  borderRadius: BorderRadius.circular(20),
                  minHeight: 10,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation(Colors.amber),
                ),
                SizedBox(height: 10),
                Text(
                  "50%",
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.start,
                ),
              ],
            ),
            SizedBox(height: 10),

            ListTile(
              title: Text("Recent Notes"),
              subtitle: Text("Review your latest reflections and insights."),
              trailing: Icon(Icons.read_more),
            ),
          ],
        ),
      ),
    );
  }
}
