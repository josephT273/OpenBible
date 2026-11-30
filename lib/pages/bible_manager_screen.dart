import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:openbible/services/settings_service.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/services/data_transfer_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/app_bottom_sheet.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';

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
  final int size;
  final String? sha256;

  BibleManifestItem({
    required this.id,
    required this.name,
    required this.language,
    required this.file,
    required this.description,
    required this.url,
    this.size = 0,
    this.sha256,
  });

  factory BibleManifestItem.fromJson(Map<String, dynamic> json) {
    final rawSize = json['size'];
    final parsedSize = rawSize is int
        ? rawSize
        : (rawSize != null ? int.tryParse(rawSize.toString()) ?? 0 : 0);
    return BibleManifestItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      language: json['language'] ?? '',
      file: json['file'] ?? '',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      size: parsedSize,
      sha256: json['sha256']?.toString(),
    );
  }
}

class BibleManagerScreen extends StatefulWidget {
  final bool embedded;
  const BibleManagerScreen({super.key, this.embedded = false});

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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _fetchManifest() async {
    setState(() => isLoadingManifest = true);
    bool networkOk = false;
    try {
      final response = await http.get(Uri.parse(manifestUrl));
      if (response.statusCode == 200) {
        networkOk = true;
        _usingCachedData = false;
        await SettingsService.instance.put('bible_manifest', response.body);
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
        final cached = SettingsService.instance.getString('bible_manifest');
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
      await loader.downloadBibleWithProgress(
        bible.file,
        bible.url,
        (p) {
          if (mounted) setState(() => downloadProgress[bible.file] = p);
        },
        expectedSize: bible.size,
        expectedSha256: bible.sha256,
      );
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
    final confirm = await AppDialog.show<bool>(
      context,
      title: const Text('Delete Bible'),
      content: Text('Are you sure you want to delete ${bible.name}?'),
      actions: [
        AppDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        AppDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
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

  Future<void> _shareBible(BibleManifestItem bible) async {
    try {
      final dir = await loader.getBibleDirPublic();
      final file = File('${dir.path}/${bible.file}');
      if (await file.exists()) {
        await DataTransferService().shareFile(file, title: bible.name);
      } else {
        _showToast('Bible file not found on disk', isError: true);
      }
    } catch (e) {
      if (mounted) _showToast('Failed to share: $e', isError: true);
    }
  }

  Future<void> _importBible() async {
    try {
      final file = await DataTransferService().pickFileToImport();
      if (file == null || !mounted) return;
      final detection = await DataTransferService().inspectFile(file);
      final msg = await DataTransferService().executeImport(file, detection);
      await _checkDownloadedBibles();
      if (mounted) {
        await Provider.of<BibleProvider>(context, listen: false).loadVersions();
        _showToast(msg);
      }
    } catch (e) {
      if (mounted) _showToast('Import failed: $e', isError: true);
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
    final secondaryLabel = Provider.of<AppThemeProvider>(context, listen: false).colors.textSecondary;

    AppBottomSheet.show(
      context,
      title: bible.name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              bible.language,
              style: TextStyle(
                fontSize: 16,
                color: secondaryLabel,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Html(data: bible.description),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                _downloadBible(bible);
              },
              child: const Text("Download"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectivityBanner() {
    if (_isOnline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        color: Colors.green.withValues(alpha: 0.15),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Connected',
              style: TextStyle(
                fontSize: 13,
                color: Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: Colors.red.withValues(alpha: 0.15),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _usingCachedData ? 'Offline — showing cached data' : 'Connect to internet',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fillColor = context.appThemeColors.surface;

    final searchField = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: _filterBibles,
        decoration: InputDecoration(
          hintText: 'Search by name or language...',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    _filterBibles('');
                  },
                )
              : null,
          filled: true,
          fillColor: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withValues(alpha: 0.5),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        style: TextStyle(color: label, fontSize: 15),
      ),
    );

    final content = Column(
      children: [
        if (widget.embedded) searchField,
        _buildConnectivityBanner(),
            if (kIsWeb)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: Colors.amber.withValues(alpha: 0.15),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Bible downloads are only available on the native app.',
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryLabel,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: isLoadingManifest
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: filteredBibles.length,
                      itemBuilder: (context, index) {
                        final bible = filteredBibles[index];
                        final isDownloaded =
                            downloadStatus[bible.file] ?? false;
                        final progress = downloadProgress[bible.file];
                        final isDownloading = progress != null;

                        return InkWell(
                          onTap: isDownloading ? null : () => _openBible(bible),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: context.appThemeColors.divider,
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
                                        ? Colors.green
                                        : fillColor,
                                  ),
                                  child: Icon(
                                    isDownloaded
                                        ? Icons.book_rounded
                                        : Icons.language_rounded,
                                    color: isDownloaded
                                        ? Colors.white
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
                                          child: LinearProgressIndicator(
                                            value: progress,
                                            backgroundColor: fillColor,
                                            valueColor: AlwaysStoppedAnimation<Color>(primary),
                                            minHeight: 4,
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
                                    const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  else if (isDownloaded)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Share with friends',
                                          onPressed: () => _shareBible(bible),
                                          icon: Icon(
                                            Icons.share_outlined,
                                            color: primary,
                                            size: 20,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete Bible',
                                          onPressed: () => _deleteBible(bible),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    IconButton(
                                      onPressed: () => _downloadBible(bible),
                                      icon: Icon(
                                        Icons.cloud_download_outlined,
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
        );

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      appBar: AppTopBar(
        title: TextField(
          controller: _searchController,
          onChanged: _filterBibles,
          decoration: const InputDecoration(
            hintText: 'Search by name or language...',
            border: InputBorder.none,
          ),
          style: TextStyle(color: label, fontSize: 16),
        ),
        actions: [
          if (!kIsWeb)
            IconButton(
              icon: const Icon(Icons.file_upload_outlined),
              tooltip: 'Import Bible (.sqlite)',
              onPressed: _importBible,
            ),
        ],
      ),
      body: SafeArea(
        child: content,
      ),
    );
  }
}
