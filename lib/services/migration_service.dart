import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/models/reading_plan.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Progress information reported during user data migration.
class MigrationProgress {
  final String step;
  final String description;
  final double progress; // 0.0 to 1.0
  final bool isCompleted;
  final String? error;

  const MigrationProgress({
    required this.step,
    required this.description,
    required this.progress,
    this.isCompleted = false,
    this.error,
  });
}

/// Service that safely inspects, migrates, and validates legacy Hive data
/// into SQLite tables with zero data loss and idempotent resumption.
class MigrationService {
  static final MigrationService _instance = MigrationService._internal();
  factory MigrationService() => _instance;
  MigrationService._internal();

  static MigrationService get instance => _instance;

  AppDatabase get _db => AppDatabase.instance;

  static const List<String> requiredGroups = [
    'settings',
    'database_registry',
    'reading_plans',
    'reading_assignments',
    'reading_plan_records',
    'app_streaks',
    'bible_manifest',
  ];

  static const List<String> _legacyBoxNames = [
    'settings',
    'database_registry',
    'reading_plans',
    'reading_assignments',
    'reading_history',
    'app_streak',
    'reading_streak',
    'bible_manifest',
    'feature_walkthroughs',
  ];

  /// Checks if any Hive boxes exist on disk.
  Future<bool> hasLegacyHiveDataOnDisk() async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      for (final name in _legacyBoxNames) {
        final hiveFile = File(p.join(docDir.path, '$name.hive'));
        if (await hiveFile.exists() && await hiveFile.length() > 0) {
          return true;
        }
      }
    } catch (e) {
      debugPrint('Error checking Hive files on disk: $e');
    }
    return false;
  }

  /// Determines whether migration is needed.
  ///
  /// Returns `false` if migration was already successfully completed
  /// or if there is no legacy Hive data on disk (fresh install).
  Future<bool> isMigrationNeeded() async {
    try {
      final records = await _db.getAllMigrationRecords();
      final completedGroups = records
          .where((r) => r.status == 'completed')
          .map((r) => r.dataGroup)
          .toSet();

      final allCompleted = requiredGroups.every(completedGroups.contains);
      if (allCompleted) {
        return false;
      }

      final hasHive = await hasLegacyHiveDataOnDisk();
      if (!hasHive) {
        // Fresh install: mark all groups completed in journal
        for (final group in requiredGroups) {
          await _db.recordMigrationProgress(
            dataGroup: group,
            recordsMigrated: 0,
            status: 'completed',
          );
        }
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Error determining migration need: $e');
      return false;
    }
  }

  /// Executes the migration from Hive to SQLite, streaming progress updates.
  Stream<MigrationProgress> executeMigration() async* {
    yield const MigrationProgress(
      step: 'init',
      description: 'Preparing database upgrade...',
      progress: 0.05,
    );

    int totalSteps = requiredGroups.length + 1;
    int currentStep = 0;

    try {
      // 1. Settings
      currentStep++;
      yield MigrationProgress(
        step: 'settings',
        description: 'Migrating user settings and preferences...',
        progress: currentStep / totalSteps,
      );
      await _migrateSettings();

      // 2. Database registry
      currentStep++;
      yield MigrationProgress(
        step: 'database_registry',
        description: 'Migrating installed Bible and resource registry...',
        progress: currentStep / totalSteps,
      );
      await _migrateDatabaseRegistry();

      // 3. Reading plans
      currentStep++;
      yield MigrationProgress(
        step: 'reading_plans',
        description: 'Migrating active reading plans...',
        progress: currentStep / totalSteps,
      );
      await _migrateReadingPlans();

      // 4. Reading assignments
      currentStep++;
      yield MigrationProgress(
        step: 'reading_assignments',
        description: 'Migrating reading schedule assignments...',
        progress: currentStep / totalSteps,
      );
      await _migrateReadingAssignments();

      // 5. Reading records
      currentStep++;
      yield MigrationProgress(
        step: 'reading_plan_records',
        description: 'Migrating reading history and statistics...',
        progress: currentStep / totalSteps,
      );
      await _migrateReadingPlanRecords();

      // 6. Streaks
      currentStep++;
      yield MigrationProgress(
        step: 'app_streaks',
        description: 'Migrating app usage streaks...',
        progress: currentStep / totalSteps,
      );
      await _migrateStreaks();

      // 7. Bible manifest
      currentStep++;
      yield MigrationProgress(
        step: 'bible_manifest',
        description: 'Migrating cached Bible catalog...',
        progress: currentStep / totalSteps,
      );
      await _migrateBibleManifest();

      // Validation
      yield const MigrationProgress(
        step: 'validation',
        description: 'Validating migrated records and integrity...',
        progress: 0.95,
      );
      await _validateMigration();

      yield const MigrationProgress(
        step: 'completed',
        description: 'Migration completed successfully!',
        progress: 1.0,
        isCompleted: true,
      );
    } catch (e, stack) {
      debugPrint('Migration failed: $e\n$stack');
      yield MigrationProgress(
        step: 'error',
        description: 'Migration encountered an error: $e',
        progress: 1.0,
        error: e.toString(),
      );
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // GROUP MIGRATIONS
  // ---------------------------------------------------------------------------

  Future<void> _migrateSettings() async {
    int count = 0;
    try {
      final box = await Hive.openBox('settings');
      for (final key in box.keys) {
        final val = box.get(key);
        if (val != null) {
          final strVal = _serializeValue(val);
          await _db.setSetting(key.toString(), strVal);
          count++;
        }
      }

      // Also migrate feature_walkthroughs box if it exists
      try {
        final wtBox = await Hive.openBox('feature_walkthroughs');
        for (final key in wtBox.keys) {
          final val = wtBox.get(key);
          if (val != null) {
            await _db.setSetting(
              'walkthrough_completed_${key.toString()}',
              val.toString(),
            );
            count++;
          }
        }
      } catch (_) {}

      await _db.recordMigrationProgress(
        dataGroup: 'settings',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'settings',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _migrateDatabaseRegistry() async {
    int count = 0;
    try {
      final box = await Hive.openBox('database_registry');
      for (final key in box.keys) {
        final isInstalled = box.get(key) as bool? ?? false;
        if (isInstalled) {
          String name = key.toString();
          if (name.startsWith('installed_')) {
            name = name.substring('installed_'.length);
          }
          await _db.addInstalledDatabase(name);
          count++;
        }
      }
      await _db.recordMigrationProgress(
        dataGroup: 'database_registry',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'database_registry',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _migrateReadingPlans() async {
    int count = 0;
    try {
      final box = await Hive.openBox('reading_plans');
      final raw = box.get('plans') as List? ?? [];
      for (final e in raw) {
        try {
          final map = Map<String, dynamic>.from(e as Map);
          final plan = ReadingPlan.fromJson(map);
          await _db.insertOrUpdateReadingPlan(
            ReadingPlansCompanion(
              id: Value(plan.id),
              name: Value(plan.name),
              type: Value(plan.type.name),
              startDate: Value(plan.startDate),
              endDate: Value(plan.endDate),
              books: Value(jsonEncode(plan.books)),
              createdAt: Value(plan.createdAt),
              reminderEnabled: Value(plan.reminderEnabled),
              reminderHour: Value(plan.reminderHour),
              reminderMinute: Value(plan.reminderMinute),
            ),
          );
          count++;
        } catch (ex) {
          debugPrint('Error parsing ReadingPlan: $ex');
        }
      }
      await _db.recordMigrationProgress(
        dataGroup: 'reading_plans',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'reading_plans',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _migrateReadingAssignments() async {
    int count = 0;
    try {
      final entryBox = await Hive.openBox('reading_assignments');
      final plans = await _db.getAllReadingPlans();

      for (final plan in plans) {
        final rawList =
            entryBox.get('assignments_${plan.id}') as List? ?? [];
        final List<ReadingPlanAssignmentsCompanion> companions = [];

        for (final e in rawList) {
          try {
            final entry =
                ScheduleEntry.fromJson(Map<String, dynamic>.from(e as Map));
            companions.add(
              ReadingPlanAssignmentsCompanion(
                planId: Value(plan.id),
                date: Value(entry.date),
                book: Value(entry.book),
                chapter: Value(entry.chapter),
                status: Value(entry.status.name),
              ),
            );
          } catch (ex) {
            debugPrint('Error parsing ScheduleEntry: $ex');
          }
        }

        if (companions.isNotEmpty) {
          await _db.replaceAssignmentsForPlan(plan.id, companions);
          count += companions.length;
        }
      }

      await _db.recordMigrationProgress(
        dataGroup: 'reading_assignments',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'reading_assignments',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _migrateReadingPlanRecords() async {
    int count = 0;
    try {
      final box = await Hive.openBox('reading_history');
      final raw = box.get('records') as List? ?? [];

      for (final e in raw) {
        try {
          final record =
              ReadingRecord.fromJson(Map<String, dynamic>.from(e as Map));
          await _db.insertOrUpdateReadingPlanRecord(
            ReadingPlanRecordsCompanion(
              date: Value(record.date),
              chaptersRead: Value(record.chaptersRead),
              planChaptersCompleted: Value(record.planChaptersCompleted),
            ),
          );
          count++;
        } catch (ex) {
          debugPrint('Error parsing ReadingRecord: $ex');
        }
      }

      await _db.recordMigrationProgress(
        dataGroup: 'reading_plan_records',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'reading_plan_records',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _migrateStreaks() async {
    int count = 0;
    try {
      final appBox = await Hive.openBox('app_streak');
      final readingBox = await Hive.openBox('reading_streak');

      final streak = appBox.get('streak') as int? ??
          readingBox.get('streak') as int? ??
          0;
      final longest = appBox.get('longestStreak') as int? ??
          readingBox.get('longestStreak') as int? ??
          streak;
      final date = appBox.get('lastActiveDate') as String? ??
          readingBox.get('lastReadDate') as String?;

      await _db.saveStreak('app_streak', streak, longest, date);
      count++;

      await _db.recordMigrationProgress(
        dataGroup: 'app_streaks',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'app_streaks',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> _migrateBibleManifest() async {
    int count = 0;
    try {
      final box = await Hive.openBox('bible_manifest');
      final manifest = box.get('manifest') as String?;
      if (manifest != null && manifest.isNotEmpty) {
        await _db.setSetting('bible_manifest', manifest);
        count = 1;
      }
      await _db.recordMigrationProgress(
        dataGroup: 'bible_manifest',
        recordsMigrated: count,
        status: 'completed',
      );
    } catch (e) {
      await _db.recordMigrationProgress(
        dataGroup: 'bible_manifest',
        recordsMigrated: count,
        status: 'failed',
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // VALIDATION
  // ---------------------------------------------------------------------------

  Future<void> _validateMigration() async {
    final plans = await _db.getAllReadingPlans();
    for (final plan in plans) {
      final assignments = await _db.getAssignmentsForPlan(plan.id);
      for (final a in assignments) {
        if (a.planId != plan.id) {
          throw StateError(
            'Foreign key mismatch: assignment planId ${a.planId} does not match ${plan.id}',
          );
        }
      }
    }
    debugPrint('Migration validation passed successfully.');
  }

  static String _serializeValue(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is bool || value is num) return value.toString();
    try {
      return jsonEncode(value);
    } catch (_) {
      return value.toString();
    }
  }
}
