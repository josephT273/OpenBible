import 'package:flutter/material.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:openbible/pages/bookmarks_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget pages = HomeScreen();
    switch (_currentIndex) {
      case 0:
        pages = HomeScreen();
        break;
      case 1:
        pages = BibleScreen();
        break;
      case 2:
        pages = SearchScreen();
        break;
      case 3:
        pages = NotesScreen();
        break;
      case 4:
        pages = BookmarksScreen();
        break;
      case 5:
        pages = SettingsScreen();
        break;
      default:
        UnimplementedError("Unimplemented page ditected");
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isLargeDevice = constraints.maxWidth >= 600;
        return Scaffold(
          body: Row(
            children: [
              if (isLargeDevice)
                NavigationRail(
                  extended: true,
                  destinations: [
                    NavigationRailDestination(
                      icon: Icon(Icons.home),
                      label: Text("Home"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.book),
                      label: Text("Bible"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.search),
                      label: Text("Search"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.notes),
                      label: Text("Notes"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.bookmark),
                      label: Text("Bookmarks"),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.settings),
                      label: Text("Setting"),
                    ),
                  ],
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (value) {
                    setState(() {
                      _currentIndex = value;
                    });
                  },
                ),
              Expanded(child: Container(child: pages)),
            ],
          ),

          bottomNavigationBar: !isLargeDevice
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
                      icon: Icon(Icons.notes),
                      label: 'Notes',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.bookmark),
                      label: 'Bookmarks',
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
