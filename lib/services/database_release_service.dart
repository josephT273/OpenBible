import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:openbible/models/database_asset.dart';

class DatabaseReleaseService {
  static const _apiUrl =
      'https://api.github.com/repos/josephT273/open-bible-release/releases/latest';

  static const _allowedHosts = [
    'github.com',
    'objects.githubusercontent.com',
    'githubusercontent.com',
  ];

  static const _referenceDatabases = {
    'strongs.sqlite': "Strong\u2019s Concordance",
    'cross_references.sqlite': 'Cross References',
    'catena_commentaries.sqlite': 'Catena Commentaries',
    'ethiopian_orthodox_lectionary.sqlite': 'Ethiopian Orthodox Lectionary',
    'mekane_eyesus_lectionary.sqlite': 'Mekane Yesus Lectionary',
    'amh_references.sqlite': 'Amharic References',
  };

  static Map<String, String> get displayNames => _referenceDatabases;

  bool _isAllowedUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return _allowedHosts.any((host) => uri.host.contains(host));
    } catch (_) {
      return false;
    }
  }

  Future<List<DatabaseAsset>> fetchAvailableDatabases() async {
    final response = await http.Client().send(
      http.Request('GET', Uri.parse(_apiUrl))
        ..headers['Accept'] = 'application/vnd.github+json'
        ..headers['User-Agent'] = 'OpenBible/1.0',
    );

    if (response.statusCode == 403) {
      throw Exception(
        'GitHub API rate limit exceeded. Please try again later.',
      );
    }

    if (response.statusCode == 404) {
      throw Exception(
        'No releases found. Please check your internet connection.',
      );
    }

    if (response.statusCode != 200) {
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

      if (!_isAllowedUrl(url)) {
        throw Exception('Security: Rejected download from untrusted host: $url');
      }

      databases.add(
        DatabaseAsset(
          name: name,
          url: url,
          size: assetMap['size'] as int,
        ),
      );
    }

    if (databases.isEmpty) {
      throw Exception(
        'No reference databases found in the latest release.',
      );
    }

    return databases;
  }
}
