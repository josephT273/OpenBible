import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/services/data_transfer_service.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DataTransferService File Inspection and Formatting', () {
    late Directory tempDir;
    late DataTransferService service;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('transfer_service_test');
      service = DataTransferService();
    });

    tearDownAll(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('InstalledBibleInfo formats sizes correctly', () {
      final itemSmall = InstalledBibleInfo(
        id: 'kjv',
        name: 'King James Version',
        language: 'English',
        fileName: 'kjv.sqlite',
        file: File(p.join(tempDir.path, 'kjv.sqlite')),
        sizeBytes: 1536,
        description: 'KJV Bible',
      );
      expect(itemSmall.formattedSize, '1.5 KB');

      final itemLarge = InstalledBibleInfo(
        id: 'esv',
        name: 'English Standard Version',
        language: 'English',
        fileName: 'esv.sqlite',
        file: File(p.join(tempDir.path, 'esv.sqlite')),
        sizeBytes: 4 * 1024 * 1024 + 512 * 1024,
        description: 'ESV Bible',
      );
      expect(itemLarge.formattedSize, '4.5 MB');
    });

    test('InstalledResourceInfo formats sizes correctly', () {
      final itemBytes = InstalledResourceInfo(
        name: 'Tiny Resource',
        fileName: 'tiny.sqlite',
        file: File(p.join(tempDir.path, 'tiny.sqlite')),
        sizeBytes: 850,
        description: 'Tiny',
      );
      expect(itemBytes.formattedSize, '850 B');

      final itemMb = InstalledResourceInfo(
        name: 'Strongs Hebrew',
        fileName: 'strongs.sqlite',
        file: File(p.join(tempDir.path, 'strongs.sqlite')),
        sizeBytes: 12 * 1024 * 1024,
        description: 'Strongs',
      );
      expect(itemMb.formattedSize, '12 MB');
    });

    test('inspectFile detects non-existent or invalid file as invalid', () async {
      final dummyFile = File(p.join(tempDir.path, 'does_not_exist.sqlite'));
      final result = await service.inspectFile(dummyFile);
      expect(result.type, ImportType.unknown);
    });

    test('inspectFile detects arbitrary non-database text file as unknown', () async {
      final txtFile = File(p.join(tempDir.path, 'notes.txt'));
      await txtFile.writeAsString('Just a simple text file.');

      final result = await service.inspectFile(txtFile);
      expect(result.type, ImportType.unknown);
    });

    test('inspectFile detects SQLite Bible database', () async {
      final bibleFile = File(p.join(tempDir.path, 'sample_bible.sqlite'));
      final db = sqlite3.sqlite3.open(bibleFile.path);
      db.execute('CREATE TABLE metadata (key TEXT, value TEXT);');
      db.execute("INSERT INTO metadata (key, value) VALUES ('name', 'Test Holy Bible'), ('language', 'English');");
      db.execute('CREATE TABLE books (id INTEGER PRIMARY KEY, name TEXT);');
      db.execute('CREATE TABLE verses (id INTEGER PRIMARY KEY, book_id INTEGER, chapter INTEGER, verse INTEGER, text TEXT);');
      db.close();

      final result = await service.inspectFile(bibleFile);
      expect(result.type, ImportType.bible);
      expect(result.title, contains('Test Holy Bible'));
      expect(result.suggestedFileName, 'sample_bible.sqlite');
    });

    test('inspectFile detects SQLite Study Resource database (Strongs)', () async {
      final resourceFile = File(p.join(tempDir.path, 'strongs.sqlite'));
      final db = sqlite3.sqlite3.open(resourceFile.path);
      db.execute('CREATE TABLE strongs (id TEXT PRIMARY KEY, definition TEXT);');
      db.close();

      final result = await service.inspectFile(resourceFile);
      expect(result.type, ImportType.studyResource);
      expect(result.title, contains("Strong's"));
      expect(result.suggestedFileName, 'strongs.sqlite');
    });

    test('inspectFile detects SQLite Study Resource database (Cross References)', () async {
      final crFile = File(p.join(tempDir.path, 'cross_references.sqlite'));
      final db = sqlite3.sqlite3.open(crFile.path);
      db.execute('CREATE TABLE cross_references (id INTEGER PRIMARY KEY, from_v TEXT, to_v TEXT);');
      db.close();

      final result = await service.inspectFile(crFile);
      expect(result.type, ImportType.studyResource);
      expect(result.title, contains('Cross References'));
    });

    test('inspectFile detects SQLite Study Resource database (Catena Commentaries)', () async {
      final commFile = File(p.join(tempDir.path, 'catena_commentaries.sqlite'));
      final db = sqlite3.sqlite3.open(commFile.path);
      db.execute('CREATE TABLE catena_commentaries (id INTEGER PRIMARY KEY, comment TEXT);');
      db.close();

      final result = await service.inspectFile(commFile);
      expect(result.type, ImportType.studyResource);
      expect(result.title, contains('Commentaries'));
    });

    test('inspectFile detects SQLite Study Resource database (Lectionaries)', () async {
      final lectFile = File(p.join(tempDir.path, 'lectionaries.sqlite'));
      final db = sqlite3.sqlite3.open(lectFile.path);
      db.execute('CREATE TABLE lectionaries (id INTEGER PRIMARY KEY, title TEXT);');
      db.close();

      final result = await service.inspectFile(lectFile);
      expect(result.type, ImportType.studyResource);
      expect(result.title, contains('Lectionary'));
    });

    test('inspectFile detects User Data Backup (.openbible zip archive)', () async {
      final backupFile = File(p.join(tempDir.path, 'backup.openbible'));
      final archive = Archive();

      final manifestData = utf8.encode(jsonEncode({
        'version': 1,
        'app': 'OpenBible',
        'createdAt': DateTime.now().toIso8601String(),
        'includes': {'sqlite': true, 'hive': true},
        'boxes': ['settings', 'bookmarks'],
      }));
      archive.addFile(ArchiveFile('openbible_backup_manifest.json', manifestData.length, manifestData));

      final dummySqlite = utf8.encode('DUMMY_SQLITE_DATA');
      archive.addFile(ArchiveFile('db.sqlite', dummySqlite.length, dummySqlite));

      final zipData = ZipEncoder().encode(archive);
      await backupFile.writeAsBytes(zipData);

      final result = await service.inspectFile(backupFile);
      expect(result.type, ImportType.userDataBackup);
      expect(result.title, 'OpenBible User Data Backup');
      expect(result.description, contains('bookmarks, notes & settings'));
    });

    test('inspectFile detects Resources Bundle archive', () async {
      final bundleFile = File(p.join(tempDir.path, 'bundle.zip'));
      final archive = Archive();

      final dummyBible = utf8.encode('DUMMY_BIBLE');
      archive.addFile(ArchiveFile('bibles/custom_kjv.sqlite', dummyBible.length, dummyBible));

      final dummyRes = utf8.encode('DUMMY_RESOURCE');
      archive.addFile(ArchiveFile('resources/strongs.sqlite', dummyRes.length, dummyRes));

      final zipData = ZipEncoder().encode(archive);
      await bundleFile.writeAsBytes(zipData);

      final result = await service.inspectFile(bundleFile);
      expect(result.type, ImportType.resourceBundle);
      expect(result.title, 'OpenBible Resources Bundle');
      expect(result.description, contains('1 Bibles'));
      expect(result.description, contains('1 Study Resources'));
    });

    test('inspectFile detects uppercase .OPENBIBLE user data backup', () async {
      final backupFile = File(p.join(tempDir.path, 'BACKUP.OPENBIBLE'));
      final archive = Archive();

      final manifestData = utf8.encode(jsonEncode({
        'version': 1,
        'app': 'OpenBible',
        'createdAt': DateTime.now().toIso8601String(),
        'includes': {'sqlite': true, 'hive': true},
        'boxes': ['settings'],
      }));
      archive.addFile(ArchiveFile('openbible_backup_manifest.json', manifestData.length, manifestData));

      final zipData = ZipEncoder().encode(archive);
      await backupFile.writeAsBytes(zipData);

      final result = await service.inspectFile(backupFile);
      expect(result.type, ImportType.userDataBackup);
      expect(result.title, 'OpenBible User Data Backup');
    });

    test('inspectFile detects archive without extension via ZIP magic header', () async {
      final headerFile = File(p.join(tempDir.path, 'unnamed_backup'));
      final archive = Archive();

      final manifestData = utf8.encode(jsonEncode({
        'version': 1,
        'type': 'resources_bundle',
        'createdAt': DateTime.now().toIso8601String(),
        'biblesCount': 2,
        'resourcesCount': 1,
      }));
      archive.addFile(ArchiveFile('manifest.json', manifestData.length, manifestData));

      final zipData = ZipEncoder().encode(archive);
      await headerFile.writeAsBytes(zipData);

      final result = await service.inspectFile(headerFile);
      expect(result.type, ImportType.resourceBundle);
      expect(result.title, 'OpenBible Resources Bundle');
    });
  });
}
