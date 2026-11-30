import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:openbible/services/notification_service.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/utils/bible_loader.dart';

class ReadingPlanProvider extends ChangeNotifier {
  List<ReadingPlan> _plans = [];
  final Map<String, List<ScheduleEntry>> _entries = {};
  final List<ReadingRecord> _records = [];
  ReadingStats _cachedStats = const ReadingStats();
  bool _statsDirty = true;

  AppDatabase get _db => AppDatabase.instance;

  List<ReadingPlan> get plans => List.unmodifiable(_plans);
  List<ReadingRecord> get records => List.unmodifiable(_records);
  ReadingStats get stats {
    if (_statsDirty) {
      _cachedStats = _computeStats();
      _statsDirty = false;
    }
    return _cachedStats;
  }

  // ─── Load / Init ───────────────────────────────────────────────────────────

  Future<void> load() async {
    await _loadPlans();
    await _loadRecords();
    await _detectMissedEntries();
    notifyListeners();
  }

  Future<void> _loadPlans() async {
    final dbPlans = await _db.getAllReadingPlans();
    _plans = dbPlans.map((p) {
      List<String> books = [];
      try {
        books = (jsonDecode(p.books) as List).cast<String>();
      } catch (_) {}
      return ReadingPlan(
        id: p.id,
        name: p.name,
        type: ScheduleType.values.firstWhere(
          (e) => e.name == p.type,
          orElse: () => ScheduleType.daily,
        ),
        startDate: p.startDate,
        endDate: p.endDate,
        books: books,
        createdAt: p.createdAt,
        reminderEnabled: p.reminderEnabled,
        reminderHour: p.reminderHour,
        reminderMinute: p.reminderMinute,
      );
    }).toList();

    for (final plan in _plans) {
      final dbAssignments = await _db.getAssignmentsForPlan(plan.id);
      final entries = dbAssignments.map((a) {
        return ScheduleEntry(
          planId: a.planId,
          date: a.date,
          book: a.book,
          chapter: a.chapter,
          status: EntryStatus.values.firstWhere(
            (e) => e.name == a.status,
            orElse: () => EntryStatus.pending,
          ),
        );
      }).toList();
      _entries[plan.id] = entries;
    }
  }

  Future<void> _loadRecords() async {
    final dbRecords = await _db.getAllReadingPlanRecords();
    _records.clear();
    for (final r in dbRecords) {
      _records.add(ReadingRecord(
        date: r.date,
        chaptersRead: r.chaptersRead,
        planChaptersCompleted: r.planChaptersCompleted,
      ));
    }
    _records.sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> _saveRecords() async {
    for (final r in _records) {
      await _db.insertOrUpdateReadingPlanRecord(
        ReadingPlanRecordsCompanion(
          date: drift.Value(r.date),
          chaptersRead: drift.Value(r.chaptersRead),
          planChaptersCompleted: drift.Value(r.planChaptersCompleted),
        ),
      );
    }
  }

  // ─── Schedule Validation ───────────────────────────────────────────────────

  Future<List<BookChapterInfo>> getBookChapterInfo(List<String> books) async {
    final lastVersion =
        SettingsService.instance.getString('lastVersion') ?? 'KJV.sqlite';
    final dbName =
        lastVersion.endsWith('.sqlite') ? lastVersion : '$lastVersion.sqlite';

    final loader = BibleLoader();
    final result = <BookChapterInfo>[];
    try {
      if (await loader.isBibleDownloaded(dbName)) {
        await loader.openBible(dbName);
        final allBooks = await loader.getBooks();
        for (final bookName in books) {
          final match = allBooks.where((b) => b.name == bookName);
          if (match.isNotEmpty) {
            result.add(BookChapterInfo(
              name: bookName,
              totalChapters: match.first.totalChapter,
            ));
          }
        }
      }
    } catch (_) {}
    loader.close();
    return result;
  }

  Future<PlanValidation?> validatePlan({
    required List<String> books,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (endDate.isBefore(startDate)) {
      return PlanValidation(
        totalChapters: 0,
        totalDays: 0,
        chaptersPerDay: 0,
        completionDate: DateTime(0),
        isValid: false,
        errorMessage: 'End date must be after start date.',
      );
    }

    final info = await getBookChapterInfo(books);
    if (info.isEmpty) {
      return PlanValidation(
        totalChapters: 0,
        totalDays: 0,
        chaptersPerDay: 0,
        completionDate: DateTime(0),
        isValid: false,
        errorMessage: 'No books found in downloaded Bible version.',
      );
    }

    final totalChapters = info.fold<int>(0, (s, b) => s + b.totalChapters);
    final totalDays = endDate.difference(startDate).inDays + 1;

    if (totalDays <= 0) {
      return PlanValidation(
        totalChapters: 0,
        totalDays: 0,
        chaptersPerDay: 0,
        completionDate: DateTime(0),
        isValid: false,
        errorMessage: 'Date range must be at least 1 day.',
      );
    }

    final chaptersPerDay = totalChapters / totalDays;

    if (chaptersPerDay > 10) {
      return PlanValidation(
        totalChapters: totalChapters,
        totalDays: totalDays,
        chaptersPerDay: chaptersPerDay,
        completionDate: endDate,
        isValid: false,
        errorMessage:
            '$totalChapters chapters cannot reasonably be completed in $totalDays days.\n'
            'That\'s ${chaptersPerDay.toStringAsFixed(1)} chapters per day.\n'
            'Try a longer period or fewer books.',
      );
    }

    return PlanValidation(
      totalChapters: totalChapters,
      totalDays: totalDays,
      chaptersPerDay: chaptersPerDay,
      completionDate: endDate,
    );
  }

  // ─── Plan Creation ─────────────────────────────────────────────────────────

  Future<ReadingPlan> createPlan({
    required String name,
    required ScheduleType type,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> books,
    bool reminderEnabled = false,
    int reminderHour = 6,
    int reminderMinute = 0,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final plan = ReadingPlan(
      id: id,
      name: name,
      type: type,
      startDate: startDate,
      endDate: endDate,
      books: books,
      createdAt: DateTime.now(),
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    _plans.add(plan);
    await _db.insertOrUpdateReadingPlan(
      ReadingPlansCompanion(
        id: drift.Value(plan.id),
        name: drift.Value(plan.name),
        type: drift.Value(plan.type.name),
        startDate: drift.Value(plan.startDate),
        endDate: drift.Value(plan.endDate),
        books: drift.Value(jsonEncode(plan.books)),
        createdAt: drift.Value(plan.createdAt),
        reminderEnabled: drift.Value(plan.reminderEnabled),
        reminderHour: drift.Value(plan.reminderHour),
        reminderMinute: drift.Value(plan.reminderMinute),
      ),
    );

    final entries = await _generateEntries(plan);
    _entries[id] = entries;
    await _saveEntries(id);

    if (plan.reminderEnabled) {
      try {
        await NotificationService.instance.scheduleReadingPlanNotification(plan);
      } catch (_) {}
    }

    _markStatsDirty();
    notifyListeners();
    return plan;
  }

  Future<List<ScheduleEntry>> _generateEntries(ReadingPlan plan) async {
    final info = await getBookChapterInfo(plan.books);
    if (info.isEmpty) return [];

    final totalChapters = info.fold<int>(0, (s, b) => s + b.totalChapters);
    final totalDays = plan.totalDays;
    if (totalDays <= 0 || totalChapters <= 0) return [];

    final chaptersPerDay = (totalChapters / totalDays).ceil();
    final entries = <ScheduleEntry>[];
    int bookIdx = 0;
    int chapterInBook = 1;

    for (int day = 0; day < totalDays && bookIdx < info.length; day++) {
      final date = plan.startDate.add(Duration(days: day));
      final chunksForToday = (day == totalDays - 1)
          ? totalChapters - entries.length
          : chaptersPerDay;

      int assigned = 0;
      while (assigned < chunksForToday && bookIdx < info.length) {
        entries.add(ScheduleEntry(
          planId: plan.id,
          date: date,
          book: info[bookIdx].name,
          chapter: chapterInBook,
        ));
        assigned++;
        chapterInBook++;
        if (chapterInBook > info[bookIdx].totalChapters) {
          bookIdx++;
          chapterInBook = 1;
        }
      }
    }

    return entries;
  }

  // ─── General Reading Record ────────────────────────────────────────────────

  Future<void> recordChapterRead(String book, int chapter) async {
    final now = DateTime.now();
    await _addReadingRecord(now, 1);

    // Mark matching entries across all plans and dates (catch-up included)
    for (final plan in _plans) {
      bool changed = false;
      for (final e in _entries[plan.id] ?? []) {
        if (e.book == book && e.chapter == chapter &&
            e.status != EntryStatus.completed) {
          e.status = EntryStatus.completed;
          changed = true;
        }
      }
      if (changed) await _saveEntries(plan.id);
    }

    _markStatsDirty();
    notifyListeners();
  }

  // ─── Entry Status Management ───────────────────────────────────────────────

  List<ScheduleEntry> getEntriesForPlan(String planId) =>
      _entries[planId] ?? [];

  DaySchedule? getTodaySchedule() {
    final todayStr =
        DateTime.now().toIso8601String().substring(0, 10);
    final all = <ScheduleEntry>[];
    for (final plan in _plans) {
      for (final e in _entries[plan.id] ?? []) {
        if (e.dateKey == todayStr) all.add(e);
      }
    }
    if (all.isEmpty) return null;
    return DaySchedule(date: DateTime.now(), entries: all);
  }

  List<DaySchedule> getUpcomingSchedules({int days = 7}) {
    final today = DateTime.now();
    final result = <DaySchedule>[];
    for (int i = 0; i < days; i++) {
      final date = today.add(Duration(days: i));
      final dateStr = date.toIso8601String().substring(0, 10);
      final all = <ScheduleEntry>[];
      for (final plan in _plans) {
        for (final e in _entries[plan.id] ?? []) {
          if (e.dateKey == dateStr) all.add(e);
        }
      }
      if (all.isNotEmpty) result.add(DaySchedule(date: date, entries: all));
    }
    return result;
  }

  List<ScheduleEntry> getMissedEntries() {
    final result = <ScheduleEntry>[];
    for (final plan in _plans) {
      for (final e in _entries[plan.id] ?? []) {
        if (e.status == EntryStatus.missed) result.add(e);
      }
    }
    return result;
  }

  Future<void> markEntryCompleted(String planId, String book, int chapter) async {
    final entries = _entries[planId];
    if (entries == null) return;

    final match = entries.where(
      (e) =>
          e.book == book &&
          e.chapter == chapter &&
          e.status != EntryStatus.completed,
    );

    bool changed = false;
    for (final e in match) {
      e.status = EntryStatus.completed;
      changed = true;
    }

    if (!changed) return;

    await _saveEntries(planId);
    await _addReadingRecord(DateTime.now(), match.length);
    _markStatsDirty();
    notifyListeners();
  }

  Future<void> markDayCompleted(DateTime date) async {
    final dateStr = date.toIso8601String().substring(0, 10);
    int completed = 0;
    for (final plan in _plans) {
      final entries = _entries[plan.id] ?? [];
      for (final e in entries) {
        if (e.dateKey == dateStr && e.status == EntryStatus.missed) {
          e.status = EntryStatus.completed;
          completed++;
        }
      }
      if (completed > 0) await _saveEntries(plan.id);
    }
    if (completed > 0) {
      _markStatsDirty();
      await _addReadingRecord(date, completed);
      notifyListeners();
    }
  }

  Future<void> _detectMissedEntries() async {
    final today = DateTime.now();
    final todayStr = today.toIso8601String().substring(0, 10);
    bool changed = false;

    for (final plan in _plans) {
      final entries = _entries[plan.id] ?? [];
      for (final e in entries) {
        if (e.status == EntryStatus.pending && e.dateKey != todayStr) {
          if (e.date.isBefore(today)) {
            e.status = EntryStatus.missed;
            changed = true;
          }
        }
      }
      if (changed) await _saveEntries(plan.id);
    }
  }

  // ─── Reading Records (Heatmap data) ────────────────────────────────────────

  Future<void> _addReadingRecord(DateTime date, int chapters) async {
    final key = date.toIso8601String().substring(0, 10);
    final idx = _records.indexWhere((r) => r.dateKey == key);
    if (idx >= 0) {
      _records[idx] = _records[idx].copyWith(
        chaptersRead: _records[idx].chaptersRead + chapters,
        planChaptersCompleted:
            _records[idx].planChaptersCompleted + chapters,
      );
    } else {
      _records.add(ReadingRecord(
        date: date,
        chaptersRead: chapters,
        planChaptersCompleted: chapters,
      ));
    }
    _records.sort((a, b) => a.date.compareTo(b.date));
    await _saveRecords();
  }

  List<ReadingRecord> getRecordsForYear(int year) {
    return _records
        .where((r) => r.date.year == year)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  void _markStatsDirty() {
    _statsDirty = true;
  }

  // ─── Statistics ────────────────────────────────────────────────────────────

  ReadingStats _computeStats() {
    int totalChaptersRead = 0;
    int totalPlansCompleted = 0;
    int missedDays = 0;
    final completedDates = <DateTime>{};

    final booksCompletedSet = <String>{};

    for (final plan in _plans) {
      final entries = _entries[plan.id] ?? [];
      final completedInPlan = entries.where(
        (e) => e.status == EntryStatus.completed,
      );
      totalChaptersRead += completedInPlan.length;

      final bookChapters = <String, Set<int>>{};
      for (final e in completedInPlan) {
        completedDates.add(DateTime(e.date.year, e.date.month, e.date.day));
        bookChapters.putIfAbsent(e.book, () => {}).add(e.chapter);
      }
      final missedDatesInPlan = <DateTime>{};
      for (final e in entries) {
        if (e.status == EntryStatus.missed) {
          missedDatesInPlan.add(DateTime(e.date.year, e.date.month, e.date.day));
        }
      }
      missedDays += missedDatesInPlan.length;

      if (entries.isNotEmpty &&
          completedInPlan.length == entries.length) {
        totalPlansCompleted++;
      }
    }

    final bookEntries = <String, List<ScheduleEntry>>{};
    for (final plan in _plans) {
      for (final e in _entries[plan.id] ?? <ScheduleEntry>[]) {
        bookEntries.putIfAbsent(e.book, () => []).add(e);
      }
    }
    for (final entry in bookEntries.entries) {
      final list = entry.value;
      if (list.isNotEmpty &&
          list.every((e) => e.status == EntryStatus.completed)) {
        booksCompletedSet.add(entry.key);
      }
    }

    final firstDate = completedDates.isEmpty
        ? DateTime.now()
        : completedDates.reduce(
            (a, b) => a.isBefore(b) ? a : b,
          );
    final daysSinceStart = DateTime.now().difference(firstDate).inDays + 1;
    final consistency = daysSinceStart > 0
        ? completedDates.length / daysSinceStart
        : 0.0;

    final oldestRecords = _records.take(365).toList();

    return ReadingStats(
      totalChaptersRead: totalChaptersRead,
      totalBooksCompleted: booksCompletedSet.length,
      totalPlansCompleted: totalPlansCompleted,
      missedDays: missedDays,
      consistency: consistency,
      recentRecords: oldestRecords.reversed.toList(),
    );
  }

  // ─── Progress ──────────────────────────────────────────────────────────────

  int getCompletedCount(String planId) {
    return _entries[planId]
            ?.where((e) => e.status == EntryStatus.completed)
            .length ??
        0;
  }

  int getTotalCount(String planId) {
    return _entries[planId]?.length ?? 0;
  }

  double getProgress(String planId) {
    final total = getTotalCount(planId);
    return total == 0 ? 0 : getCompletedCount(planId) / total;
  }

  // ─── Delete / Persist ──────────────────────────────────────────────────────

  Future<void> deletePlan(String planId) async {
    try {
      await NotificationService.instance.cancelNotification(
        NotificationService.notificationIdForPlan(planId),
      );
    } catch (_) {}

    _plans.removeWhere((p) => p.id == planId);
    _entries.remove(planId);
    await _db.deleteReadingPlan(planId);
    await _db.deleteAssignmentsForPlan(planId);
    _markStatsDirty();
    notifyListeners();
  }

  Future<void> updatePlan({
    required String planId,
    required String name,
    required ScheduleType type,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> books,
    required bool reminderEnabled,
    required int reminderHour,
    required int reminderMinute,
  }) async {
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) return;

    final old = _plans[index];
    final scheduleChanged = old.books.join(',') != books.join(',') ||
        old.startDate != startDate ||
        old.endDate != endDate ||
        old.type != type;

    final updated = ReadingPlan(
      id: old.id,
      name: name,
      type: type,
      startDate: startDate,
      endDate: endDate,
      books: books,
      createdAt: old.createdAt,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    _plans[index] = updated;

    if (scheduleChanged) {
      final entries = await _generateEntries(updated);
      _entries[planId] = entries;
      await _saveEntries(planId);
    }

    await _db.insertOrUpdateReadingPlan(
      ReadingPlansCompanion(
        id: drift.Value(updated.id),
        name: drift.Value(updated.name),
        type: drift.Value(updated.type.name),
        startDate: drift.Value(updated.startDate),
        endDate: drift.Value(updated.endDate),
        books: drift.Value(jsonEncode(updated.books)),
        createdAt: drift.Value(updated.createdAt),
        reminderEnabled: drift.Value(updated.reminderEnabled),
        reminderHour: drift.Value(updated.reminderHour),
        reminderMinute: drift.Value(updated.reminderMinute),
      ),
    );
    _markStatsDirty();
    notifyListeners();

    final ns = NotificationService.instance;
    if (reminderEnabled) {
      await ns.scheduleReadingPlanNotification(updated);
    } else {
      await ns.cancelNotification(
        NotificationService.notificationIdForPlan(planId),
      );
    }
  }

  Future<void> updatePlanReminder({
    required String planId,
    required bool reminderEnabled,
    required int reminderHour,
    required int reminderMinute,
  }) async {
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) return;

    final old = _plans[index];
    final updated = ReadingPlan(
      id: old.id,
      name: old.name,
      type: old.type,
      startDate: old.startDate,
      endDate: old.endDate,
      books: old.books,
      createdAt: old.createdAt,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    _plans[index] = updated;
    await _db.insertOrUpdateReadingPlan(
      ReadingPlansCompanion(
        id: drift.Value(updated.id),
        name: drift.Value(updated.name),
        type: drift.Value(updated.type.name),
        startDate: drift.Value(updated.startDate),
        endDate: drift.Value(updated.endDate),
        books: drift.Value(jsonEncode(updated.books)),
        createdAt: drift.Value(updated.createdAt),
        reminderEnabled: drift.Value(updated.reminderEnabled),
        reminderHour: drift.Value(updated.reminderHour),
        reminderMinute: drift.Value(updated.reminderMinute),
      ),
    );
    notifyListeners();

    final ns = NotificationService.instance;
    if (reminderEnabled) {
      await ns.scheduleReadingPlanNotification(updated);
    } else {
      await ns.cancelNotification(
        NotificationService.notificationIdForPlan(planId),
      );
    }
  }

  Future<void> _saveEntries(String planId) async {
    final entries = _entries[planId];
    if (entries == null) return;
    final companions = entries.map((e) {
      return ReadingPlanAssignmentsCompanion(
        planId: drift.Value(planId),
        date: drift.Value(e.date),
        book: drift.Value(e.book),
        chapter: drift.Value(e.chapter),
        status: drift.Value(e.status.name),
      );
    }).toList();
    await _db.replaceAssignmentsForPlan(planId, companions);
  }
}
