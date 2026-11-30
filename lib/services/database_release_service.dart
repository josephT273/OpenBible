import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:openbible/models/database_asset.dart';
import 'package:openbible/services/download_security.dart';

class DatabaseReleaseService {
  static const _apiUrl =
      'https://api.github.com/repos/josephT273/open-bible-release/releases/latest';

  static const _referenceDatabases = {
    'strongs.sqlite': "Strong\u2019s Concordance",
    'cross_references.sqlite': 'Cross References',
    'catena_commentaries.sqlite': 'Catena Commentaries',
    'ethiopian_orthodox_lectionary.sqlite': 'Ethiopian Orthodox Lectionary',
    'mekane_eyesus_lectionary.sqlite': 'Mekane Yesus Lectionary',
    'amh_references.sqlite': 'Amharic References',
  };

  static Map<String, String> get displayNames => _referenceDatabases;

  bool isAllowedUrl(String url) => DownloadSecurity.isAllowedUrl(url);

  Future<List<DatabaseAsset>> fetchAvailableDatabases({
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;

    try {
      final response = await DownloadSecurity.sendWithValidatedRedirects(
        client: httpClient,
        initialUri: Uri.parse(_apiUrl),
        headers: const {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'OpenBible/1.0',
        },
      );

      if (response.statusCode == 403) {
        await response.stream.drain<void>();
        throw Exception(
          'GitHub API rate limit exceeded. Please try again later.',
        );
      }

      if (response.statusCode == 404) {
        await response.stream.drain<void>();
        throw Exception(
          'No releases found. Please check your internet connection.',
        );
      }

      if (response.statusCode != 200) {
        await response.stream.drain<void>();
        throw Exception(
          'Failed to fetch release (HTTP ${response.statusCode}).',
        );
      }

      final body = await response.stream.bytesToString();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final assets = data['assets'] as List<dynamic>;

      final databases = <DatabaseAsset>[];

      for (final asset in assets) {
        final assetMap = asset as Map<String, dynamic>;
        final name = assetMap['name'] as String;

        if (!_referenceDatabases.containsKey(name)) continue;

        final url = assetMap['browser_download_url'] as String;

        if (!isAllowedUrl(url)) {
          throw SecurityException(
            'Rejected download from untrusted host: $url',
          );
        }

        databases.add(
          DatabaseAsset(
            name: name,
            url: url,
            size: assetMap['size'] as int,
            sha256: DatabaseAsset.parseSha256(
              assetMap['sha256'] ?? assetMap['digest'],
            ),
          ),
        );
      }

      if (databases.isEmpty) {
        throw Exception('No reference databases found in the latest release.');
      }

      return databases;
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }
}
