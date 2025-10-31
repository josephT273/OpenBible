import 'package:flutter/material.dart';
import 'package:openbible/theme/font_settings_provider.dart';
import 'package:openbible/utils/daily_verse.dart';
import 'package:openbible/widgets/verse_actions_notes.dart';
import 'package:provider/provider.dart';

class DailyVerseWidget extends StatefulWidget {
  final bool showTimer;
  final bool showActions;
  final bool isCompact;
  final VoidCallback? onRefresh;

  const DailyVerseWidget({
    super.key,
    this.showTimer = true,
    this.showActions = true,
    this.isCompact = false,
    this.onRefresh,
  });

  @override
  State<DailyVerseWidget> createState() => _DailyVerseWidgetState();
}

class _DailyVerseWidgetState extends State<DailyVerseWidget>
    with TickerProviderStateMixin {
  Map<String, String> todayVerse = {"verse": "", "text": ""};
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadVerse();
    _setupAnimations();
    _updateTime();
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

  void _updateTime() {
    setState(() {
      _currentTime = DateTime.now();
    });
  }

  Future<void> _loadVerse() async {
    await DailyVerse.loadDailyVerse();
    if (mounted) {
      setState(() {
        todayVerse = DailyVerse.getTodayVerse();
      });
    }
  }

  String _formatTime(DateTime time) {
    final hours = time.hour;
    final minutes = time.minute;
    final seconds = time.second;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSettings = Provider.of<FontSettingsProvider>(context);

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isCompact ? 1.0 : _pulseAnimation.value,
          child: Card(
            elevation: 0,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer,
                    Theme.of(context).colorScheme.secondaryContainer,
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: widget.isCompact
                    ? _buildCompactLayout(fontSettings)
                    : _buildFullLayout(fontSettings),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactLayout(FontSettingsProvider fontSettings) {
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
                  _formatTime(_currentTime),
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
          todayVerse["text"]!,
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
            Text(
              todayVerse["verse"]!,
              style: TextStyle(
                fontFamily: fontSettings.fontFamily,
                fontSize: fontSettings.fontSize - 3,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.primary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const Spacer(),
            if (widget.showActions) ...[
              Builder(
                builder: (context) {
                  final parsedRef = DailyVerse.parseVerseReference(
                    todayVerse["verse"]!,
                  );
                  return VerseActionsNotes(
                    verseText: todayVerse["text"]!,
                    verseReference: todayVerse["verse"]!,
                    book: parsedRef['book'] as String,
                    chapter: parsedRef['chapter'] as int,
                    verse: parsedRef['verse'],
                    onBookmarkChanged: widget.onRefresh,
                  );
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildFullLayout(FontSettingsProvider fontSettings) {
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
                      _formatTime(_currentTime),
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
          todayVerse["text"]!,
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
                todayVerse["verse"]!,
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
                    todayVerse["verse"]!,
                  );
                  return VerseActionsNotes(
                    verseText: todayVerse["text"]!,
                    verseReference: todayVerse["verse"]!,
                    book: parsedRef['book'] as String,
                    chapter: parsedRef['chapter'] as int,
                    verse: parsedRef['verse'],
                    onBookmarkChanged: widget.onRefresh,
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
                  "Current time: ${_formatTime(_currentTime)}",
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
  final bool isCompact;
  final ValueChanged<bool>? onShowTimerChanged;
  final ValueChanged<bool>? onShowActionsChanged;
  final ValueChanged<bool>? onIsCompactChanged;

  const DailyVerseWidgetSettings({
    super.key,
    required this.showTimer,
    required this.showActions,
    required this.isCompact,
    this.onShowTimerChanged,
    this.onShowActionsChanged,
    this.onIsCompactChanged,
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
            SwitchListTile(
              title: const Text('Compact Mode'),
              subtitle: const Text('Smaller widget for space-saving'),
              value: widget.isCompact,
              onChanged: widget.onIsCompactChanged,
            ),
          ],
        ),
      ),
    );
  }
}
