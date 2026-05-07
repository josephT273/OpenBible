import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/utils/bible_loader.dart';

class ReadingPlanProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _plans = [];
  final Map<String, List<Map<String, dynamic>>> _assignments = {};
  int _streak = 0;
  int _longestStreak = 0;
  List<int> _claimedMilestones = [];

  List<Map<String, dynamic>> get plans => _plans;
  int get streak => _streak;
  int get longestStreak => _longestStreak;

  static const milestones = [3, 7, 14, 30, 60, 90, 180, 365];

  Future<void> load() async {
    final box = await Hive.openBox('reading_plans');
    _plans = (box.get('plans', defaultValue: []) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final progressBox = await Hive.openBox('reading_assignments');
    for (final plan in _plans) {
      final planId = plan['id'] as String;
      final list = (progressBox.get('assignments_$planId', defaultValue: []) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _assignments[planId] = list;
    }

    final streakBox = await Hive.openBox('reading_streak');
    _streak = streakBox.get('streak', defaultValue: 0) as int;
    _longestStreak = streakBox.get('longestStreak', defaultValue: 0) as int;
    _claimedMilestones = (streakBox.get('claimedMilestones', defaultValue: []) as List)
        .map((e) => e as int)
        .toList();

    notifyListeners();
  }

  Future<void> createPlan({
    required String name,
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> books,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final plan = {
      'id': id,
      'name': name,
      'type': type,
      'startDate': startDate.toIso8601String().substring(0, 10),
      'endDate': endDate.toIso8601String().substring(0, 10),
      'books': books,
      'createdAt': DateTime.now().toIso8601String(),
    };
    _plans.add(plan);
    final box = await Hive.openBox('reading_plans');
    await box.put('plans', _plans);
    await _calculateAssignments(plan);
    notifyListeners();
  }

  Future<void> _calculateAssignments(Map<String, dynamic> plan) async {
    final start = DateTime.parse(plan['startDate'] as String);
    final end = DateTime.parse(plan['endDate'] as String);
    final books = (plan['books'] as List).cast<String>();
    final totalDays = end.difference(start).inDays + 1;
    if (totalDays <= 0) return;

    final settingsBox = await Hive.openBox('settings');
    final lastVersion = settingsBox.get('lastVersion') as String? ?? 'KJV.sqlite';
    final dbName = lastVersion.endsWith('.sqlite') ? lastVersion : '$lastVersion.sqlite';

    final loader = BibleLoader();
    final List<Map<String, dynamic>> bookChapters = [];
    try {
      if (await loader.isBibleDownloaded(dbName)) {
        await loader.openBible(dbName);
        final allBooks = await loader.getBooks();
        for (final bookName in books) {
          final match = allBooks.where((b) => b.name == bookName);
          if (match.isNotEmpty) {
            bookChapters.add({
              'name': bookName,
              'totalChapters': match.first.totalChapter,
            });
          }
        }
      }
    } catch (_) {}
    loader.close();

    if (bookChapters.isEmpty) return;

    final assignments = <Map<String, dynamic>>[];
    int bookIndex = 0;
    int chapterInBook = 1;

    for (int day = 0; day < totalDays; day++) {
      if (bookIndex >= bookChapters.length) break;

      final currentDate = start.add(Duration(days: day));
      final currentBook = bookChapters[bookIndex];
      final currentBookName = currentBook['name'] as String;
      final currentBookTotal = currentBook['totalChapters'] as int;

      assignments.add({
        'planId': plan['id'],
        'date': currentDate.toIso8601String().substring(0, 10),
        'book': currentBookName,
        'chapter': chapterInBook,
        'completed': false,
        'skipped': false,
      });

      chapterInBook++;
      if (chapterInBook > currentBookTotal) {
        bookIndex++;
        chapterInBook = 1;
      }
    }

    final planId = plan['id'] as String;
    _assignments[planId] = assignments;
    final progressBox = await Hive.openBox('reading_assignments');
    await progressBox.put('assignments_$planId', assignments);
  }

  Map<String, dynamic>? getTodaysPlan() {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    for (final plan in _plans) {
      final planId = plan['id'] as String;
      final assignments = _assignments[planId] ?? [];
      final todayList = assignments.where((a) => a['date'] == todayStr).toList();
      if (todayList.isNotEmpty) {
        return {
          'plan': plan,
          'assignments': todayList,
        };
      }
    }
    return null;
  }

  List<Map<String, dynamic>> getAllTodaysPlans() {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final result = <Map<String, dynamic>>[];
    for (final plan in _plans) {
      final planId = plan['id'] as String;
      final assignments = _assignments[planId] ?? [];
      final todayList = assignments.where((a) => a['date'] == todayStr).toList();
      if (todayList.isNotEmpty) {
        result.add({
          'plan': plan,
          'assignments': todayList,
        });
      }
    }
    return result;
  }

  Future<int?> markCompleted(String planId, String date, String book, int chapter) async {
    final assignments = _assignments[planId];
    if (assignments == null) return null;

    final index = assignments.indexWhere(
      (a) => a['date'] == date && a['book'] == book && a['chapter'] == chapter,
    );
    if (index < 0) return null;

    assignments[index]['completed'] = true;
    _assignments[planId] = assignments;

    final progressBox = await Hive.openBox('reading_assignments');
    await progressBox.put('assignments_$planId', assignments);

    await _updateStreak();
    notifyListeners();
    return _checkMilestone();
  }

  Future<void> markSkipped(String planId, String date, String book, int chapter) async {
    final assignments = _assignments[planId];
    if (assignments == null) return;

    final index = assignments.indexWhere(
      (a) => a['date'] == date && a['book'] == book && a['chapter'] == chapter,
    );
    if (index < 0) return;

    assignments[index]['skipped'] = true;
    _assignments[planId] = assignments;

    final progressBox = await Hive.openBox('reading_assignments');
    await progressBox.put('assignments_$planId', assignments);

    // Punishment: skipping resets streak
    final streakBox = await Hive.openBox('reading_streak');
    _streak = 0;
    await streakBox.put('streak', 0);
    await streakBox.put('lastReadDate', DateTime.now().toIso8601String().substring(0, 10));

    notifyListeners();
  }

  Future<void> _updateStreak() async {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final streakBox = await Hive.openBox('reading_streak');
    final lastReadDate = streakBox.get('lastReadDate') as String?;

    if (lastReadDate == todayStr) return;

    if (lastReadDate != null) {
      final last = DateTime.tryParse(lastReadDate);
      if (last != null) {
        final diff = DateTime.now().difference(last).inDays;
        _streak = diff == 1 ? _streak + 1 : 1;
      }
    } else {
      _streak = 1;
    }

    if (_streak > _longestStreak) _longestStreak = _streak;

    await streakBox.put('streak', _streak);
    await streakBox.put('longestStreak', _longestStreak);
    await streakBox.put('lastReadDate', todayStr);
  }

  int? _checkMilestone() {
    for (final m in milestones) {
      if (_streak == m && !_claimedMilestones.contains(m)) {
        _claimedMilestones.add(m);
        Hive.openBox('reading_streak').then((box) {
          box.put('claimedMilestones', _claimedMilestones);
        });
        return m;
      }
    }
    return null;
  }

  int getCompletedCount(String planId) {
    return _assignments[planId]?.where((a) => a['completed'] as bool).length ?? 0;
  }

  int getTotalCount(String planId) {
    return _assignments[planId]?.length ?? 0;
  }

  double getProgress(String planId) {
    final total = getTotalCount(planId);
    return total == 0 ? 0 : getCompletedCount(planId) / total;
  }

  List<Map<String, dynamic>> getAssignmentsForDate(String planId, DateTime date) {
    final dateStr = date.toIso8601String().substring(0, 10);
    return (_assignments[planId] ?? [])
        .where((a) => a['date'] == dateStr)
        .toList();
  }

  Future<void> deletePlan(String planId) async {
    _plans.removeWhere((p) => p['id'] == planId);
    _assignments.remove(planId);
    final box = await Hive.openBox('reading_plans');
    await box.put('plans', _plans);
    final progressBox = await Hive.openBox('reading_assignments');
    await progressBox.delete('assignments_$planId');
    notifyListeners();
  }

  int getNextMilestone() {
    for (final m in milestones) {
      if (_streak < m) return m;
    }
    return milestones.last;
  }

  int getStreakProgressInMilestone() {
    final next = getNextMilestone();
    if (next == 3) return _streak;
    final prev = milestones.lastWhere((m) => m < next, orElse: () => 0);
    return _streak - prev;
  }

  int getMilestoneRange() {
    final next = getNextMilestone();
    if (next == 3) return 3;
    final prev = milestones.lastWhere((m) => m < next, orElse: () => 0);
    return next - prev;
  }
}
