import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/theme/open_bible_theme.dart';
import 'package:openbible/utils/daily_verse.dart';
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
    _setupAnimations();
    _startTimer();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  void _startTimer() {
    _calculateTimeUntilNextVerse();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _calculateTimeUntilNextVerse();
    });
  }

  void _calculateTimeUntilNextVerse() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    if (mounted) {
      setState(() {
        _timeUntilNextVerse = tomorrow.difference(now);
      });
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final dailyVerse = Provider.of<DailyVerse>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        return AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: isCompact ? 1.0 : _pulseAnimation.value,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: CupertinoColors.separator.withValues(alpha: 0.5),
                  ),
                ),
                child: dailyVerse.todayVerse["text"]!.isEmpty
                    ? const Center(child: CupertinoActivityIndicator())
                    : isCompact
                    ? _buildCompactLayout(fontSettings, dailyVerse.todayVerse, isDark, primary)
                    : _buildFullLayout(fontSettings, dailyVerse.todayVerse, isDark, primary),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCompactLayout(
    FontSettingsProvider fontSettings,
    Map<String, String> verseData,
    bool isDark,
    Color primary,
  ) {
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(CupertinoIcons.book, color: primary, size: 20),
            const SizedBox(width: 8),
            Text(
              "Daily Verse",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: primary,
                decoration: TextDecoration.none,
              ),
            ),
            const Spacer(),
            if (widget.showTimer)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _formatDuration(_timeUntilNextVerse),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: primary,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          verseData["text"]!,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.3,
            color: onSurface,
            decoration: TextDecoration.none,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                verseData["verse"]!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: primary,
                  fontStyle: FontStyle.italic,
                  decoration: TextDecoration.none,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.showActions) ...[
              Builder(
                builder: (context) {
                  final parsedRef = DailyVerse.parseVerseReference(verseData["verse"]!);
                  return VerseActionsNotes(
                    verseText: verseData["text"]!,
                    verseReference: verseData["verse"]!,
                    book: parsedRef['book'] as String,
                    chapter: parsedRef['chapter'] as int,
                    verse: parsedRef['verse'].toString(),
                    onBookmarkChanged: () {},
                  );
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildFullLayout(
    FontSettingsProvider fontSettings,
    Map<String, String> verseData,
    bool isDark,
    Color primary,
  ) {
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;
    final surface = isDark ? kDarkSurface : kLightSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(CupertinoIcons.book, color: primary, size: 28),
            const SizedBox(width: 12),
            Text(
              "Daily Verse",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: primary,
                decoration: TextDecoration.none,
              ),
            ),
            const Spacer(),
            if (widget.showTimer)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      "Next in",
                      style: TextStyle(
                        fontSize: 14,
                        color: primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    Text(
                      _formatDuration(_timeUntilNextVerse),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primary,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          verseData["text"]!,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: onSurface,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                verseData["verse"]!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: primary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            const Spacer(),
            if (widget.showActions) ...[
              Builder(
                builder: (context) {
                  final parsedRef = DailyVerse.parseVerseReference(verseData["verse"]!);
                  return VerseActionsNotes(
                    verseText: verseData["text"]!,
                    verseReference: verseData["verse"]!,
                    book: parsedRef['book'] as String,
                    chapter: parsedRef['chapter'] as int,
                    verse: parsedRef['verse'].toString(),
                    onBookmarkChanged: () {},
                  );
                },
              ),
            ],
          ],
        ),
        if (widget.showTimer) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.clock, size: 16, color: onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  "Next verse in: ${_formatDuration(_timeUntilNextVerse)}",
                  style: TextStyle(
                    fontSize: 14,
                    color: onSurfaceVariant,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class DailyVerseWidgetSettings extends StatefulWidget {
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
  State<DailyVerseWidgetSettings> createState() => _DailyVerseWidgetSettingsState();
}

class _DailyVerseWidgetSettingsState extends State<DailyVerseWidgetSettings> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark ? kDarkOnSurfaceVariant : kLightOnSurfaceVariant;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CupertinoColors.separator.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.square_grid_2x2, color: primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'Daily Verse Widget',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Show Timer row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Show Countdown Timer',
                      style: TextStyle(
                        fontSize: 15,
                        color: onSurface,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    Text(
                      'Display time until next verse',
                      style: TextStyle(
                        fontSize: 13,
                        color: onSurfaceVariant,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              CupertinoSwitch(
                value: widget.showTimer,
                onChanged: widget.onShowTimerChanged,
                activeTrackColor: primary,
              ),
            ],
          ),
          Container(height: 0.5, color: CupertinoColors.separator, margin: const EdgeInsets.symmetric(vertical: 12)),
          // Show Actions row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Show Action Buttons',
                      style: TextStyle(
                        fontSize: 15,
                        color: onSurface,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    Text(
                      'Copy, share, and bookmark options',
                      style: TextStyle(
                        fontSize: 13,
                        color: onSurfaceVariant,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
              CupertinoSwitch(
                value: widget.showActions,
                onChanged: widget.onShowActionsChanged,
                activeTrackColor: primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
