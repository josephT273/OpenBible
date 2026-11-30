import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart';
import 'package:openbible/services/migration_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MigrationService', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('migration_test');
      Hive.init(tempDir.path);
    });

    tearDownAll(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('Fresh install detection records completed journal entries', () async {
      final service = MigrationService.instance;
      // When no legacy hive files exist on disk, isMigrationNeeded returns false
      final needed = await service.isMigrationNeeded();
      expect(needed, isFalse);

      final records = await AppDatabase.instance.getAllMigrationRecords();
      expect(records, isNotEmpty);
      for (final r in records) {
        expect(r.status, 'completed');
      }
    });

    test('executeMigration migrates Hive data to SQLite tables', () async {
      // Seed some legacy data in Hive
      final settingsBox = await Hive.openBox('settings');
      await settingsBox.put('appTheme', 'warmSepia');
      await settingsBox.put('fontSize', 18.0);

      final regBox = await Hive.openBox('database_registry');
      await regBox.put('installed_KJV', true);

      final streakBox = await Hive.openBox('app_streak');
      await streakBox.put('streak', 5);
      await streakBox.put('longestStreak', 10);
      await streakBox.put('lastActiveDate', '2026-11-04');

      final service = MigrationService.instance;
      final events = await service.executeMigration().toList();

      expect(events.last.isCompleted, isTrue);

      final db = AppDatabase.instance;
      final themeSetting = await db.getSetting('appTheme');
      expect(themeSetting, 'warmSepia');

      final isKjvInstalled = await db.isDatabaseInstalled('KJV');
      expect(isKjvInstalled, isTrue);

      final streak = await db.getStreak('app_streak');
      expect(streak?.currentStreak, 5);
      expect(streak?.longestStreak, 10);
    });
  });
}
