import 'package:openbible/utils/bible_models.dart';

class BibleRepository {
  Future<bool> isBibleDownloaded(String dbName) async => false;

  Future<void> downloadBibleWithProgress(
    String dbName,
    String downloadUrl,
    Function(double) onProgress,
  ) async {
    throw UnsupportedError('Bible download is not supported on web.');
  }

  Future<void> downloadAndOpenBible(
    String dbName, {
    String? downloadUrl,
  }) async {
    throw UnsupportedError('Bible download is not supported on web.');
  }

  Future<List<Book>> getBooks() async => [];

  Future<List<Verse>> getVerses(int bookId, int chapter) async => [];

  Future<void> deleteBible(String dbName) async {
    throw UnsupportedError('Bible delete is not supported on web.');
  }

  void close() {}
}
