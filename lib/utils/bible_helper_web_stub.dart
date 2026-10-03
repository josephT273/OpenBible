import 'package:openbible/utils/bible_versions.dart';

Future<List<BibleVersion>> loadBibleVersions() async => [];

Future<List<Map<String, dynamic>>> searchBible(
  String query,
  String versionId, {
  String? bookName,
  Set<int>? bookIds,
}) async => [];

Future<Map<String, int>> countBibleWordOccurrences(
  List<String> words,
  String versionId, {
  String? fullQuery,
  String? bookName,
  Set<int>? bookIds,
}) async => {};
