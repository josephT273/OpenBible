import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:openbible/database/app_database.dart'
    if (dart.library.html) 'package:openbible/database/app_database_web.dart'
    as drift_db;
import 'package:openbible/database/note_database.dart';
import 'package:openbible/models/notes.dart' as note_model;
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/resource_service.dart';
import 'package:openbible/utils/bible_loader.dart';
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

const Map<String, String> kStudyResourceFriendlyNames = {
  'strongs.sqlite': "Strong's Concordance",
  'cross_references.sqlite': 'Cross References',
  'catena_commentaries.sqlite': 'Catena Commentaries',
  'ethiopian_orthodox_lectionary.sqlite': 'Ethiopian Orthodox Lectionary',
  'mekane_eyesus_lectionary.sqlite': 'Mekane Yesus Lectionary',
  'amh_references.sqlite': 'Amharic References',
};

enum ImportType {
  bible,
  studyResource,
  userDataBackup,
  resourceBundle,
  unknown,
}

class ImportDetectionResult {
  final ImportType type;
  final String title;
  final String description;
  final String? identifier;
  final String? suggestedFileName;
  final int fileSizeBytes;
  final Map<String, dynamic> metadata;

  ImportDetectionResult({
    required this.type,
    required this.title,
    required this.description,
    this.identifier,
    this.suggestedFileName,
    required this.fileSizeBytes,
    this.metadata = const {},
  });
}

class RestoreSummary {
  final int notesCount;
  final int bookmarksCount;
  final int highlightsCount;
  final int readingHistoryCount;
  final int hiveBoxesRestored;
  final DateTime? backupDate;

  RestoreSummary({
    required this.notesCount,
    required this.bookmarksCount,
    required this.highlightsCount,
    required this.readingHistoryCount,
    required this.hiveBoxesRestored,
    this.backupDate,
  });
}

class InstalledBibleInfo {
  final String id;
  final String name;
  final String language;
  final String fileName;
  final File file;
  final int sizeBytes;
  final String description;

  InstalledBibleInfo({
    required this.id,
    required this.name,
    required this.language,
    required this.fileName,
    required this.file,
    required this.sizeBytes,
    required this.description,
  });

  String get formattedSize => DataTransferService().formatBytes(sizeBytes);
}

class InstalledResourceInfo {
  final String fileName;
  final String name;
  final File file;
  final int sizeBytes;
  final String description;

  InstalledResourceInfo({
    required this.fileName,
    required this.name,
    required this.file,
    required this.sizeBytes,
    required this.description,
  });

  String get formattedSize => DataTransferService().formatBytes(sizeBytes);
}

/// Service that handles sharing, exporting, and importing:
/// - Downloaded Study Resources (.sqlite files)
/// - Downloaded Bible translations (.sqlite files)
/// - Full user data backups (Drift SQLite database + Hive boxes in .openbible archives)
/// - Offline resources bundles (.openbible bundles containing all downloaded databases)
class DataTransferService {
  static final DataTransferService _instance = DataTransferService._();
  factory DataTransferService() => _instance;
  DataTransferService._();

  static const List<String> _hiveBackupBoxes = [
    'settings',
    'database_registry',
    'reading_plans',
    'reading_assignments',
    'reading_history',
    'reading_streak',
    'app_streak',
    'feature_walkthroughs',
  ];

  // ---------------------------------------------------------------------------
  // LISTING INSTALLED BIBLES & STUDY RESOURCES
  // ---------------------------------------------------------------------------

  /// Returns all downloaded Bible SQLite files.
  Future<List<InstalledBibleInfo>> getInstalledBibles() async {
    final loader = BibleLoader();
    final dir = await loader.getBibleDirPublic();
    final List<InstalledBibleInfo> list = [];

    if (!await dir.exists()) return list;

    final files = dir.listSync();
    for (final entity in files) {
      if (entity is File &&
          entity.path.endsWith('.sqlite') &&
          !entity.path.endsWith('amharic_daily.sqlite') &&
          !entity.path.endsWith('daily_verses.sqlite') &&
          !entity.path.endsWith('cross_reference_targets.sqlite')) {
        final fileName = p.basename(entity.path);
        final size = await entity.length();
        String id = fileName.replaceAll('.sqlite', '');
        String name = id;
        String language = '';
        String description = '';

        sqlite3.Database? db;
        try {
          db = sqlite3.sqlite3.open(entity.path);
          final rows = db.select("SELECT * FROM metadata LIMIT 1;");
          if (rows.isNotEmpty) {
            final row = rows.first;
            name = row['name']?.toString() ?? name;
            id = row['shortname']?.toString() ?? id;
            language = row['lang']?.toString() ?? '';
            description = row['description']?.toString() ?? '';
          }
        } catch (_) {
          // Fall back to filename
        } finally {
          db?.close();
        }

        list.add(
          InstalledBibleInfo(
            id: id,
            name: name,
            language: language,
            fileName: fileName,
            file: entity,
            sizeBytes: size,
            description: description,
          ),
        );
      }
    }

    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  /// Returns all downloaded study resource SQLite files.
  Future<List<InstalledResourceInfo>> getInstalledResources() async {
    final dir = await ResourceService.getResourceDir();
    final List<InstalledResourceInfo> list = [];

    if (!await dir.exists()) return list;

    final files = dir.listSync();
    for (final entity in files) {
      if (entity is File && entity.path.endsWith('.sqlite')) {
        final fileName = p.basename(entity.path);
        final size = await entity.length();
        final friendlyName =
            kStudyResourceFriendlyNames[fileName] ?? fileName.replaceAll('.sqlite', '');

        list.add(
          InstalledResourceInfo(
            fileName: fileName,
            name: friendlyName,
            file: entity,
            sizeBytes: size,
            description: 'Study resource file',
          ),
        );
      }
    }

    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  // ---------------------------------------------------------------------------
  // SHARING & DIRECT EXPORT
  // ---------------------------------------------------------------------------

  /// Shares a single file (SQLite database or backup) using the system share sheet.
  Future<void> shareFile(
    File file, {
    String? title,
    String? text,
  }) async {
    final fileName = p.basename(file.path);
    final subject = title ?? fileName;
    final shareText = text ?? 'OpenBible resource: $subject';

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        title: subject,
        text: shareText,
      ),
    );
  }

  /// Exports a file to a user-selected destination.
  ///
  /// On Android and iOS, uses native Storage Access Framework via [FilePicker.saveFile]
  /// to avoid Android Scoped Storage POSIX "Operation not permitted" errors.
  /// Falls back smoothly to the system share sheet if direct save dialog encounters an issue.
  Future<String?> exportFileToDirectory(
    File sourceFile, {
    String? suggestedName,
  }) async {
    if (!await sourceFile.exists()) {
      throw FileSystemException('Source file does not exist', sourceFile.path);
    }

    final targetName = suggestedName ?? p.basename(sourceFile.path);
    final bytes = await sourceFile.readAsBytes();

    try {
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Save $targetName',
        fileName: targetName,
        bytes: bytes,
      );

      if (savedUri != null) {
        return savedUri.path.isNotEmpty ? savedUri.path : targetName;
      }
      return null;
    } catch (e) {
      debugPrint('FilePicker.saveFile failed, falling back to shareFile: $e');
      await shareFile(
        sourceFile,
        title: targetName,
        text: 'Save or share $targetName',
      );
      return 'shared';
    }
  }

  // ---------------------------------------------------------------------------
  // FULL USER DATA BACKUP (Drift SQLite db.sqlite + Hive boxes)
  // ---------------------------------------------------------------------------

  /// Exports Drift SQLite database + all Hive user boxes into a .openbible archive.
  Future<File> createUserDataBackup() async {
    final docDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docDir.path, 'db.sqlite'));

    // 1. Gather Drift DB bytes if it exists
    List<int>? dbBytes;
    if (await dbFile.exists()) {
      dbBytes = await dbFile.readAsBytes();
    }

    // 2. Gather Hive boxes and serialize to JSON
    final Map<String, dynamic> hiveExport = {};
    for (final boxName in _hiveBackupBoxes) {
      try {
        final box = await Hive.openBox(boxName);
        final Map<String, dynamic> boxMap = {};
        for (final key in box.keys) {
          final value = box.get(key);
          boxMap[key.toString()] = _sanitizeForJson(value);
        }
        hiveExport[boxName] = boxMap;
      } catch (e) {
        debugPrint('Error exporting Hive box $boxName: $e');
      }
    }

    final hiveJsonBytes = utf8.encode(jsonEncode(hiveExport));

    // 3. Create manifest
    final manifest = {
      'type': 'user_data_backup',
      'version': 1,
      'appName': 'OpenBible',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'hasSqliteDb': dbBytes != null,
      'sqliteDbSize': dbBytes?.length ?? 0,
      'hiveBoxesCount': hiveExport.length,
      'hiveBoxes': hiveExport.keys.toList(),
    };
    final manifestBytes = utf8.encode(jsonEncode(manifest));

    // 4. Build zip archive
    final archive = Archive();
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );
    if (dbBytes != null) {
      archive.addFile(
        ArchiveFile('user_data.sqlite', dbBytes.length, dbBytes),
      );
    }
    archive.addFile(
      ArchiveFile('hive_data.json', hiveJsonBytes.length, hiveJsonBytes),
    );

    final zipBytes = ZipEncoder().encode(archive);

    final tempDir = await getTemporaryDirectory();
    final now = DateTime.now();
    final dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final backupFile = File(
      p.join(tempDir.path, 'OpenBible_Backup_$dateStr.openbible'),
    );
    await backupFile.writeAsBytes(zipBytes);
    return backupFile;
  }

  /// Generates user data backup and invokes the system share sheet.
  Future<void> shareUserDataBackup() async {
    final backupFile = await createUserDataBackup();
    await shareFile(
      backupFile,
      title: 'OpenBible User Data Backup',
      text: 'My OpenBible user data backup (bookmarks, notes, reading progress & settings)',
    );
  }

  // ---------------------------------------------------------------------------
  // ALL RESOURCES BUNDLE EXPORT
  // ---------------------------------------------------------------------------

  /// Creates a single portable .openbible archive containing all downloaded Bibles
  /// and Study Resources so a friend can receive all offline data at once.
  Future<File> createResourcesBundle() async {
    final bibles = await getInstalledBibles();
    final resources = await getInstalledResources();

    final archive = Archive();

    for (final b in bibles) {
      if (await b.file.exists()) {
        final bytes = await b.file.readAsBytes();
        archive.addFile(
          ArchiveFile('bibles/${b.fileName}', bytes.length, bytes),
        );
      }
    }

    for (final r in resources) {
      if (await r.file.exists()) {
        final bytes = await r.file.readAsBytes();
        archive.addFile(
          ArchiveFile('resources/${r.fileName}', bytes.length, bytes),
        );
      }
    }

    final manifest = {
      'type': 'resources_bundle',
      'version': 1,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'biblesCount': bibles.length,
      'bibles': bibles.map((b) => {'id': b.id, 'name': b.name, 'file': b.fileName}).toList(),
      'resourcesCount': resources.length,
      'resources': resources.map((r) => {'name': r.name, 'file': r.fileName}).toList(),
    };
    final manifestBytes = utf8.encode(jsonEncode(manifest));
    archive.addFile(
      ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
    );

    final zipBytes = ZipEncoder().encode(archive);

    final tempDir = await getTemporaryDirectory();
    final now = DateTime.now();
    final dateStr =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final bundleFile = File(
      p.join(tempDir.path, 'OpenBible_Resources_Bundle_$dateStr.openbible'),
    );
    await bundleFile.writeAsBytes(zipBytes);
    return bundleFile;
  }

  /// Generates the all-resources bundle and shares it via system share sheet.
  Future<void> shareResourcesBundle() async {
    final bundleFile = await createResourcesBundle();
    await shareFile(
      bundleFile,
      title: 'OpenBible Offline Resources Bundle',
      text: 'OpenBible complete offline Bible and study resources pack',
    );
  }

  // ---------------------------------------------------------------------------
  // FILE INSPECTION & UNIVERSAL IMPORT
  // ---------------------------------------------------------------------------

  /// Picks a file (.sqlite, .db, .openbible, .zip) from storage.
  ///
  /// Uses [FileType.any] to ensure custom extensions like .openbible are
  /// recognized and selectable across all platforms (Android, iOS, Linux, Windows, macOS).
  /// On Android and iOS, [FileType.custom] drops non-standard extensions that
  /// lack registered system MIME types/UTIs, causing .openbible files
  /// to be grayed out or filtered out in the native file selector.
  ///
  /// Detailed validation and format detection are performed in [inspectFile].
  Future<File?> pickFileToImport() async {
    final result = await FilePicker.pickFiles(
      type: FileType.any,
      dialogTitle: 'Select OpenBible Backup, Bible, or Resource File',
    );
    if (result.isEmpty) {
      return null;
    }

    final fileInfo = result.first;
    if (fileInfo.path != null && await File(fileInfo.path!).exists()) {
      return File(fileInfo.path!);
    }

    try {
      final bytes = await fileInfo.readAsBytes();
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, fileInfo.name));
      await tempFile.writeAsBytes(bytes);
      return tempFile;
    } catch (_) {}

    return null;
  }

  /// Inspects a file to determine if it is a Bible translation, study resource,
  /// user data backup, or resources bundle.
  Future<ImportDetectionResult> inspectFile(File file) async {
    if (!await file.exists()) {
      return ImportDetectionResult(
        type: ImportType.unknown,
        title: 'File Not Found',
        description: 'The specified file does not exist on disk.',
        fileSizeBytes: 0,
      );
    }

    final fileName = p.basename(file.path);
    final size = await file.length();
    final lowerName = fileName.toLowerCase();

    // 1. Check if it's an OpenBible or Zip archive (by extension or ZIP magic header)
    bool isZipArchive =
        lowerName.endsWith('.openbible') || lowerName.endsWith('.zip');
    if (!isZipArchive && size >= 4) {
      try {
        final raf = await file.open(mode: FileMode.read);
        final header = await raf.read(4);
        await raf.close();
        if (header.length >= 4 &&
            header[0] == 0x50 &&
            header[1] == 0x4B &&
            (header[2] == 0x03 || header[2] == 0x05 || header[2] == 0x07)) {
          isZipArchive = true;
        }
      } catch (_) {}
    }

    if (isZipArchive) {
      try {
        final bytes = await file.readAsBytes();
        final archive = ZipDecoder().decodeBytes(bytes);
        final manifestFile = archive.findFile('manifest.json') ??
            archive.findFile('openbible_backup_manifest.json') ??
            archive.findFile('openbible_bundle_manifest.json');
        if (manifestFile != null) {
          final manifestStr = utf8.decode(manifestFile.content as List<int>);
          final manifest = jsonDecode(manifestStr) as Map<String, dynamic>;
          final type = manifest['type']?.toString();
          if (type == 'resources_bundle' ||
              archive.findFile('openbible_bundle_manifest.json') != null) {
            return ImportDetectionResult(
              type: ImportType.resourceBundle,
              title: 'OpenBible Resources Bundle',
              description:
                  'Contains ${manifest['biblesCount'] ?? 0} Bibles and ${manifest['resourcesCount'] ?? 0} study resources.',
              fileSizeBytes: size,
              metadata: manifest,
            );
          }
          return ImportDetectionResult(
            type: ImportType.userDataBackup,
            title: 'OpenBible User Data Backup',
            description:
                'Backup created on ${manifest['createdAt'] ?? 'unknown date'}. Contains bookmarks, notes & settings.',
            fileSizeBytes: size,
            metadata: manifest,
          );
        } else {
          final bibles = archive.files
              .where((f) =>
                  f.name.startsWith('bibles/') && f.name.endsWith('.sqlite'))
              .length;
          final resources = archive.files
              .where((f) =>
                  f.name.startsWith('resources/') && f.name.endsWith('.sqlite'))
              .length;
          if (bibles > 0 || resources > 0) {
            return ImportDetectionResult(
              type: ImportType.resourceBundle,
              title: 'OpenBible Resources Bundle',
              description:
                  'Contains $bibles Bibles and $resources Study Resources.',
              fileSizeBytes: size,
              metadata: {'biblesCount': bibles, 'resourcesCount': resources},
            );
          }
        }
      } catch (_) {}
    }

    // 2. Check if it's a SQLite database
    try {
      final db = sqlite3.sqlite3.open(file.path);
      try {
        final rows =
            db.select("SELECT name FROM sqlite_master WHERE type='table';");
        final tables =
            rows.map((r) => r['name'].toString().toLowerCase()).toSet();

        // Check if it's a Bible:
        if (tables.contains('verses') &&
            (tables.contains('books') || tables.contains('metadata'))) {
          String name = p.basenameWithoutExtension(fileName);
          String shortname = name;
          String lang = '';
          String desc = '';

          if (tables.contains('metadata')) {
            try {
              final metaRows = db.select("SELECT * FROM metadata;");
              for (final r in metaRows) {
                if (r.containsKey('key') && r.containsKey('value')) {
                  final k = r['key']?.toString().toLowerCase();
                  final v = r['value']?.toString() ?? '';
                  if (k == 'name') name = v;
                  if (k == 'shortname') shortname = v;
                  if (k == 'language' || k == 'lang') lang = v;
                  if (k == 'description' || k == 'desc') desc = v;
                } else {
                  name = r['name']?.toString() ?? name;
                  shortname = r['shortname']?.toString() ?? shortname;
                  lang = r['lang']?.toString() ?? lang;
                  desc = r['description']?.toString() ?? desc;
                }
              }
            } catch (_) {}
          }

          final safeFile = '${shortname.replaceAll(' ', '_')}.sqlite';
          return ImportDetectionResult(
            type: ImportType.bible,
            title: name,
            description:
                'Bible translation ($shortname)${lang.isNotEmpty ? " · $lang" : ""}',
            identifier: shortname,
            suggestedFileName: safeFile,
            fileSizeBytes: size,
            metadata: {
              'name': name,
              'shortname': shortname,
              'lang': lang,
              'desc': desc,
            },
          );
        }

        // Check if it's a raw User Data Drift Database or Notes Database
        if (tables.contains('notes') || tables.contains('verse_bookmarks')) {
          final hasNotes = tables.contains('notes');
          final hasBookmarks = tables.contains('verse_bookmarks');
          return ImportDetectionResult(
            type: ImportType.userDataBackup,
            title: hasNotes && hasBookmarks
                ? 'OpenBible User Database (db.sqlite)'
                : hasNotes
                    ? 'OpenBible Notes Database'
                    : 'OpenBible Bookmarks Database',
            description:
                'SQLite database containing ${[if (hasNotes) "notes", if (hasBookmarks) "bookmarks", if (tables.contains("highlights")) "highlights"].join(", ")}.',
            fileSizeBytes: size,
            metadata: {
              'tables': tables.toList(),
              'hasNotes': hasNotes,
              'hasBookmarks': hasBookmarks,
            },
          );
        }

        // Check Study Resources
        // Strong's Concordance
        if (tables.any((t) => t.contains('strong')) ||
            fileName.toLowerCase().contains('strong')) {
          return ImportDetectionResult(
            type: ImportType.studyResource,
            title: "Strong's Concordance",
            description: 'Greek & Hebrew lexicons',
            identifier: 'strongs.sqlite',
            suggestedFileName: 'strongs.sqlite',
            fileSizeBytes: size,
          );
        }

        // Cross References
        if (tables.any((t) => t.contains('cross_ref')) ||
            fileName.toLowerCase().contains('cross_ref')) {
          return ImportDetectionResult(
            type: ImportType.studyResource,
            title: 'Cross References',
            description: 'Treasury of Scripture Knowledge cross-references',
            identifier: 'cross_references.sqlite',
            suggestedFileName: 'cross_references.sqlite',
            fileSizeBytes: size,
          );
        }

        // Catena Commentaries
        if (tables.any((t) => t.contains('catena') || t.contains('commentar')) ||
            fileName.toLowerCase().contains('commentar')) {
          return ImportDetectionResult(
            type: ImportType.studyResource,
            title: 'Catena Commentaries',
            description: 'Early church fathers & biblical commentaries',
            identifier: 'catena_commentaries.sqlite',
            suggestedFileName: 'catena_commentaries.sqlite',
            fileSizeBytes: size,
          );
        }

        // Ethiopian Orthodox Lectionary / General Lectionaries
        if (tables.any((t) => t.contains('lectionar')) ||
            fileName.toLowerCase().contains('ethiopian') ||
            fileName.toLowerCase().contains('orthodox') ||
            fileName.toLowerCase().contains('lectionar')) {
          return ImportDetectionResult(
            type: ImportType.studyResource,
            title: 'Ethiopian Orthodox Lectionary',
            description: 'Traditional daily liturgical scripture readings',
            identifier: 'ethiopian_orthodox_lectionary.sqlite',
            suggestedFileName: 'ethiopian_orthodox_lectionary.sqlite',
            fileSizeBytes: size,
          );
        }

        // Mekane Yesus Lectionary
        if (fileName.toLowerCase().contains('mekane') ||
            fileName.toLowerCase().contains('eyesus')) {
          return ImportDetectionResult(
            type: ImportType.studyResource,
            title: 'Mekane Yesus Lectionary',
            description: 'EECMY Lutheran daily liturgical scripture readings',
            identifier: 'mekane_eyesus_lectionary.sqlite',
            suggestedFileName: 'mekane_eyesus_lectionary.sqlite',
            fileSizeBytes: size,
          );
        }

        // Amharic References
        if (fileName.toLowerCase().contains('amh_ref')) {
          return ImportDetectionResult(
            type: ImportType.studyResource,
            title: 'Amharic References',
            description: 'Cross-reference index in Amharic',
            identifier: 'amh_references.sqlite',
            suggestedFileName: 'amh_references.sqlite',
            fileSizeBytes: size,
          );
        }

        // Generic SQLite database
        return ImportDetectionResult(
          type: ImportType.unknown,
          title: fileName,
          description:
              'SQLite database with ${tables.length} tables (${tables.take(3).join(', ')})',
          fileSizeBytes: size,
        );
      } finally {
        db.close();
      }
    } catch (_) {
      // Not a valid SQLite database
    }

    return ImportDetectionResult(
      type: ImportType.unknown,
      title: fileName,
      description: 'Unsupported or unreadable file format',
      fileSizeBytes: size,
    );
  }

  /// Executes the import based on the detected file type.
  Future<String> executeImport(
    File file,
    ImportDetectionResult detection,
  ) async {
    switch (detection.type) {
      case ImportType.bible:
        final loader = BibleLoader();
        final bibleDir = await loader.getBibleDirPublic();
        final targetFileName = detection.suggestedFileName ?? p.basename(file.path);
        final targetPath = p.join(bibleDir.path, targetFileName);
        final targetFile = File(targetPath);
        await _safeCopyOrWriteFile(file, targetFile);
        return 'Successfully imported Bible translation: ${detection.title}';

      case ImportType.studyResource:
        final resDir = await ResourceService.getResourceDir();
        final targetFileName = detection.suggestedFileName ?? p.basename(file.path);
        final targetPath = p.join(resDir.path, targetFileName);
        final targetFile = File(targetPath);
        await _safeCopyOrWriteFile(file, targetFile);
        DatabaseRegistryService().markInstalled(targetFileName);
        return 'Successfully imported study resource: ${detection.title}';

      case ImportType.userDataBackup:
        await restoreUserDataBackup(file);
        return 'Successfully restored user data and settings!';

      case ImportType.resourceBundle:
        final count = await importResourcesBundle(file);
        return 'Successfully imported resources bundle ($count databases installed)!';

      case ImportType.unknown:
        throw Exception(
          'Cannot import unknown file format. OpenBible expects Bible/resource SQLite databases (.sqlite, .db) or .openbible backups.',
        );
    }
  }

  /// Copies a file safely, falling back to byte reading/writing if direct POSIX copy
  /// is blocked by platform sandbox permissions.
  Future<void> _safeCopyOrWriteFile(File source, File target) async {
    try {
      await source.copy(target.path);
    } catch (_) {
      final bytes = await source.readAsBytes();
      await target.writeAsBytes(bytes, flush: true);
    }
  }

  /// Restores user data from a .openbible archive or raw SQLite database.
  /// Deletes stale SQLite Write-Ahead Log (.wal) and Shared Memory (.shm) files
  /// to ensure the SQLite engine re-reads the restored database from scratch rather
  /// than recovering stale pages from the prior session.
  Future<void> _cleanWalAndShmFiles(Directory docDir) async {
    final walFile = File(p.join(docDir.path, 'db.sqlite-wal'));
    if (await walFile.exists()) {
      try {
        await walFile.delete();
      } catch (_) {}
    }
    final shmFile = File(p.join(docDir.path, 'db.sqlite-shm'));
    if (await shmFile.exists()) {
      try {
        await shmFile.delete();
      } catch (_) {}
    }
  }

  /// Imports note rows from a standalone or external SQLite database into the
  /// active OpenBible database.
  Future<int> _importNotesFromSqlite(File file) async {
    final db = sqlite3.sqlite3.open(file.path);
    int imported = 0;
    try {
      final rows = db.select("SELECT * FROM notes;");
      for (final row in rows) {
        try {
          final title = row['title']?.toString() ?? '';
          final content = row['content']?.toString() ?? '';
          if (title.isEmpty && content.isEmpty) continue;

          final verse = row['verse']?.toString();
          final verseReference = row['verseReference']?.toString() ??
              row['verse_reference']?.toString();
          final book = row['book']?.toString();
          final chapter = row['chapter'] is int
              ? row['chapter'] as int
              : int.tryParse(row['chapter']?.toString() ?? '');
          final verseNumber = row['verseNumber']?.toString() ??
              row['verse_number']?.toString();
          final isBookmark = row['isBookmark'] == 1 ||
              row['is_bookmark'] == 1 ||
              row['isBookmark'] == true;

          DateTime date = DateTime.now();
          if (row['date'] != null) {
            date = DateTime.tryParse(row['date'].toString()) ?? DateTime.now();
          }
          DateTime lastModified = date;
          if (row['lastModified'] != null || row['last_modified'] != null) {
            final lmStr =
                (row['lastModified'] ?? row['last_modified']).toString();
            lastModified = DateTime.tryParse(lmStr) ?? date;
          }

          final note = note_model.Note(
            title: title,
            content: content,
            verse: verse,
            verseReference: verseReference,
            book: book,
            chapter: chapter,
            verseNumber: verseNumber,
            date: date,
            lastModified: lastModified,
            isBookmark: isBookmark,
            isLocalOnly: true,
          );
          await drift_db.AppDatabase.instance.addNote(note);
          imported++;
        } catch (e) {
          debugPrint('Error importing note row: $e');
        }
      }
    } finally {
      db.close();
    }
    return imported;
  }

  /// Restores user data from a .openbible archive or raw SQLite database.
  Future<RestoreSummary> restoreUserDataBackup(File backupFile) async {
    final fileName = p.basename(backupFile.path);

    // Raw SQLite db file restore
    if (fileName.endsWith('.sqlite') || fileName.endsWith('.db')) {
      final docDir = await getApplicationDocumentsDirectory();
      final targetDb = File(p.join(docDir.path, 'db.sqlite'));

      bool isFullDriftDb = false;
      bool hasNotesTable = false;
      try {
        final dbCheck = sqlite3.sqlite3.open(backupFile.path);
        try {
          final tRows = dbCheck
              .select("SELECT name FROM sqlite_master WHERE type='table';");
          final tSet =
              tRows.map((r) => r['name'].toString().toLowerCase()).toSet();
          hasNotesTable = tSet.contains('notes');
          isFullDriftDb = hasNotesTable && tSet.contains('verse_bookmarks');
        } finally {
          dbCheck.close();
        }
      } catch (_) {}

      if (isFullDriftDb) {
        await drift_db.AppDatabase.resetInstance();
        await _cleanWalAndShmFiles(docDir);
        await _safeCopyOrWriteFile(backupFile, targetDb);
        await _cleanWalAndShmFiles(docDir);
        await NoteDatabase().reload();
      } else if (hasNotesTable) {
        await _importNotesFromSqlite(backupFile);
        await NoteDatabase().reload();
      } else {
        await drift_db.AppDatabase.resetInstance();
        await _cleanWalAndShmFiles(docDir);
        await _safeCopyOrWriteFile(backupFile, targetDb);
        await _cleanWalAndShmFiles(docDir);
        await NoteDatabase().reload();
      }

      final notes = await drift_db.AppDatabase.instance.getAllNotes();
      final bookmarks = await drift_db.AppDatabase.instance.getAllBookmarks();
      final highlights = await drift_db.AppDatabase.instance.getAllHighlights();

      return RestoreSummary(
        notesCount: notes.length,
        bookmarksCount: bookmarks.length,
        highlightsCount: highlights.length,
        readingHistoryCount: 0,
        hiveBoxesRestored: 0,
      );
    }

    // Zip / .openbible restore
    final bytes = await backupFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    int hiveRestoredCount = 0;
    DateTime? backupDate;

    // Read manifest
    final manifestFile = archive.findFile('manifest.json');
    if (manifestFile != null) {
      try {
        final manifestStr = utf8.decode(manifestFile.content as List<int>);
        final manifest = jsonDecode(manifestStr) as Map<String, dynamic>;
        if (manifest['createdAt'] != null) {
          backupDate = DateTime.tryParse(manifest['createdAt'].toString());
        }
      } catch (_) {}
    }

    // Restore SQLite database
    final sqliteFile = archive.findFile('user_data.sqlite');
    if (sqliteFile != null) {
      final docDir = await getApplicationDocumentsDirectory();
      final targetDb = File(p.join(docDir.path, 'db.sqlite'));

      await drift_db.AppDatabase.resetInstance();
      await _cleanWalAndShmFiles(docDir);
      await targetDb.writeAsBytes(sqliteFile.content as List<int>);
      await _cleanWalAndShmFiles(docDir);
      await NoteDatabase().reload();
    }

    // Restore Hive boxes
    final hiveFile = archive.findFile('hive_data.json');
    if (hiveFile != null) {
      try {
        final hiveStr = utf8.decode(hiveFile.content as List<int>);
        final hiveData = jsonDecode(hiveStr) as Map<String, dynamic>;

        for (final entry in hiveData.entries) {
          final boxName = entry.key;
          final boxMap = entry.value as Map<String, dynamic>;
          final box = await Hive.openBox(boxName);
          for (final item in boxMap.entries) {
            await box.put(item.key, item.value);
          }
          hiveRestoredCount++;
        }
      } catch (e) {
        debugPrint('Error restoring Hive data: $e');
      }
    }

    int notesCount = 0;
    int bookmarksCount = 0;
    int highlightsCount = 0;
    int historyCount = 0;

    try {
      final db = drift_db.AppDatabase.instance;
      final notes = await db.getAllNotes();
      final bookmarks = await db.getAllBookmarks();
      final highlights = await db.getAllHighlights();
      final history = await db.getReadingHistory();
      notesCount = notes.length;
      bookmarksCount = bookmarks.length;
      highlightsCount = highlights.length;
      historyCount = history.length;
    } catch (_) {}

    return RestoreSummary(
      notesCount: notesCount,
      bookmarksCount: bookmarksCount,
      highlightsCount: highlightsCount,
      readingHistoryCount: historyCount,
      hiveBoxesRestored: hiveRestoredCount,
      backupDate: backupDate,
    );
  }

  /// Extracts an all-resources bundle into the app's Bible and resource folders.
  Future<int> importResourcesBundle(File bundleFile) async {
    final bytes = await bundleFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final bibleLoader = BibleLoader();
    final bibleDir = await bibleLoader.getBibleDirPublic();
    final resDir = await ResourceService.getResourceDir();

    int count = 0;

    for (final file in archive) {
      if (!file.isFile) continue;

      if (file.name.startsWith('bibles/')) {
        final fileName = p.basename(file.name);
        if (fileName.endsWith('.sqlite')) {
          final target = File(p.join(bibleDir.path, fileName));
          await target.writeAsBytes(file.content as List<int>);
          count++;
        }
      } else if (file.name.startsWith('resources/')) {
        final fileName = p.basename(file.name);
        if (fileName.endsWith('.sqlite')) {
          final target = File(p.join(resDir.path, fileName));
          await target.writeAsBytes(file.content as List<int>);
          DatabaseRegistryService().markInstalled(fileName);
          count++;
        }
      }
    }

    return count;
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  dynamic _sanitizeForJson(dynamic value) {
    if (value == null || value is num || value is bool || value is String) {
      return value;
    }
    if (value is DateTime) {
      return value.toIso8601String();
    }
    if (value is Map) {
      return value.map(
        (k, v) => MapEntry(k.toString(), _sanitizeForJson(v)),
      );
    }
    if (value is Iterable) {
      return value.map(_sanitizeForJson).toList();
    }
    return value.toString();
  }

  String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = (bytes > 0) ? (bytes.toString().length - 1) ~/ 3 : 0;
    if (i >= suffixes.length) i = suffixes.length - 1;
    final num = bytes / (1 << (i * 10));
    return '${num.toStringAsFixed(num < 10 && i > 0 ? 1 : 0)} ${suffixes[i]}';
  }
}
