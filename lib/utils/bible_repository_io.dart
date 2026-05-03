import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:openbible/utils/sqlite_wrapper.dart' as sqlite3;
import 'package:openbible/utils/bible_models.dart';
import 'package:path_provider/path_provider.dart';

class BibleRepository {
  sqlite3.Database? _db;

  Future<Directory> _getBibleDir() async {
    if (Platform.isAndroid || Platform.isIOS) {
      // Use app documents directory for mobile
      final docDir = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docDir.path, 'bible'));
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    }
    // Use .openbible for desktop
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '.';
    final dir = Directory(p.join(home, '.openbible'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _getLocalFile(String fileName) async {
    final dir = await _getBibleDir();
    return File(p.join(dir.path, fileName));
  }

  Future<bool> isBibleDownloaded(String dbName) async {
    final file = await _getLocalFile(dbName);
    return file.exists();
  }

  Future<void> downloadBibleWithProgress(
    String dbName,
    String downloadUrl,
    Function(double) onProgress,
  ) async {
    final file = await _getLocalFile(dbName);
    if (await file.exists()) {
      onProgress(1.0);
      return;
    }

    final request = http.Request('GET', Uri.parse(downloadUrl));
    final response = await http.Client().send(request);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to download database. Status Code: ${response.statusCode}',
      );
    }

    final contentLength = response.contentLength ?? 0;
    int downloadedBytes = 0;
    final sink = file.openWrite();

    await for (final chunk in response.stream) {
      sink.add(chunk);
      downloadedBytes += chunk.length;
      if (contentLength > 0) onProgress(downloadedBytes / contentLength);
    }

    await sink.flush();
    await sink.close();
  }

  Future<void> downloadAndOpenBible(
    String dbName, {
    String? downloadUrl,
  }) async {
    final file = await _getLocalFile(dbName);
    if (!await file.exists()) {
      if (downloadUrl == null) {
        throw Exception(
          'Bible $dbName is not downloaded and no URL was provided.',
        );
      }
      final response = await http.get(Uri.parse(downloadUrl));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
      } else {
        throw Exception(
          'Failed to download database. Status Code: ${response.statusCode}',
        );
      }
    }
    _db = sqlite3.sqlite3.open(file.path);
  }

  Future<void> openBible(String dbName) async {
    final file = await _getLocalFile(dbName);
    if (!await file.exists()) {
      throw Exception('Bible $dbName is not downloaded.');
    }
    _db = sqlite3.sqlite3.open(file.path);
  }

  Future<List<Book>> getBooks() async {
    if (_db == null) throw Exception('Database not opened');
    final results = _db!.select('SELECT * FROM books ORDER BY id ASC');
    return results.map((row) => Book.fromMap(row)).toList();
  }

  Future<List<Verse>> getVerses(int bookId, int chapter) async {
    if (_db == null) throw Exception('Database not opened');
    final results = _db!.select(
      'SELECT * FROM verses WHERE book_id = ? AND chapter = ? ORDER BY verse ASC',
      [bookId, chapter],
    );
    return results.map((row) => Verse.fromMap(row)).toList();
  }

  Future<void> deleteBible(String dbName) async {
    final file = await _getLocalFile(dbName);
    if (await file.exists()) await file.delete();
  }

  void close() {
    _db?.close();
  }
}
