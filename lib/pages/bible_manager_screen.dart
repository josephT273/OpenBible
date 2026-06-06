import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:openbible/providers/bible_provider.dart';

export 'package:openbible/utils/bible_models.dart';

import 'package:openbible/utils/bible_loader.dart';

// --- MANIFEST MODEL ---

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

class BibleManagerScreen extends StatefulWidget {
  const BibleManagerScreen({super.key});

  @override
  State<BibleManagerScreen> createState() => _BibleManagerScreenState();
}

class _BibleManagerScreenState extends State<BibleManagerScreen> {
  final loader = BibleLoader();
  final String manifestUrl =
      "https://raw.githubusercontent.com/josephT273/open-bible-data/refs/heads/main/manifest.json";

  List<BibleManifestItem> allBibles = [];
  List<BibleManifestItem> filteredBibles = [];

  Map<String, bool> downloadStatus = {};
  Map<String, double> downloadProgress = {};

  bool isLoadingManifest = true;
  bool _isOnline = true;
  bool _usingCachedData = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _fetchManifest();
  }

  Future<void> _checkConnectivity() async {
    try {
      final result = await http
          .get(Uri.parse(manifestUrl))
          .timeout(const Duration(seconds: 5));
      if (mounted) setState(() => _isOnline = result.statusCode == 200);
    } catch (_) {
      if (mounted) setState(() => _isOnline = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showToast(String message, {bool isError = false}) {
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
              color: CupertinoColors.secondarySystemGroupedBackground
                  .resolveFrom(context),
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
                    ? CupertinoColors.destructiveRed
                    : CupertinoColors.label.resolveFrom(context),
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
    bool networkOk = false;
    try {
      final response = await http.get(Uri.parse(manifestUrl));
      if (response.statusCode == 200) {
        networkOk = true;
        _usingCachedData = false;
        final box = await Hive.openBox('bible_manifest');
        await box.put('manifest', response.body);
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> jsonList = jsonData['versions'];
        allBibles = jsonList
            .map((json) => BibleManifestItem.fromJson(json))
            .toList();
        filteredBibles = allBibles;
        await _checkDownloadedBibles();
      }
    } catch (_) {}

    if (!networkOk) {
      try {
        final box = await Hive.openBox('bible_manifest');
        final cached = box.get('manifest') as String?;
        if (cached != null && cached.isNotEmpty) {
          _usingCachedData = true;
          final Map<String, dynamic> jsonData = jsonDecode(cached);
          final List<dynamic> jsonList = jsonData['versions'];
          allBibles = jsonList
              .map((json) => BibleManifestItem.fromJson(json))
              .toList();
          filteredBibles = allBibles;
          await _checkDownloadedBibles();
        } else {
          throw Exception('No cached manifest');
        }
      } catch (e) {
        if (mounted) {
          _showToast(
            'Error loading Bibles: Check your internet connection',
            isError: true,
          );
        }
      }
    }

    if (mounted) setState(() => isLoadingManifest = false);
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
      downloadStatus[bible.file] = await loader.isBibleDownloaded(bible.file);
    }
    _sortBibles();
    if (mounted) setState(() {});
  }

  void _filterBibles(String query) {
    setState(() {
      filteredBibles = allBibles.where((bible) {
        return bible.name.toLowerCase().contains(query.toLowerCase()) ||
            bible.language.toLowerCase().contains(query.toLowerCase());
      }).toList();
      _sortBibles();
    });
  }

  Future<void> _downloadBible(BibleManifestItem bible) async {
    if (!_isOnline) {
      if (mounted) _showToast('No internet connection', isError: true);
      return;
    }
    setState(() => downloadProgress[bible.file] = 0.01);
    try {
      await loader.downloadBibleWithProgress(bible.file, bible.url, (p) {
        setState(() => downloadProgress[bible.file] = p);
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
      setState(() => downloadProgress.remove(bible.file));
      if (mounted) _showToast('Download failed: $e', isError: true);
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
      await loader.deleteBible(bible.file);
      setState(() {
        downloadStatus[bible.file] = false;
        _sortBibles();
      });
      if (mounted) {
        await Provider.of<BibleProvider>(context, listen: false).loadVersions();
        _showToast('${bible.name} deleted');
      }
    } catch (e) {
      if (mounted) _showToast('Failed to delete: $e', isError: true);
    }
  }

  void _openBible(BibleManifestItem bible) {
    if (downloadStatus[bible.file] == true) {
      Provider.of<BibleProvider>(
        context,
        listen: false,
      ).changeBibleVersion(bible.file);
      Navigator.pop(context);
    } else if (!kIsWeb) {
      _showBibleDetails(bible);
    }
  }

  void _showBibleDetails(BibleManifestItem bible) {
    final surface = CupertinoTheme.of(context).scaffoldBackgroundColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);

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
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                bible.language,
                style: TextStyle(
                  fontSize: 16,
                  color: secondaryLabel,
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

  Widget _buildConnectivityBanner() {
    if (_isOnline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        color: CupertinoColors.systemGreen.withValues(alpha: 0.15),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: CupertinoColors.systemGreen,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Connected',
              style: TextStyle(
                fontSize: 13,
                color: CupertinoColors.systemGreen,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: CupertinoColors.systemRed.withValues(alpha: 0.15),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: CupertinoColors.systemRed,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _usingCachedData ? 'Offline — showing cached data' : 'Connect to internet',
              style: TextStyle(
                fontSize: 13,
                color: CupertinoColors.systemRed,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final secondaryLabel = CupertinoColors.secondaryLabel.resolveFrom(context);
    final fillColor = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: CupertinoTextField(
          controller: _searchController,
          placeholder: 'Search by name or language...',
          decoration: null,
          onChanged: _filterBibles,
          style: TextStyle(color: label, decoration: TextDecoration.none),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildConnectivityBanner(),
            if (kIsWeb)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: CupertinoColors.systemYellow.withValues(alpha: 0.15),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.info_circle,
                      size: 16,
                      color: CupertinoColors.systemOrange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Bible downloads are only available on the native app.',
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryLabel,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: isLoadingManifest
                  ? const Center(child: CupertinoActivityIndicator())
                  : ListView.builder(
                      itemCount: filteredBibles.length,
                      itemBuilder: (context, index) {
                        final bible = filteredBibles[index];
                        final isDownloaded =
                            downloadStatus[bible.file] ?? false;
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
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isDownloaded
                                        ? CupertinoColors.systemGreen
                                        : fillColor,
                                  ),
                                  child: Icon(
                                    isDownloaded
                                        ? CupertinoIcons.book_fill
                                        : CupertinoIcons.globe,
                                    color: isDownloaded
                                        ? CupertinoColors.white
                                        : secondaryLabel,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        bible.name,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: isDownloaded
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: label,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      Text(
                                        "${bible.language} • ${bible.description.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')}",
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: secondaryLabel,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      if (!kIsWeb && isDownloading) ...[
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          child: Container(
                                            height: 4,
                                            color: fillColor,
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
                                            color: secondaryLabel,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                // Trailing action — hidden on web
                                if (!kIsWeb)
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
          ],
        ),
      ),
    );
  }
}
