import 'package:flutter/cupertino.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';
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

  Widget _buildPage() {
    switch (_currentIndex) {
      case 0:
        return HomeScreen();
      case 1:
        return const BibleScreen();
      case 2:
        return const SearchScreen();
      case 3:
        return const NotesScreen();
      case 4:
        return const SettingsScreen();
      default:
        return HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primaryColor = isDark ? kDarkPrimary : kLightPrimary;
    final surfaceColor = isDark ? kDarkSurface : kLightSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeDevice = constraints.maxWidth >= 600;

        if (isLargeDevice) {
          // Wide layout: side rail + content
          return CupertinoPageScaffold(
            child: SafeArea(
              child: Row(
                children: [
                  // Custom side navigation rail
                  Container(
                    width: 200,
                    color: surfaceColor,
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        // Version badge
                        Consumer<BibleProvider>(
                          builder: (context, provider, _) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isDark ? kDarkPrimaryContainer : kLightPrimaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(CupertinoIcons.book, size: 18, color: primaryColor),
                                const SizedBox(width: 8),
                                Text(
                                  provider.currentVersion?.id ?? 'Version',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? kDarkOnPrimaryContainer : kLightOnPrimaryContainer,
                                    decoration: TextDecoration.none,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._buildRailItems(primaryColor, onSurfaceVariant),
                      ],
                    ),
                  ),
                  Container(width: 0.5, color: CupertinoColors.separator),
                  Expanded(child: _buildPage()),
                ],
              ),
            ),
          );
        }

        // Narrow layout: bottom tab bar
        return CupertinoTabScaffold(
          tabBar: CupertinoTabBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            activeColor: primaryColor,
            inactiveColor: onSurfaceVariant,
            backgroundColor: surfaceColor,
            items: const [
              BottomNavigationBarItem(
                icon: FaIcon(FontAwesomeIcons.house, size: 20),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: FaIcon(FontAwesomeIcons.bookBible, size: 20),
                label: 'Bible',
              ),
              BottomNavigationBarItem(
                icon: FaIcon(FontAwesomeIcons.magnifyingGlass, size: 20),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: FaIcon(FontAwesomeIcons.noteSticky, size: 20),
                label: 'Notes',
              ),
              BottomNavigationBarItem(
                icon: FaIcon(FontAwesomeIcons.gear, size: 20),
                label: 'Settings',
              ),
            ],
          ),
          tabBuilder: (context, index) {
            // tabBuilder is called per-tab; we drive it from _currentIndex
            return _buildPage();
          },
        );
      },
    );
  }

  List<Widget> _buildRailItems(Color activeColor, Color inactiveColor) {
    final labels = ['Home', 'Bible', 'Search', 'Notes', 'Settings'];
    final icons = [
      FontAwesomeIcons.house,
      FontAwesomeIcons.bookBible,
      FontAwesomeIcons.magnifyingGlass,
      FontAwesomeIcons.noteSticky,
      FontAwesomeIcons.gear,
    ];

    return List.generate(labels.length, (i) {
      final isSelected = _currentIndex == i;
      return GestureDetector(
        onTap: () => setState(() => _currentIndex = i),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.15) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              FaIcon(icons[i], size: 18, color: isSelected ? activeColor : inactiveColor),
              const SizedBox(width: 12),
              Text(
                labels[i],
                style: TextStyle(
                  color: isSelected ? activeColor : inactiveColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 15,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
