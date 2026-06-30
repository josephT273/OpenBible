import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/home_page.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/widgets/glass_card.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:openbible/widgets/verse_actions_notes.dart';
import 'package:provider/provider.dart';

class DailyVerseWidget extends StatefulWidget {
  final bool showTimer;
  final bool showActions;

  const DailyVerseWidget({
    super.key,
    this.showTimer = true,
    this.showActions = true,
  });

  @override
  State<DailyVerseWidget> createState() => _DailyVerseWidgetState();
}

class _DailyVerseWidgetState extends State<DailyVerseWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _timer;
  Duration _timeUntilNextVerse = Duration.zero;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    if (mounted) {
      setState(
        () => _timeUntilNextVerse = DateTime(
          now.year,
          now.month,
          now.day + 1,
        ).difference(now),
      );
    }
  }

  String _fmt(Duration d) =>
      '${d.inHours.toString().padLeft(2, '0')}:${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onDailyVerseTap() async {
    final dailyVerse = context.read<DailyVerse>();
    final verse = dailyVerse.todayVerse;
    final bookId = verse['bookId'] as int?;
    final bookTitle = verse['bookTitle'] as String? ?? '';
    if (bookId == null || bookTitle.isEmpty) return;

    final chapterStr = verse['chapterNum'] as String? ?? '1';
    final verseNum = verse['verseNum'] as String? ?? '1';
    final chapter = int.tryParse(chapterStr) ?? 1;

    final bp = context.read<BibleProvider>();
    final box = await Hive.openBox('settings');
    await box.put('lastVersion', bp.currentVersion?.file ?? 'KJV.sqlite');
    await box.put('lastBook', bookTitle);
    await box.put('lastChapter', chapter);
    await box.put('lastVerse', verseNum);

    bp.triggerNavigation(bookId, chapter, verseNum);
    if (mounted) HomePageState.of(context)?.goToBible();
  }

  @override
  Widget build(BuildContext context) {
    final dailyVerse = Provider.of<DailyVerse>(context);
    final primary = CupertinoTheme.of(context).primaryColor;
    final cardColor = context.appThemeColors.surface;
    final labelColor = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        return AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, _) => GestureDetector(
            onTap: _onDailyVerseTap,
            child: GlassCard(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              color: cardColor,
              borderRadius: 16,
              child: (dailyVerse.todayVerse["text"] as String? ?? "").isEmpty
                  ? const Center(child: CupertinoActivityIndicator())
                  : _buildLayout(
                      context,
                      dailyVerse.todayVerse,
                      isCompact,
                      primary,
                      labelColor,
                      secondaryLabel,
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLayout(
    BuildContext context,
    Map<String, dynamic> verse,
    bool isCompact,
    Color primary,
    Color labelColor,
    Color secondaryLabel,
  ) {
    final timerWidget = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _fmt(_timeUntilNextVerse),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: primary,
          decoration: TextDecoration.none,
        ),
      ),
    );

    final actionsWidget = Builder(
      builder: (ctx) {
        final ref = DailyVerse.parseVerseReference(verse["verse"] as String);
        return VerseActionsNotes(
          verseText: verse["text"] as String,
          verseReference: verse["verse"] as String,
          book: ref['book'] as String,
          chapter: ref['chapter'] as int,
          verse: ref['verse'].toString(),
          onBookmarkChanged: () {},
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              CupertinoIcons.book,
              color: primary,
              size: isCompact ? 20 : 26,
            ),
            const SizedBox(width: 8),
            Text(
              "Daily Verse",
              style: TextStyle(
                fontSize: isCompact ? 14 : 18,
                fontWeight: FontWeight.w600,
                color: primary,
                decoration: TextDecoration.none,
              ),
            ),
            const Spacer(),
            if (widget.showTimer) timerWidget,
          ],
        ),
        const SizedBox(height: 12),
        Text(
          verse["text"] as String,
          style: TextStyle(
            fontSize: isCompact ? 15 : 20,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: labelColor,
            decoration: TextDecoration.none,
          ),
          maxLines: isCompact ? 3 : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                verse["verse"] as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: primary,
                  fontStyle: FontStyle.italic,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            const Spacer(),
            if (widget.showActions) actionsWidget,
          ],
        ),
        if (widget.showTimer && !isCompact) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.clock, size: 14, color: secondaryLabel),
              const SizedBox(width: 6),
              Text(
                "Next verse in: ${_fmt(_timeUntilNextVerse)}",
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryLabel,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class DailyVerseWidgetSettings extends StatelessWidget {
  final bool showTimer;
  final bool showActions;
  final ValueChanged<bool>? onShowTimerChanged;
  final ValueChanged<bool>? onShowActionsChanged;

  const DailyVerseWidgetSettings({
    super.key,
    required this.showTimer,
    required this.showActions,
    this.onShowTimerChanged,
    this.onShowActionsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final cardColor = context.appThemeColors.surface;
    final labelColor = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;

    Widget row(
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool>? onChanged,
    ) => Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  color: labelColor,
                  decoration: TextDecoration.none,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryLabel,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: primary,
        ),
      ],
    );

    return CupertinoPageScaffold(
      navigationBar: const GlassNavigationBar(middle: Text("Widget Settings")),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: GlassCard(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            color: cardColor,
            borderRadius: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.square_grid_2x2,
                      color: primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Daily Verse Widget',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: labelColor,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                row(
                  'Show Countdown Timer',
                  'Display time until next verse',
                  showTimer,
                  onShowTimerChanged,
                ),
                Container(
                  height: 0.5,
                  color: context.appThemeColors.divider,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                ),
                row(
                  'Show Action Buttons',
                  'Copy, share, and bookmark options',
                  showActions,
                  onShowActionsChanged,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DailyVerseDetailPage extends StatelessWidget {
  final Map<String, dynamic> verse;
  const DailyVerseDetailPage({super.key, required this.verse});

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final cardColor = context.appThemeColors.surface;
    final labelColor = context.appThemeColors.textPrimary;
    final bg = context.appThemeColors.background;

    return CupertinoPageScaffold(
      backgroundColor: bg,
      navigationBar: GlassNavigationBar(middle: const Text('Daily Verse')),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Hero(
              tag: 'daily_verse_card',
              flightShuttleBuilder: (_, animation, _, _, toContext) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) => ClipRect(child: child),
                  child: toContext.widget,
                );
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: GlassCard(
                  padding: const EdgeInsets.all(32),
                  color: cardColor,
                  borderRadius: 24,
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(CupertinoIcons.book, color: primary, size: 28),
                            const SizedBox(width: 10),
                            Text(
                              'Daily Verse',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: primary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          verse["text"] ?? '',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                            color: labelColor,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            verse["verse"] ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: primary,
                              fontStyle: FontStyle.italic,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Builder(
                          builder: (ctx) {
                            final ref = DailyVerse.parseVerseReference(
                              verse["verse"] ?? '',
                            );
                            return VerseActionsNotes(
                              verseText: verse["text"] ?? '',
                              verseReference: verse["verse"] ?? '',
                              book: ref['book'] as String,
                              chapter: ref['chapter'] as int,
                              verse: ref['verse'].toString(),
                              onBookmarkChanged: () {},
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
