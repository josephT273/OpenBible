import 'package:flutter/material.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    HomeScreen(),
    BibleScreen(),
    SearchScreen(),
    NotesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool useDrawer = constraints.maxWidth >= 600;
        return Scaffold(
          appBar: AppBar(title: const Text("Open Bible")),

          body: _pages[_currentIndex],
          drawer: useDrawer
              ? Drawer(
                  child: ListView(
                    children: [
                      const DrawerHeader(child: Text("Open Bible")),
                      ListTile(
                        leading: const Icon(Icons.home),
                        title: const Text("Home"),
                        selected: _currentIndex == 0,
                        onTap: () => {
                          setState(() => _currentIndex = 0),
                          Navigator.of(context).pop(),
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.book),
                        title: const Text("Bible"),
                        selected: _currentIndex == 1,
                        onTap: () => {
                          setState(() => _currentIndex = 1),
                          Navigator.of(context).pop(),
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.search),
                        title: const Text("Search"),
                        selected: _currentIndex == 2,
                        onTap: () => {
                          setState(() => _currentIndex = 2),
                          Navigator.of(context).pop(),
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.notes),
                        title: const Text("Notes"),
                        selected: _currentIndex == 3,
                        onTap: () => {
                          setState(() => _currentIndex = 3),
                          Navigator.of(context).pop(),
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.settings),
                        title: const Text("Settings"),
                        selected: _currentIndex == 4,
                        onTap: () => {
                          setState(() => _currentIndex = 4),
                          Navigator.of(context).pop(),
                        },
                      ),
                    ],
                  ),
                )
              : null,
          bottomNavigationBar: !useDrawer
              ? BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.book),
                      label: 'Bible',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.search),
                      label: 'Search',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.note),
                      label: 'Notes',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.settings),
                      label: 'Settings',
                    ),
                  ],
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                )
              : null,
        );
      },
    );
  }
}
