import 'package:flutter/material.dart';
import 'package:openbible/pages/bible_manager_screen.dart';
import 'package:openbible/pages/lectionary_page.dart';
import 'package:openbible/screens/study_resources_screen.dart';
import 'package:openbible/utils/app_routes.dart';
import 'package:openbible/widgets/app_top_bar.dart';

/// Unified Material 3 hub for Bible Translations, Daily Readings (Lectionary),
/// and Study Resources (Concordance, Commentaries, Cross-references).
class BibleResourcesScreen extends StatefulWidget {
  final int initialTab;

  const BibleResourcesScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<BibleResourcesScreen> createState() => _BibleResourcesScreenState();
}

class _BibleResourcesScreenState extends State<BibleResourcesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const List<Tab> _tabs = [
    Tab(
      icon: Icon(Icons.menu_book_rounded, size: 20),
      text: 'Bibles',
    ),
    Tab(
      icon: Icon(Icons.calendar_today_rounded, size: 20),
      text: 'Daily Readings',
    ),
    Tab(
      icon: Icon(Icons.school_rounded, size: 20),
      text: 'Study Resources',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final clampedTab = widget.initialTab.clamp(0, _tabs.length - 1);
    _tabController = TabController(
      length: _tabs.length,
      initialIndex: clampedTab,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppTopBar(
        titleText: 'Bibles & Resources',
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_alt_rounded),
            tooltip: 'Backup, Export & Share',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.backup),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs,
          labelColor: colorScheme.primary,
          unselectedLabelColor: colorScheme.onSurfaceVariant,
          indicatorColor: colorScheme.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          BibleManagerScreen(embedded: true),
          LectionaryPage(embedded: true),
          StudyResourcesScreen(embedded: true),
        ],
      ),
    );
  }
}
