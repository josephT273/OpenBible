import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BibleProvider>(context, listen: false);
      if (!provider.hasDownloadedBibles) {
        Navigator.of(context).pushNamed('/manager');
      }
    });
  }

  static HomePageState? of(BuildContext context) {
    return context.findAncestorStateOfType<HomePageState>();
  }

  void goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  void goToBible() {
    setState(() => _currentIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    Widget pages = HomeScreen();
    switch (_currentIndex) {
      case 0:
        pages = HomeScreen();
        break;
      case 1:
        pages = const BibleScreen();
        break;
      case 2:
        pages = const SearchScreen();
        break;
      case 3:
        pages = const NotesScreen();
        break;
      case 4:
        pages = const SettingsScreen();
        break;
      default:
        pages = HomeScreen();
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
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Consumer<BibleProvider>(
                      builder: (context, provider, _) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.menu_book,
                              size: 18,
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              provider.currentVersion?.id ?? 'Version',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const FaIcon(FontAwesomeIcons.house),
                      label: const Text("Home"),
                    ),
                    NavigationRailDestination(
                      icon: const FaIcon(FontAwesomeIcons.bookBible),
                      label: const Text("Bible"),
                    ),
                    NavigationRailDestination(
                      icon: const FaIcon(FontAwesomeIcons.magnifyingGlass),
                      label: const Text("Search"),
                    ),
                    NavigationRailDestination(
                      icon: const FaIcon(FontAwesomeIcons.noteSticky),
                      label: const Text("Notes"),
                    ),
                    NavigationRailDestination(
                      icon: const FaIcon(FontAwesomeIcons.gear),
                      label: const Text("Settings"),
                    ),
                  ],
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (value) {
                    setState(() => _currentIndex = value);
                  },
                ),
              Expanded(child: pages),
            ],
          ),
          bottomNavigationBar: !isLargeDevice
              ? NavigationBar(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (value) {
                    setState(() => _currentIndex = value);
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: FaIcon(FontAwesomeIcons.house),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: FaIcon(FontAwesomeIcons.bookBible),
                      label: 'Bible',
                    ),
                    NavigationDestination(
                      icon: FaIcon(FontAwesomeIcons.magnifyingGlass),
                      label: 'Search',
                    ),
                    NavigationDestination(
                      icon: FaIcon(FontAwesomeIcons.noteSticky),
                      label: 'Notes',
                    ),
                    NavigationDestination(
                      icon: FaIcon(FontAwesomeIcons.gear),
                      label: 'Settings',
                    ),
                  ],
                )
              : null,
        );
      },
    );
  }
}
