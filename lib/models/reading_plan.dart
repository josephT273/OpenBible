enum ScheduleType { daily, weekly, custom }

enum EntryStatus { pending, completed, missed, skipped }

class ReadingPlan {
  final String id;
  final String name;
  final ScheduleType type;
  final DateTime startDate;
  final DateTime endDate;
  final List<String> books;
  final DateTime createdAt;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  const ReadingPlan({
    required this.id,
    required this.name,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.books,
    required this.createdAt,
    this.reminderEnabled = false,
    this.reminderHour = 6,
    this.reminderMinute = 0,
  });

  int get totalDays => endDate.difference(startDate).inDays + 1;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'startDate': startDate.toIso8601String().substring(0, 10),
    'endDate': endDate.toIso8601String().substring(0, 10),
    'books': books,
    'createdAt': createdAt.toIso8601String(),
    'reminderEnabled': reminderEnabled,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
  };

  factory ReadingPlan.fromJson(Map<String, dynamic> json) => ReadingPlan(
    id: json['id'] as String,
    name: json['name'] as String,
    type: ScheduleType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => ScheduleType.daily,
    ),
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    books: (json['books'] as List).cast<String>(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    reminderEnabled: json['reminderEnabled'] as bool? ?? false,
    reminderHour: json['reminderHour'] as int? ?? 6,
    reminderMinute: json['reminderMinute'] as int? ?? 0,
  );
}

class ScheduleEntry {
  final String planId;
  final DateTime date;
  final String book;
  final int chapter;
  EntryStatus status;

  ScheduleEntry({
    required this.planId,
    required this.date,
    required this.book,
    required this.chapter,
    this.status = EntryStatus.pending,
  });

  String get dateKey => date.toIso8601String().substring(0, 10);

  Map<String, dynamic> toJson() => {
    'planId': planId,
    'date': dateKey,
    'book': book,
    'chapter': chapter,
    'status': status.name,
  };

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) => ScheduleEntry(
    planId: json['planId'] as String,
    date: DateTime.parse(json['date'] as String),
    book: json['book'] as String,
    chapter: json['chapter'] as int,
    status: EntryStatus.values.firstWhere(
      (e) => e.name == (json['status'] as String? ?? 'pending'),
    ),
  );
}

class ReadingRecord {
  final DateTime date;
  final int chaptersRead;
  final int planChaptersCompleted;

  const ReadingRecord({
    required this.date,
    this.chaptersRead = 0,
    this.planChaptersCompleted = 0,
  });

  String get dateKey => date.toIso8601String().substring(0, 10);

  Map<String, dynamic> toJson() => {
    'date': dateKey,
    'chaptersRead': chaptersRead,
    'planChaptersCompleted': planChaptersCompleted,
  };

  factory ReadingRecord.fromJson(Map<String, dynamic> json) => ReadingRecord(
    date: DateTime.parse(json['date'] as String),
    chaptersRead: json['chaptersRead'] as int? ?? 0,
    planChaptersCompleted: json['planChaptersCompleted'] as int? ?? 0,
  );

  ReadingRecord copyWith({int? chaptersRead, int? planChaptersCompleted}) =>
      ReadingRecord(
        date: date,
        chaptersRead: chaptersRead ?? this.chaptersRead,
        planChaptersCompleted:
            planChaptersCompleted ?? this.planChaptersCompleted,
      );
}

class PlanValidation {
  final int totalChapters;
  final int totalDays;
  final double chaptersPerDay;
  final DateTime completionDate;
  final bool isValid;
  final String? errorMessage;

  const PlanValidation({
    required this.totalChapters,
    required this.totalDays,
    required this.chaptersPerDay,
    required this.completionDate,
    this.isValid = true,
    this.errorMessage,
  });

  String get workloadLabel {
    if (chaptersPerDay <= 1) return 'Light';
    if (chaptersPerDay <= 3) return 'Moderate';
    if (chaptersPerDay <= 5) return 'Heavy';
    return 'Intense';
  }
}

class ReadingStats {
  final int totalChaptersRead;
  final int totalBooksCompleted;
  final int totalPlansCompleted;
  final int currentStreak;
  final int longestStreak;
  final int missedDays;
  final double consistency;
  final List<ReadingRecord> recentRecords;

  const ReadingStats({
    this.totalChaptersRead = 0,
    this.totalBooksCompleted = 0,
    this.totalPlansCompleted = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.missedDays = 0,
    this.consistency = 0.0,
    this.recentRecords = const [],
  });
}

class BookChapterInfo {
  final String name;
  final int totalChapters;

  const BookChapterInfo({required this.name, required this.totalChapters});
}

class DaySchedule {
  final DateTime date;
  final List<ScheduleEntry> entries;
  int get completedCount => entries.where((e) => e.status == EntryStatus.completed).length;
  int get totalCount => entries.length;

  const DaySchedule({required this.date, required this.entries});
}
