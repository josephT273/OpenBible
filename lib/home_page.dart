import 'package:flutter/cupertino.dart';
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
  bool _managerPushed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_managerPushed) return;
      final provider = Provider.of<BibleProvider>(context, listen: false);
      if (!provider.hasDownloadedBibles) {
        _managerPushed = true;
        Navigator.of(context).pushNamed('/manager');
      }
    });
  }

  static HomePageState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomePageState>();

  void goToTab(int index) => setState(() => _currentIndex = index);
  void goToBible() => setState(() => _currentIndex = 1);

  Widget _buildPage() {
    switch (_currentIndex) {
      case 0: return HomeScreen();
      case 1: return const BibleScreen();
      case 2: return const SearchScreen();
      case 3: return const NotesScreen();
      case 4: return const SettingsScreen();
      default: return HomeScreen();
    }
  }

  static const _labels = ['Home', 'Bible', 'Search', 'Notes', 'Settings'];
  static const _icons = [
    CupertinoIcons.house_fill,
    CupertinoIcons.book_fill,
    CupertinoIcons.search,
    CupertinoIcons.doc_text_fill,
    CupertinoIcons.settings,
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        if (isWide) {
          // Wide: side rail alongside the page (page handles its own scaffold)
          return Row(
            children: [
              // Side rail
              SafeArea(
                right: false,
                child: Container(
                  width: 200,
                  color: surface,
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Consumer<BibleProvider>(
                        builder: (_, provider, __) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? kDarkPrimaryContainer : kLightPrimaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.book, size: 18, color: primary),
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
                      ...List.generate(_labels.length, (i) {
                        final isSelected = _currentIndex == i;
                        return GestureDetector(
                          onTap: () => setState(() => _currentIndex = i),
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? primary.withValues(alpha: 0.15) : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(_icons[i], size: 18, color: isSelected ? primary : onSurfaceVariant),
                                const SizedBox(width: 12),
                                Text(
                                  _labels[i],
                                  style: TextStyle(
                                    color: isSelected ? primary : onSurfaceVariant,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    fontSize: 15,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              Container(width: 0.5, color: CupertinoColors.separator),
              Expanded(child: _buildPage()),
            ],
          );
        }

        // Narrow: page fills the screen, bottom bar floats at the bottom via
        // MediaQuery padding so the page's own SafeArea still works correctly.
        final bottomBarHeight = 50.0 + MediaQuery.of(context).padding.bottom;

        return Stack(
          children: [
            // Page gets extra bottom padding so content isn't hidden behind the bar
            MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: MediaQuery.of(context).padding.copyWith(
                  bottom: bottomBarHeight,
                ),
              ),
              child: _buildPage(),
            ),
            // Bottom bar pinned to the bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: surface,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(height: 0.5, color: CupertinoColors.separator.withValues(alpha: 0.8)),
                    SizedBox(
                      height: 50,
                      child: Row(
                        children: List.generate(_labels.length, (i) {
                          final isSelected = _currentIndex == i;
                          return Expanded(
                            child: CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: () => setState(() => _currentIndex = i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_icons[i], size: 22,
                                      color: isSelected ? primary : onSurfaceVariant),
                                  Text(
                                    _labels[i],
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isSelected ? primary : onSurfaceVariant,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).padding.bottom),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
