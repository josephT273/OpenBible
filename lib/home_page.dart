import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/pages/bible_screen.dart';
import 'package:openbible/pages/home_screen.dart';
import 'package:openbible/pages/notes_screen.dart';
import 'package:openbible/pages/search_screen.dart';
import 'package:openbible/pages/settings_screen.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/floating_tab_bar.dart';
import 'package:openbible/widgets/glass_card.dart';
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

  static HomePageState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomePageState>();

  void goToTab(int index) => setState(() => _currentIndex = index);
  void goToBible() => setState(() => _currentIndex = 1);

  @override
  void initState() {
    super.initState();
    _loadBetaMode();
    _notificationSub = NotificationService.onNotificationTapped.listen((payload) {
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

  VoidCallback? _bibleListener;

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
    Provider.of<AppThemeProvider>(context);

    final primary = CupertinoTheme.of(context).primaryColor;
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final isWide = MediaQuery.of(context).size.width >= 600;

    if (isWide) {
      final borderCol = context.appThemeColors.divider.withValues(alpha: GlassTokens.borderOpacity);

      return CupertinoPageScaffold(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: GlassTokens.blurSigma, sigmaY: GlassTokens.blurSigma),
                child: Container(
                  width: 200,
                  color: surface.withValues(alpha: GlassTokens.opacity),
                  child: SafeArea(
                    right: false,
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        Consumer<BibleProvider>(
                          builder: (_, provider, _) => GlassCard(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            borderRadius: AppRadius.sm,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CupertinoIcons.book,
                                  size: AppIconSize.small + 4,
                                  color: primary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  provider.currentVersion?.id ?? 'Version',
                                  style: TextStyle(
                                    fontWeight: AppFontWeight.bold,
                                    color: context.appThemeColors.textPrimary,
                                    decoration: TextDecoration.none,
                                    fontSize: AppFontSize.caption + 2,
                                  ),
                                ),
                                if (_isBetaTester) ...[
                                  const SizedBox(width: AppSpacing.xs + 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CupertinoColors.systemYellow,
                                      borderRadius: AppRadius.xsBr,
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
                        const SizedBox(height: AppSpacing.sm),
                        ...List.generate(5, (i) {
                          final labels = [
                            'Home',
                            'Bible',
                            'Search',
                            'Notes',
                            'Settings',
                          ];
                          final icons = [
                            CupertinoIcons.house_fill,
                            CupertinoIcons.book_fill,
                            CupertinoIcons.search,
                            CupertinoIcons.doc_text_fill,
                            CupertinoIcons.settings,
                          ];
                          final isSelected = _currentIndex == i;
                          return GestureDetector(
                            onTap: () => setState(() => _currentIndex = i),
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm + 2,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primary.withValues(alpha: 0.15)
                                    : null,
                                borderRadius: AppRadius.smBr,
                                border: isSelected
                                    ? Border.all(color: borderCol, width: 0.5)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    icons[i],
                                    size: AppIconSize.small + 4,
                                    color: isSelected ? primary : secondaryLabel,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(
                                    labels[i],
                                    style: TextStyle(
                                      color: isSelected ? primary : secondaryLabel,
                                      fontWeight: isSelected
                                          ? AppFontWeight.semibold
                                          : AppFontWeight.regular,
                                      fontSize: AppFontSize.body,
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
              ),
            ),
            Container(width: 0.5, color: borderCol),
            Expanded(child: _buildPage()),
          ],
        ),
      );
    }

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          SizedBox.expand(child: _buildPage()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingTabBar(
              currentIndex: _currentIndex,
              onTab: (i) => setState(() => _currentIndex = i),
              items: [
                FloatingTabItem(icon: CupertinoIcons.house_fill, label: 'Home'),
                FloatingTabItem(icon: CupertinoIcons.book_fill, label: 'Bible'),
                FloatingTabItem(icon: CupertinoIcons.search, label: 'Search'),
                FloatingTabItem(
                  icon: CupertinoIcons.doc_text_fill,
                  label: 'Notes',
                ),
                FloatingTabItem(
                  icon: CupertinoIcons.settings,
                  label: 'Settings',
                  badge: _isBetaTester ? 'B' : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
