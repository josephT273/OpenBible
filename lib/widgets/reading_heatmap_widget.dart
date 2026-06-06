import 'package:flutter/cupertino.dart';
import 'package:openbible/models/reading_plan.dart';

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
    final cardColor = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground.resolveFrom(context);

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

    final maxChapters = recordMap.values.isEmpty
        ? 1
        : recordMap.values.reduce((a, b) => a > b ? a : b);

    Color cellColor(int? count) {
      if (count == null || count == 0) return fillColor;
      final intensity = (count / maxChapters).clamp(0.0, 1.0);
      if (intensity < 0.25) return primary.withValues(alpha: 0.15);
      if (intensity < 0.5) return primary.withValues(alpha: 0.35);
      if (intensity < 0.75) return primary.withValues(alpha: 0.55);
      return primary.withValues(alpha: 0.8);
    }

    final firstWeekday = startOfYear.weekday;
    final offset = firstWeekday - 1;

    final grid = <int, List<int?>>{};
    for (int d = 0; d < 7; d++) {
      grid[d] = <int?>[];
      for (int i = 0; i < offset; i++) {
        grid[d]!.add(null);
      }
    }

    for (int i = 0; i < daysInYear; i++) {
      final date = startOfYear.add(Duration(days: i));
      final dow = date.weekday == 7 ? 0 : date.weekday;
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
      final col = (offset + doy) ~/ 7;
      monthCols.putIfAbsent(col, () => _monthNames[m]);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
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
                    Text('Less', style: TextStyle(fontSize: 9, color: secondaryLabel, decoration: TextDecoration.none)),
                    const SizedBox(width: 4),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(null), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: cellColor(1), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: primary.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: primary.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(2))),
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: primary.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 4),
                    Text('More', style: TextStyle(fontSize: 9, color: secondaryLabel, decoration: TextDecoration.none)),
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
