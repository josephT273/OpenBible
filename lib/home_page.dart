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
import 'package:openbible/services/walkthrough_service.dart';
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
  int get currentIndex => _currentIndex;
  bool _isBetaTester = false;
  StreamSubscription<String>? _notificationSub;
  VoidCallback? _bibleListener;
  Timer? _tabTourTimer;

  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  final GlobalKey<BibleScreenState> _bibleKey = GlobalKey<BibleScreenState>();

  late final List<Widget> _pages = [
    HomeScreen(key: _homeKey),
    BibleScreen(key: _bibleKey),
    const SearchScreen(),
    const NotesScreen(),
    const SettingsScreen(),
  ];

  static HomePageState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomePageState>();

  void goToTab(int index) {
    if (_currentIndex == index) return;
    WalkthroughService.dismissActive();
    _tabTourTimer?.cancel();
    setState(() => _currentIndex = index);
    _scheduleTabTour(index);
  }

  void goToBible() => goToTab(1);

  void _scheduleTabTour(
    int index, {
    Duration delay = const Duration(milliseconds: 900),
  }) {
    _tabTourTimer?.cancel();
    if (index != 0 && index != 1) return;

    final tourId =
        index == 0 ? WalkthroughService.tourHome : WalkthroughService.tourBible;

    WalkthroughService.isCompleted(tourId).then((completed) {
      if (completed || !mounted || _currentIndex != index) return;

      _tabTourTimer = Timer(delay, () {
        if (!mounted || _currentIndex != index) return;
        if (WalkthroughService.isRunning) return;

        final route = ModalRoute.of(context);
        if (route != null && !route.isCurrent) return;

        if (index == 0) {
          _homeKey.currentState?.startTour(force: false);
        } else if (index == 1) {
          _bibleKey.currentState?.startTour(force: false);
        }
      });
    });
  }

  /// Replays a specific walkthrough tour by switching to the matching tab
  /// and launching the spotlight overlay.
  void replayTour(String tourId) {
    WalkthroughService.dismissActive();
    _tabTourTimer?.cancel();
    if (tourId == WalkthroughService.tourHome) {
      if (_currentIndex != 0) {
        setState(() => _currentIndex = 0);
      }
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted || _currentIndex != 0) return;
        _homeKey.currentState?.startTour(force: true);
      });
    } else if (tourId == WalkthroughService.tourBible) {
      if (_currentIndex != 1) {
        setState(() => _currentIndex = 1);
      }
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted || _currentIndex != 1) return;
        _bibleKey.currentState?.startTour(force: true);
      });
    }
  }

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
          goToTab(1);
        }
      };
      context.read<BibleProvider>().addListener(_bibleListener!);

      // Schedule initial Home tour after the screen has fully started and settled
      _scheduleTabTour(0, delay: const Duration(milliseconds: 1500));
    });
  }

  @override
  void dispose() {
    _tabTourTimer?.cancel();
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
                goToTab(i);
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
          goToTab(i);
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
