import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _isBetaTester = false;

  static HomePageState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomePageState>();

  void goToTab(int index) => setState(() => _currentIndex = index);
  void goToBible() => setState(() => _currentIndex = 1);

  @override
  void initState() {
    super.initState();
    _loadBetaMode();
  }

  Future<void> _loadBetaMode() async {
    final box = await Hive.openBox('settings');
    final enabled = box.get('beta_tester_mode', defaultValue: false) as bool;
    if (mounted) setState(() => _isBetaTester = enabled);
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
    // Consume ThemeProvider only to trigger rebuilds on theme change
    Provider.of<ThemeProvider>(context);

    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final isWide = MediaQuery.of(context).size.width >= 600;

    if (isWide) {
      return CupertinoPageScaffold(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 200,
              color: surface,
              child: SafeArea(
                right: false,
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Consumer<BibleProvider>(
                      builder: (_, provider, _) => Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: CupertinoColors.tertiarySystemGroupedBackground
                              .resolveFrom(context),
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
                                color: CupertinoColors.label.resolveFrom(
                                  context,
                                ),
                                decoration: TextDecoration.none,
                                fontSize: 14,
                              ),
                            ),
                            if (_isBetaTester) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: CupertinoColors.systemYellow,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  "BETA",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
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
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primary.withValues(alpha: 0.15)
                                : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _icons[i],
                                size: 18,
                                color: isSelected ? primary : secondaryLabel,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _labels[i],
                                style: TextStyle(
                                  color: isSelected ? primary : secondaryLabel,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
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
        ),
      );
    }

    final bottomBarHeight = 50.0 + MediaQuery.of(context).padding.bottom;
    return CupertinoPageScaffold(
      child: Stack(
        children: [
          SizedBox.expand(
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: MediaQuery.of(
                  context,
                ).padding.copyWith(bottom: bottomBarHeight),
              ),
              child: _buildPage(),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 0.5,
                    color: CupertinoColors.separator.withValues(alpha: 0.8),
                  ),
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
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(
                                        _icons[i],
                                        size: 22,
                                        color: isSelected
                                            ? primary
                                            : secondaryLabel,
                                      ),
                                      if (_isBetaTester && i == 4)
                                        Positioned(
                                          right: -8,
                                          top: -4,
                                          child: Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 3,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  CupertinoColors.systemYellow,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            child: const Text(
                                              "B",
                                              style: TextStyle(
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  Text(
                                    _labels[i],
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isSelected
                                          ? primary
                                          : secondaryLabel,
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
      ),
    );
  }
}
