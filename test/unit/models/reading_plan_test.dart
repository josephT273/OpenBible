import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/reading_plan.dart';

void main() {
  group('ReadingPlan', () {
    test('totalDays calculates correctly', () {
      final plan = ReadingPlan(
        id: 'p1',
        name: 'Test',
        type: ScheduleType.daily,
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 7),
        books: ['John'],
        createdAt: DateTime(2024, 1, 1),
      );
      expect(plan.totalDays, 7);
    });

    test('totalDays handles single day', () {
      final plan = ReadingPlan(
        id: 'p1',
        name: 'Test',
        type: ScheduleType.daily,
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 1),
        books: ['John'],
        createdAt: DateTime(2024, 1, 1),
      );
      expect(plan.totalDays, 1);
    });

    test('toJson includes all fields', () {
      final plan = ReadingPlan(
        id: 'p1',
        name: 'Test Plan',
        type: ScheduleType.daily,
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 31),
        books: ['John', 'Romans'],
        createdAt: DateTime(2024, 1, 1, 12, 0, 0),
        reminderEnabled: true,
        reminderHour: 8,
        reminderMinute: 30,
      );
      final json = plan.toJson();
      expect(json['id'], 'p1');
      expect(json['name'], 'Test Plan');
      expect(json['type'], 'daily');
      expect(json['startDate'], '2024-01-01');
      expect(json['endDate'], '2024-01-31');
      expect(json['books'], ['John', 'Romans']);
      expect(json['reminderEnabled'], true);
      expect(json['reminderHour'], 8);
      expect(json['reminderMinute'], 30);
    });
  });

  group('ReadingPlan.fromJson', () {
    test('parses valid JSON', () {
      final plan = ReadingPlan.fromJson({
        'id': 'p1',
        'name': 'Test Plan',
        'type': 'weekly',
        'startDate': '2024-06-01',
        'endDate': '2024-06-30',
        'books': ['Psalms'],
        'createdAt': '2024-06-01T00:00:00.000',
        'reminderEnabled': false,
        'reminderHour': 6,
        'reminderMinute': 0,
      });
      expect(plan.id, 'p1');
      expect(plan.type, ScheduleType.weekly);
      expect(plan.books, ['Psalms']);
    });
  });

  group('ScheduleEntry', () {
    test('dateKey formats correctly', () {
      final entry = ScheduleEntry(
        planId: 'p1',
        date: DateTime(2024, 1, 5),
        book: 'John',
        chapter: 3,
        status: EntryStatus.pending,
      );
      expect(entry.dateKey, '2024-01-05');
    });

    test('toJson and fromJson round-trip', () {
      final entry = ScheduleEntry(
        planId: 'p1',
        date: DateTime(2024, 6, 15),
        book: 'Romans',
        chapter: 8,
        status: EntryStatus.completed,
      );
      final json = entry.toJson();
      final restored = ScheduleEntry.fromJson(json);
      expect(restored.planId, entry.planId);
      expect(restored.book, entry.book);
      expect(restored.chapter, entry.chapter);
      expect(restored.status, EntryStatus.completed);
    });
  });

  group('ReadingRecord', () {
    test('dateKey formats correctly', () {
      final record = ReadingRecord(
        date: DateTime(2024, 6, 15),
        chaptersRead: 3,
        planChaptersCompleted: 1,
      );
      expect(record.dateKey, '2024-06-15');
    });

    test('toJson and fromJson round-trip', () {
      final record = ReadingRecord(
        date: DateTime(2024, 6, 15),
        chaptersRead: 5,
        planChaptersCompleted: 2,
      );
      final json = record.toJson();
      final restored = ReadingRecord.fromJson(json);
      expect(restored.dateKey, record.dateKey);
      expect(restored.chaptersRead, 5);
      expect(restored.planChaptersCompleted, 2);
    });

    test('copyWith overrides fields', () {
      final record = ReadingRecord(
        date: DateTime(2024, 6, 15),
        chaptersRead: 3,
        planChaptersCompleted: 1,
      );
      final updated = record.copyWith(chaptersRead: 10);
      expect(updated.chaptersRead, 10);
      expect(updated.planChaptersCompleted, 1);
      expect(updated.dateKey, '2024-06-15');
    });
  });

  group('PlanValidation', () {
    test('creates valid plan validation', () {
      final v = PlanValidation(
        totalChapters: 30,
        totalDays: 30,
        chaptersPerDay: 1.0,
        completionDate: DateTime(2024, 2, 1),
        isValid: true,
      );
      expect(v.isValid, isTrue);
      expect(v.errorMessage, isNull);
      expect(v.totalChapters, 30);
      expect(v.chaptersPerDay, 1.0);
    });

    test('creates invalid plan validation', () {
      final v = PlanValidation(
        totalChapters: 0,
        totalDays: 0,
        chaptersPerDay: 0,
        completionDate: DateTime(2024, 1, 1),
        isValid: false,
        errorMessage: 'Plan cannot be empty',
      );
      expect(v.isValid, isFalse);
      expect(v.errorMessage, 'Plan cannot be empty');
    });

    test('workloadLabel returns correct label', () {
      final light = PlanValidation(
        totalChapters: 30, totalDays: 30, chaptersPerDay: 1.0,
        completionDate: DateTime(2024, 2, 1),
      );
      expect(light.workloadLabel, 'Light');

      final moderate = PlanValidation(
        totalChapters: 60, totalDays: 30, chaptersPerDay: 2.0,
        completionDate: DateTime(2024, 2, 1),
      );
      expect(moderate.workloadLabel, 'Moderate');

      final heavy = PlanValidation(
        totalChapters: 120, totalDays: 30, chaptersPerDay: 4.0,
        completionDate: DateTime(2024, 2, 1),
      );
      expect(heavy.workloadLabel, 'Heavy');

      final intense = PlanValidation(
        totalChapters: 200, totalDays: 30, chaptersPerDay: 7.0,
        completionDate: DateTime(2024, 2, 1),
      );
      expect(intense.workloadLabel, 'Intense');
    });
  });

  group('DaySchedule', () {
    test('completedCount counts completed entries', () {
      final ds = DaySchedule(
        date: DateTime(2024, 1, 1),
        entries: [
          ScheduleEntry(
            planId: 'p1', date: DateTime(2024, 1, 1),
            book: 'John', chapter: 1, status: EntryStatus.completed,
          ),
          ScheduleEntry(
            planId: 'p1', date: DateTime(2024, 1, 1),
            book: 'John', chapter: 2, status: EntryStatus.pending,
          ),
          ScheduleEntry(
            planId: 'p1', date: DateTime(2024, 1, 1),
            book: 'John', chapter: 3, status: EntryStatus.completed,
          ),
        ],
      );
      expect(ds.completedCount, 2);
    });

    test('completedCount handles empty entries', () {
      final ds = DaySchedule(
        date: DateTime(2024, 1, 1),
        entries: [],
      );
      expect(ds.completedCount, 0);
    });
  });

  group('ReadingStats', () {
    test('can be constructed with default values', () {
      final stats = ReadingStats();
      expect(stats.totalChaptersRead, 0);
      expect(stats.totalBooksCompleted, 0);
      expect(stats.totalPlansCompleted, 0);
      expect(stats.missedDays, 0);
      expect(stats.consistency, 0.0);
      expect(stats.recentRecords, isEmpty);
    });

    test('can be constructed with all fields', () {
      final stats = ReadingStats(
        totalChaptersRead: 120,
        totalBooksCompleted: 3,
        totalPlansCompleted: 1,
        missedDays: 5,
        consistency: 0.85,
        recentRecords: [
          ReadingRecord(
            date: DateTime(2024, 6, 15),
            chaptersRead: 4,
            planChaptersCompleted: 1,
          ),
        ],
      );
      expect(stats.totalChaptersRead, 120);
      expect(stats.totalBooksCompleted, 3);
      expect(stats.totalPlansCompleted, 1);
      expect(stats.missedDays, 5);
      expect(stats.consistency, 0.85);
      expect(stats.recentRecords, hasLength(1));
    });
  });

  group('BookChapterInfo', () {
    test('holds book name and total chapters', () {
      final info = BookChapterInfo(name: 'John', totalChapters: 21);
      expect(info.name, 'John');
      expect(info.totalChapters, 21);
    });
  });

  group('enums', () {
    test('ScheduleType has daily, weekly, custom', () {
      expect(ScheduleType.values, hasLength(3));
      expect(ScheduleType.values, contains(ScheduleType.daily));
      expect(ScheduleType.values, contains(ScheduleType.weekly));
      expect(ScheduleType.values, contains(ScheduleType.custom));
    });

    test('EntryStatus has all four values', () {
      expect(EntryStatus.values, hasLength(4));
      expect(EntryStatus.values, contains(EntryStatus.pending));
      expect(EntryStatus.values, contains(EntryStatus.completed));
      expect(EntryStatus.values, contains(EntryStatus.missed));
      expect(EntryStatus.values, contains(EntryStatus.skipped));
    });
  });
}
