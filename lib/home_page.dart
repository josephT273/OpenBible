import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _isBetaTester = false;
  StreamSubscription<String>? _notificationSub;
  VoidCallback? _bibleListener;

  static const List<Widget> _pages = [
    HomeScreen(),
    BibleScreen(),
    SearchScreen(),
    NotesScreen(),
    SettingsScreen(),
  ];

  static HomePageState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomePageState>();

  void goToTab(int index) => setState(() => _currentIndex = index);
  void goToBible() => setState(() => _currentIndex = 1);

  @override
  void initState() {
    super.initState();
    _loadBetaMode();
    _notificationSub =
        NotificationService.onNotificationTapped.listen((payload) {
      if (!mounted) return;
      if (payload == 'daily_verse') {
        goToTab(0);
      } else if (payload.startsWith('plan:')) {
        goToTab(0);
        Navigator.pushNamed(context, AppRoutes.readingPlans);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bibleListener = () {
        if (!mounted) return;
        final bp = context.read<BibleProvider>();
        if (bp.switchToBibleTab && _currentIndex != 1) {
          setState(() => _currentIndex = 1);
        }
      };
      context.read<BibleProvider>().addListener(_bibleListener!);
    });
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    if (_bibleListener != null) {
      try {
        context.read<BibleProvider>().removeListener(_bibleListener!);
      } catch (_) {}
    }
    super.dispose();
  }

  Future<void> _loadBetaMode() async {
    final box = await Hive.openBox('settings');
    final enabled = box.get('beta_tester_mode', defaultValue: false) as bool;
    if (mounted) setState(() => _isBetaTester = enabled);
  }

  Widget _buildPage() {
    return IndexedStack(
      index: _currentIndex,
      children: _pages,
    );
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<AppThemeProvider>(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 600;
    final isDesktop = width >= 1024;
    final colorScheme = Theme.of(context).colorScheme;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) {
                HapticFeedback.selectionClick();
                setState(() => _currentIndex = i);
              },
              extended: isDesktop,
              minWidth: 72,
              minExtendedWidth: 200,
              leading: Consumer<BibleProvider>(
                builder: (_, provider, _) => Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      if (isDesktop) ...[
                        const SizedBox(width: 8),
                        Text(
                          provider.currentVersion?.id ?? 'Version',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                            fontSize: 13,
                          ),
                        ),
                        if (_isBetaTester) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'BETA',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.auto_stories_outlined),
                  selectedIcon: Icon(Icons.auto_stories_rounded),
                  label: Text('Bible'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.search_rounded),
                  selectedIcon: Icon(Icons.search_rounded),
                  label: Text('Search'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.edit_note_rounded),
                  selectedIcon: Icon(Icons.edit_note_rounded),
                  label: Text('Notes'),
                ),
                NavigationRailDestination(
                  icon: _isBetaTester
                      ? const Badge(
                          label: Text(
                            'B',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: Icon(Icons.settings_outlined),
                        )
                      : const Icon(Icons.settings_outlined),
                  selectedIcon: _isBetaTester
                      ? const Badge(
                          label: Text(
                            'B',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: Icon(Icons.settings_rounded),
                        )
                      : const Icon(Icons.settings_rounded),
                  label: const Text('Settings'),
                ),
              ],
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colorScheme.outlineVariant,
            ),
            Expanded(child: _buildPage()),
          ],
        ),
      );
    }

    return Scaffold(
      body: _buildPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          setState(() => _currentIndex = i);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories_rounded),
            label: 'Bible',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_rounded),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          const NavigationDestination(
            icon: Icon(Icons.edit_note_rounded),
            selectedIcon: Icon(Icons.edit_note_rounded),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: _isBetaTester
                ? const Badge(
                    label: Text(
                      'B',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Icon(Icons.settings_outlined),
                  )
                : const Icon(Icons.settings_outlined),
            selectedIcon: _isBetaTester
                ? const Badge(
                    label: Text(
                      'B',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Icon(Icons.settings_rounded),
                  )
                : const Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
