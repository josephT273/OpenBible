import 'dart:io';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../providers/bible_provider.dart';
import 'package:openbible/theme/colors.dart';
import 'package:openbible/theme/open_bible_theme.dart';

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
  }

  Future<void> downloadAndOpenBible(
    String dbName, {
    String? downloadUrl,
  }) async {
    final file = await _getLocalFile(dbName);
    if (!await file.exists()) {
      if (downloadUrl == null) {
        throw Exception(
          "Bible $dbName is not downloaded and no URL was provided.",
        );
      }
      final response = await http.get(Uri.parse(downloadUrl));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
      } else {
        throw Exception(
          "Failed to download database. Status Code: ${response.statusCode}",
        );
      }
    }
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
    if (await file.exists()) await file.delete();
  }

  void close() async {
    _db?.close();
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

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchManifest();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showToast(String message, {bool isError = false}) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 80,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? kDarkSurfaceVariant : kLightSurfaceVariant,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              message,
              style: TextStyle(
                color: isError
                    ? kLightError
                    : (isDark ? kDarkOnSurface : kLightOnSurface),
                fontSize: 14,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), entry.remove);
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
        await _checkDownloadedBibles();
      } else {
        throw Exception('Failed to load manifest: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        _showToast('Error loading Bibles: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => isLoadingManifest = false);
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
        await provider.loadVersions();
        _showToast('${bible.name} downloaded!');
      }
    } catch (e) {
      setState(() {
        downloadProgress.remove(bible.file);
      });
      if (mounted) {
        _showToast('Download failed: $e', isError: true);
      }
    }
  }

  Future<void> _deleteBible(BibleManifestItem bible) async {
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Bible'),
        content: Text('Are you sure you want to delete ${bible.name}?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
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
        _showToast('${bible.name} deleted');
      }
    } catch (e) {
      if (mounted) {
        _showToast('Failed to delete: $e', isError: true);
      }
    }
  }

  void _openBible(BibleManifestItem bible) {
    if (downloadStatus[bible.file] == true) {
      Provider.of<BibleProvider>(
        context,
        listen: false,
      ).changeBibleVersion(bible.file);
      Navigator.pop(context);
    } else {
      _showBibleDetails(bible);
    }
  }

  void _showBibleDetails(BibleManifestItem bible) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final surface = isDark ? kDarkSurface : kLightSurface;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark
        ? kDarkOnSurfaceVariant
        : kLightOnSurfaceVariant;

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        color: surface,
        padding: const EdgeInsets.all(16.0),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                bible.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: onSurface,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                bible.language,
                style: TextStyle(
                  fontSize: 16,
                  color: onSurfaceVariant,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: SingleChildScrollView(
                  child: Html(data: bible.description),
                ),
              ),
              const SizedBox(height: 16),
              CupertinoButton.filled(
                onPressed: () {
                  Navigator.pop(context);
                  _downloadBible(bible);
                },
                child: const Text("Download"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final primary = isDark ? kDarkPrimary : kLightPrimary;
    final onSurface = isDark ? kDarkOnSurface : kLightOnSurface;
    final onSurfaceVariant = isDark
        ? kDarkOnSurfaceVariant
        : kLightOnSurfaceVariant;
    final surfaceVariant = isDark ? kDarkSurfaceVariant : kLightSurfaceVariant;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: CupertinoTextField(
          controller: _searchController,
          placeholder: 'Search by name or language...',
          decoration: null,
          onChanged: _filterBibles,
          style: TextStyle(color: onSurface, decoration: TextDecoration.none),
        ),
      ),
      child: SafeArea(
        child: isLoadingManifest
            ? const Center(child: CupertinoActivityIndicator())
            : ListView.builder(
                itemCount: filteredBibles.length,
                itemBuilder: (context, index) {
                  final bible = filteredBibles[index];
                  final isDownloaded = downloadStatus[bible.file] ?? false;
                  final progress = downloadProgress[bible.file];
                  final isDownloading = progress != null;

                  return GestureDetector(
                    onTap: isDownloading ? null : () => _openBible(bible),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: CupertinoColors.separator,
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Leading avatar
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDownloaded
                                  ? CupertinoColors.systemGreen
                                  : surfaceVariant,
                            ),
                            child: Icon(
                              isDownloaded
                                  ? CupertinoIcons.book_fill
                                  : CupertinoIcons.globe,
                              color: isDownloaded
                                  ? CupertinoColors.white
                                  : onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bible.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isDownloaded
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: onSurface,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                Text(
                                  "${bible.language} • ${bible.description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')}",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: onSurfaceVariant,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                if (isDownloading) ...[
                                  const SizedBox(height: 8),
                                  // Custom linear progress indicator
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Container(
                                      height: 4,
                                      color: surfaceVariant,
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: progress,
                                        child: Container(color: primary),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${(progress * 100).toStringAsFixed(1)}% downloaded",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: onSurfaceVariant,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // Trailing action
                          if (isDownloading)
                            const CupertinoActivityIndicator()
                          else if (isDownloaded)
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: () => _deleteBible(bible),
                              child: const Icon(
                                CupertinoIcons.delete,
                                color: CupertinoColors.destructiveRed,
                                size: 22,
                              ),
                            )
                          else
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: () => _downloadBible(bible),
                              child: Icon(
                                CupertinoIcons.cloud_download,
                                color: primary,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
