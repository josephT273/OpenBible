import 'package:flutter/cupertino.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/glass_card.dart';

class ReadingHeatmapWidget extends StatelessWidget {
  final List<ReadingRecord> records;
  final ValueChanged<int> onYearChanged;

  const ReadingHeatmapWidget({
    super.key,
    required this.records,
    required this.onYearChanged,
  });

  static const _dayLabels = ['Mon', '', 'Wed', '', 'Fri', '', ''];
  static const _monthNames = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final cardColor = context.appThemeColors.surface;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fillColor = context.appThemeColors.cardBackground;

    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final endOfYear = DateTime(now.year, 12, 31);
    final daysInYear = endOfYear.difference(startOfYear).inDays + 1;

    final recordMap = <String, int>{};
    for (final r in records) {
      if (r.date.year == now.year) {
        recordMap[r.dateKey] = r.chaptersRead;
      }
    }

    Color cellColor(int? count) {
      if (count == null || count == 0) return fillColor;
      if (count <= 1) return primary.withValues(alpha: 0.15);
      if (count <= 5) return primary.withValues(alpha: 0.35);
      if (count <= 10) return primary.withValues(alpha: 0.55);
      if (count <= 20) return primary.withValues(alpha: 0.7);
      return primary.withValues(alpha: 0.85);
    }

    final firstWeekday = startOfYear.weekday; // 1 (Mon) .. 7 (Sun)
    final startOffset = firstWeekday - 1; // 0 (Mon) .. 6 (Sun)

    final grid = <int, List<int?>>{
      for (int d = 0; d < 7; d++) d: <int?>[],
    };

    // Pad only the days before Jan 1 in the first week column
    for (int d = 0; d < startOffset; d++) {
      grid[d]!.add(null);
    }

    for (int i = 0; i < daysInYear; i++) {
      final date = startOfYear.add(Duration(days: i));
      final dow = date.weekday - 1; // 0 = Mon .. 6 = Sun
      final key = date.toIso8601String().substring(0, 10);
      grid[dow]!.add(recordMap[key]);
    }

    final maxCols = grid.values.fold<int>(0, (m, l) => l.length > m ? l.length : m);

    for (int d = 0; d < 7; d++) {
      while (grid[d]!.length < maxCols) {
        grid[d]!.add(null);
      }
    }

    final monthCols = <int, String>{};
    for (int m = 1; m <= 12; m++) {
      final first = DateTime(now.year, m, 1);
      if (first.isAfter(endOfYear)) break;
      final doy = first.difference(startOfYear).inDays;
      final col = (startOffset + doy) ~/ 7;
      monthCols.putIfAbsent(col, () => _monthNames[m]);
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: cardColor,
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${now.year} Reading',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
              const Spacer(),
              Text(
                recordMap.isEmpty ? 'No activity' : '${recordMap.length} days',
                style: TextStyle(fontSize: 12, color: secondaryLabel, decoration: TextDecoration.none),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 14,
                  child: Row(
                    children: [
                      const SizedBox(width: 28),
                      ...List.generate(maxCols, (c) {
                        final ml = monthCols[c];
                        return SizedBox(
                          width: 14,
                          child: Text(
                            ml ?? '',
                            style: TextStyle(fontSize: 9, color: secondaryLabel, decoration: TextDecoration.none),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                ...List.generate(7, (row) {
                  final col = grid[row]!;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            _dayLabels[row],
                            style: TextStyle(fontSize: 9, color: secondaryLabel, decoration: TextDecoration.none),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        const SizedBox(width: 4),
                        ...List.generate(maxCols, (c) {
                          return Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: cellColor(c < col.length ? col[c] : null),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('0', style: TextStyle(fontSize: 9, color: secondaryLabel, decoration: TextDecoration.none)),
                    const SizedBox(width: 4),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(null), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(1), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(5), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(10), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(20), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(21), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 4),
                    Text('20+', style: TextStyle(fontSize: 9, color: secondaryLabel, decoration: TextDecoration.none)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
