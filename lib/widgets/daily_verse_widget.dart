import 'dart:async';
import 'package:flutter/material.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/widgets/verse_actions_notes.dart';
import 'package:provider/provider.dart';

class DailyVerseWidget extends StatefulWidget {
  final bool showTimer;
  final bool showActions;
  // Removed onRefresh as Provider will handle changes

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
    _timer?.cancel(); // Cancel the timer to avoid memory leaks
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);
    final dailyVerse = Provider.of<DailyVerse>(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        return AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: isCompact ? 1.0 : _pulseAnimation.value,
              child: Card(
                elevation: 0,
                margin: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: dailyVerse.todayVerse["text"]!.isEmpty
                      ? const Center(child: CircularProgressIndicator()) // Show loading indicator
                      : isCompact
                          ? _buildCompactLayout(fontSettings, dailyVerse.todayVerse)
                          : _buildFullLayout(fontSettings, dailyVerse.todayVerse),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCompactLayout(FontSettingsProvider fontSettings, Map<String, String> verseData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.auto_stories,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              "Daily Verse",
              style: TextStyle(
                fontFamily: fontSettings.fontFamily,
                fontSize: fontSettings.fontSize - 2,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Spacer(),
            if (widget.showTimer)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _formatDuration(_timeUntilNextVerse), // Use countdown
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize - 4,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          verseData["text"]!,
          style: TextStyle(
            fontFamily: fontSettings.fontFamily,
            fontSize: fontSettings.fontSize,
            fontWeight: FontWeight.w500,
            height: 1.3,
            color: Theme.of(context).colorScheme.onSurface,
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
                  fontFamily: fontSettings.fontFamily,
                  fontSize: fontSettings.fontSize - 3,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.primary,
                  fontStyle: FontStyle.italic,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.showActions) ...[
              Builder(
                builder: (context) {
                  final parsedRef = DailyVerse.parseVerseReference(
                    verseData["verse"]!,
                  );
                  return VerseActionsNotes(
                    verseText: verseData["text"]!,
                    verseReference: verseData["verse"]!,
                    book: parsedRef['book'] as String,
                    chapter: parsedRef['chapter'] as int,
                    verse: parsedRef['verse'].toString(),
                    onBookmarkChanged: () {
                      // Optionally trigger a rebuild or specific action if needed after bookmarking
                      // e.g., Provider.of<DailyVerse>(context, listen: false).loadDailyVerse();
                    },
                  );
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildFullLayout(FontSettingsProvider fontSettings, Map<String, String> verseData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.auto_stories,
              color: Theme.of(context).colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              "Daily Verse",
              style: TextStyle(
                fontFamily: fontSettings.fontFamily,
                fontSize: fontSettings.fontSize + 4,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Spacer(),
            if (widget.showTimer)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      "Next in",
                      style: TextStyle(
                        fontFamily: fontSettings.fontFamily,
                        fontSize: fontSettings.fontSize - 3,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Text(
                      _formatDuration(_timeUntilNextVerse), // Use countdown
                      style: TextStyle(
                        fontFamily: fontSettings.fontFamily,
                        fontSize: fontSettings.fontSize - 1,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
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
            fontFamily: fontSettings.fontFamily,
            fontSize: fontSettings.fontSize + 6,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                verseData["verse"]!,
                style: TextStyle(
                  fontFamily: fontSettings.fontFamily,
                  fontSize: fontSettings.fontSize - 1,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const Spacer(),
            if (widget.showActions) ...[
              Builder(
                builder: (context) {
                  final parsedRef = DailyVerse.parseVerseReference(
                    verseData["verse"]!,
                  );
                  return VerseActionsNotes(
                    verseText: verseData["text"]!,
                    verseReference: verseData["verse"]!,
                    book: parsedRef['book'] as String,
                    chapter: parsedRef['chapter'] as int,
                    verse: parsedRef['verse'].toString(),
                    onBookmarkChanged: () {
                      // Optionally trigger a rebuild or specific action if needed after bookmarking
                    },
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
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  "Next verse in: ${_formatDuration(_timeUntilNextVerse)}", // Use countdown
                  style: TextStyle(
                    fontFamily: fontSettings.fontFamily,
                    fontSize: fontSettings.fontSize - 2,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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

  State<DailyVerseWidgetSettings> createState() =>

      _DailyVerseWidgetSettingsState();

}



class _DailyVerseWidgetSettingsState extends State<DailyVerseWidgetSettings> {

  @override

  Widget build(BuildContext context) {

    return Card(

      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      elevation: 0,

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(

              children: [

                Icon(

                  Icons.widgets,

                  color: Theme.of(context).colorScheme.primary,

                  size: 24,

                ),

                const SizedBox(width: 12),

                Text(

                  'Daily Verse Widget',

                  style: Theme.of(context).textTheme.titleMedium?.copyWith(

                        fontWeight: FontWeight.w600,

                      ),

                ),

              ],

            ),

            const SizedBox(height: 16),

            SwitchListTile(

              title: const Text('Show Countdown Timer'),

              subtitle: const Text('Display time until next verse'),

              value: widget.showTimer,

              onChanged: widget.onShowTimerChanged,
            ),

            SwitchListTile(

              title: const Text('Show Action Buttons'),

              subtitle: const Text('Copy, share, and bookmark options'),

              value: widget.showActions,

              onChanged: widget.onShowActionsChanged,

            ),

          ],

        ),

      ),
    );
  }
}



