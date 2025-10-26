import 'package:flutter/material.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
        pages = SettingsScreen();
        break;
      default:
        UnimplementedError("Unimplemented page detected");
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
                      icon: FaIcon(FontAwesomeIcons.house),
                      label: Text("Home"),
                    ),
                    NavigationRailDestination(
                      icon: FaIcon(FontAwesomeIcons.bookBible),
                      label: Text("Bible"),
                    ),
                    NavigationRailDestination(
                      icon: FaIcon(FontAwesomeIcons.magnifyingGlass),
                      label: Text("Search"),
                    ),
                    NavigationRailDestination(
                      icon: FaIcon(FontAwesomeIcons.noteSticky),
                      label: Text("Notes"),
                    ),
                    NavigationRailDestination(
                      icon: FaIcon(FontAwesomeIcons.gear),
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
                      icon: FaIcon(FontAwesomeIcons.house),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: FaIcon(FontAwesomeIcons.bookBible),
                      label: 'Bible',
                    ),
                    BottomNavigationBarItem(
                      icon: FaIcon(FontAwesomeIcons.magnifyingGlass),
                      label: 'Search',
                    ),
                    BottomNavigationBarItem(
                      icon: FaIcon(FontAwesomeIcons.noteSticky),
                      label: 'Notes',
                    ),
                    BottomNavigationBarItem(
                      icon: FaIcon(FontAwesomeIcons.gear),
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
