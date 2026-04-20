import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../providers/bible_provider.dart';

// --- MODELS ---

class Book {
  final int id;
  final String name;
  final int totalChapter;

  Book({required this.id, required this.name, required this.totalChapter});

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      name: map['name'],
      totalChapter: map['total_chapter'],
    );
  }
}

class Verse {
  final int id;
  final int bookId;
  final int chapter;
  final int verse;
  final String text;
  final String? title;

  Verse({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.text,
    this.title,
  });

  factory Verse.fromMap(Map<String, dynamic> map) {
    return Verse(
      id: map['id'],
      bookId: map['book_id'],
      chapter: map['chapter'],
      verse: map['verse'],
      text: map['text'],
      title: map['title'],
    );
  }
}

class BibleManifestItem {
  final String id;
  final String name;
  final String language;
  final String file;
  final String description;
  final String url;

  BibleManifestItem({
    required this.id,
    required this.name,
    required this.language,
    required this.file,
    required this.description,
    required this.url,
  });

  factory BibleManifestItem.fromJson(Map<String, dynamic> json) {
    return BibleManifestItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      language: json['language'] ?? '',
      file: json['file'] ?? '',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
    );
  }
}

// --- DATABASE & REPOSITORY ---

class BibleRepository {
  sqlite3.Database? _db;

  Future<String> _getLocalPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _getLocalFile(String fileName) async {
    final path = await _getLocalPath();
    return File(p.join(path, fileName));
  }

  Future<bool> isBibleDownloaded(String dbName) async {
    final file = await _getLocalFile(dbName);
    return await file.exists();
  }

  // Download with progress callback using the direct URL
  Future<void> downloadBibleWithProgress(
    String dbName,
    String downloadUrl,
    Function(double) onProgress,
  ) async {
    final file = await _getLocalFile(dbName);

    if (await file.exists()) {
      onProgress(1.0); // Already downloaded
      return;
    }

    print("Downloading $dbName from $downloadUrl...");
    final request = http.Request('GET', Uri.parse(downloadUrl));
    final response = await http.Client().send(request);

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to download database. Status Code: ${response.statusCode}",
      );
    }

    final contentLength = response.contentLength ?? 0;
    int downloadedBytes = 0;

    final sink = file.openWrite();

    await for (final chunk in response.stream) {
      sink.add(chunk);
      downloadedBytes += chunk.length;
      if (contentLength > 0) {
        onProgress(downloadedBytes / contentLength);
      }
    }

    await sink.flush();
    await sink.close();
    print("Download complete: $dbName");
  }

  Future<void> downloadAndOpenBible(
    String dbName, {
    String? downloadUrl,
  }) async {
    final file = await _getLocalFile(dbName);

    // Check if the database already exists
    if (!await file.exists()) {
      if (downloadUrl == null) {
        throw Exception(
          "Bible $dbName is not downloaded and no URL was provided to fetch it.",
        );
      }
      print("Downloading $dbName from $downloadUrl...");
      final response = await http.get(Uri.parse(downloadUrl));

      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
        print("Download complete.");
      } else {
        throw Exception(
          "Failed to download database. Status Code: ${response.statusCode}",
        );
      }
    } else {
      print("Database $dbName already exists locally.");
    }

    // Open the SQLite database
    _db = sqlite3.sqlite3.open(file.path);
  }

  Future<List<Book>> getBooks() async {
    if (_db == null) throw Exception("Database not opened");
    final sqlite3.ResultSet results = _db!.select(
      'SELECT * FROM books ORDER BY id ASC',
    );
    return results.map((row) => Book.fromMap(row)).toList();
  }

  Future<List<Verse>> getVerses(int bookId, int chapter) async {
    if (_db == null) throw Exception("Database not opened");
    final sqlite3.ResultSet results = _db!.select(
      'SELECT * FROM verses WHERE book_id = ? AND chapter = ? ORDER BY verse ASC',
      [bookId, chapter],
    );
    return results.map((row) => Verse.fromMap(row)).toList();
  }

  Future<void> deleteBible(String dbName) async {
    final file = await _getLocalFile(dbName);
    if (await file.exists()) {
      await file.delete();
    }
  }

  void close() async {
    _db?.dispose();
  }
}

// --- BIBLE MANAGER SCREEN ---

class BibleManagerScreen extends StatefulWidget {
  const BibleManagerScreen({super.key});

  @override
  State<BibleManagerScreen> createState() => _BibleManagerScreenState();
}

class _BibleManagerScreenState extends State<BibleManagerScreen> {
  final BibleRepository _repository = BibleRepository();
  final String manifestUrl =
      "https://raw.githubusercontent.com/josephT273/open-bible-data/refs/heads/main/manifest.json";

  List<BibleManifestItem> allBibles = [];
  List<BibleManifestItem> filteredBibles = [];

  Map<String, bool> downloadStatus = {};
  Map<String, double> downloadProgress = {};

  bool isLoadingManifest = true;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _fetchManifest();
  }

  Future<void> _fetchManifest() async {
    setState(() => isLoadingManifest = true);
    try {
      final response = await http.get(Uri.parse(manifestUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> jsonList = jsonData['versions'];

        allBibles = jsonList
            .map((json) => BibleManifestItem.fromJson(json))
            .toList();
        filteredBibles = allBibles;

        await _checkDownloadedBibles(); // Note: Un-commented this so it checks status
      } else {
        throw Exception('Failed to load manifest: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching manifest: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading Bibles: $e')));
      }
    } finally {
      setState(() => isLoadingManifest = false);
    }
  }

  void _sortBibles() {
    filteredBibles.sort((a, b) {
      bool aDownloaded = downloadStatus[a.file] ?? false;
      bool bDownloaded = downloadStatus[b.file] ?? false;
      if (aDownloaded && !bDownloaded) return -1;
      if (!aDownloaded && bDownloaded) return 1;
      return a.name.compareTo(b.name);
    });
  }

  Future<void> _checkDownloadedBibles() async {
    for (var bible in allBibles) {
      bool isDownloaded = await _repository.isBibleDownloaded(bible.file);
      downloadStatus[bible.file] = isDownloaded;
    }
    _sortBibles();
    if (mounted) setState(() {});
  }

  void _filterBibles(String query) {
    setState(() {
      searchQuery = query;
      filteredBibles = allBibles.where((bible) {
        return bible.name.toLowerCase().contains(query.toLowerCase()) ||
            bible.language.toLowerCase().contains(query.toLowerCase());
      }).toList();
      _sortBibles();
    });
  }

  Future<void> _downloadBible(BibleManifestItem bible) async {
    setState(() {
      downloadProgress[bible.file] = 0.01;
    });

    try {
      await _repository.downloadBibleWithProgress(bible.file, bible.url, (
        progress,
      ) {
        setState(() {
          downloadProgress[bible.file] = progress;
        });
      });

      setState(() {
        downloadProgress.remove(bible.file);
        downloadStatus[bible.file] = true;
        _sortBibles();
      });

      if (mounted) {
        final provider = Provider.of<BibleProvider>(context, listen: false);
        // Reload versions to update the list of downloaded bibles
        await provider.loadVersions();

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${bible.name} downloaded!')));
      }
    } catch (e) {
      setState(() {
        downloadProgress.remove(bible.file);
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Download failed: $e')));
      }
    }
  }

  Future<void> _deleteBible(BibleManifestItem bible) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bible'),
        content: Text('Are you sure you want to delete ${bible.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _repository.deleteBible(bible.file);
      setState(() {
        downloadStatus[bible.file] = false;
        _sortBibles();
      });
      if (mounted) {
        final provider = Provider.of<BibleProvider>(context, listen: false);
        await provider.loadVersions();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${bible.name} deleted')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
      }
    }
  }

  void _openBible(BibleManifestItem bible) {
    if (downloadStatus[bible.file] == true) {
      // Set as active bible in BibleProvider
      Provider.of<BibleProvider>(
        context,
        listen: false,
      ).changeBibleVersion(bible.file);
      Navigator.pop(context); // Go back
    } else {
      _showBibleDetails(bible);
    }
  }

  void _showBibleDetails(BibleManifestItem bible) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(bible.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                bible.language,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Html(data: bible.description),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _downloadBible(bible);
                },
                child: const Text("Download"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or language...',
              ),
              onChanged: _filterBibles,
            ),
          ),
        ),
      ),
      body: isLoadingManifest
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: filteredBibles.length,
              itemBuilder: (context, index) {
                final bible = filteredBibles[index];
                final isDownloaded = downloadStatus[bible.file] ?? false;
                final progress = downloadProgress[bible.file];
                final isDownloading = progress != null;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isDownloaded
                        ? Colors.green
                        : Colors.grey[300],
                    child: Icon(
                      isDownloaded ? Icons.menu_book : Icons.language,
                      color: isDownloaded ? Colors.white : Colors.black54,
                    ),
                  ),
                  title: Text(
                    bible.name,
                    style: TextStyle(
                      fontWeight: isDownloaded
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${bible.language} • ${bible.description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')}",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isDownloading) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: progress),
                        const SizedBox(height: 4),
                        Text(
                          "${(progress * 100).toStringAsFixed(1)}% downloaded",
                        ),
                      ],
                    ],
                  ),
                  trailing: isDownloading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : isDownloaded
                      ? IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteBible(bible),
                        )
                      : IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () => _downloadBible(bible),
                        ),
                  onTap: isDownloading ? null : () => _openBible(bible),
                );
              },
            ),
    );
  }
}
