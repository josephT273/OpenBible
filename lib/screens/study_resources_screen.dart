import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:openbible/models/database_asset.dart';
import 'package:openbible/services/database_download_service.dart';
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/database_release_service.dart';
import 'package:openbible/services/database_verification_service.dart';
import 'package:openbible/services/resource_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/glass_dialog.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';
import 'package:path/path.dart' as p;

class StudyResourcesScreen extends StatefulWidget {
  const StudyResourcesScreen({super.key});

  @override
  State<StudyResourcesScreen> createState() => _StudyResourcesScreenState();
}

class _StudyResourcesScreenState extends State<StudyResourcesScreen> {
  final _releaseService = DatabaseReleaseService();
  final _downloadService = DatabaseDownloadService();
  final _verificationService = DatabaseVerificationService();
  final _registry = DatabaseRegistryService();

  bool _isLoading = true;
  String? _error;
  List<DatabaseAsset> _available = [];
  Map<String, bool> _installed = {};
  final Map<String, double> _progress = {};
  final Set<String> _downloading = {};

  @override
  void initState() {
    super.initState();
    _fetchResources();
  }

  Future<String> _getResourceDir() async {
    final dir = await ResourceService.getResourceDir();
    return dir.path;
  }

  Future<void> _fetchResources() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final databases = await _releaseService.fetchAvailableDatabases();
      final resourceDir = await _getResourceDir();
      _installed = {};
      for (final db in databases) {
        final fileExists = await File(p.join(resourceDir, db.name)).exists();
        final registered = _registry.isInstalled(db.name);
        if (registered && !fileExists) {
          _registry.markRemoved(db.name);
          _installed[db.name] = false;
        } else {
          _installed[db.name] = registered && fileExists;
        }
      }

      if (mounted) {
        setState(() {
          _available = databases;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _download(DatabaseAsset asset) async {
    if (_downloading.contains(asset.name)) return;

    setState(() {
      _downloading.add(asset.name);
      _progress[asset.name] = 0.0;
    });

    final dir = await _getResourceDir();

    await _downloadService.download(
      asset: asset,
      destDir: dir,
      onProgress: (p) {
        if (!mounted) return;
        setState(() => _progress[asset.name] = p.fraction);
      },
      onComplete: (error) async {
        if (error != null) {
          if (mounted) {
            setState(() {
              _downloading.remove(asset.name);
              _progress.remove(asset.name);
            });
            _showError('Failed to download ${_displayName(asset.name)}: $error');
          }
          return;
        }

        if (!mounted) return;

        setState(() => _progress[asset.name] = 1.0);

        final filePath = p.join(dir, asset.name);
        final partPath = p.join(dir, '${asset.name}.part');
        final partFile = File(partPath);
        if (await partFile.exists()) {
          await partFile.rename(filePath);
        }

        final valid = await _verificationService.verifyAll(
          name: asset.name,
          path: filePath,
          expectedSize: asset.size,
        );

        if (!mounted) return;

        if (valid) {
          _registry.markInstalled(asset.name);
          setState(() {
            _installed[asset.name] = true;
            _downloading.remove(asset.name);
            _progress.remove(asset.name);
          });
          _showToast('${_displayName(asset.name)} installed');
        } else {
          final f = File(filePath);
          if (await f.exists()) await f.delete();
          setState(() {
            _downloading.remove(asset.name);
            _progress.remove(asset.name);
          });
          _showError('Verification failed for ${_displayName(asset.name)}');
        }
      },
    );
  }

  Future<void> _delete(DatabaseAsset asset) async {
    final confirm = await GlassDialog.show<bool>(
      context,
      title: Text('Delete ${_displayName(asset.name)}'),
      content: const Text(
        'Are you sure you want to delete this study resource?',
      ),
      actions: [
        GlassDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        GlassDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    );

    if (confirm != true) return;

    final dir = await _getResourceDir();
    final file = File(p.join(dir, asset.name));
    if (await file.exists()) await file.delete();

    _registry.markRemoved(asset.name);

    if (mounted) {
      setState(() => _installed[asset.name] = false);
      _showToast('${_displayName(asset.name)} deleted');
    }
  }

  String _displayName(String name) {
    return DatabaseReleaseService.displayNames[name] ?? name;
  }

  void _showToast(String message) {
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
              color: context.appThemeColors.surface,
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
                color: context.appThemeColors.textPrimary,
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

  void _showError(String message) {
    if (!mounted) return;
    GlassDialog.show(
      context,
      title: const Text('Error'),
      content: Text(message),
      actions: [
        GlassDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fillColor = context.appThemeColors.surface;

    return CupertinoPageScaffold(
      navigationBar: GlassNavigationBar(
        middle: const Text('Study Resources'),
      ),
      child: SafeArea(
        child: _isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.exclamationmark_circle,
                            color: CupertinoColors.destructiveRed,
                            size: 48,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: secondaryLabel,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          CupertinoButton.filled(
                            onPressed: _fetchResources,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _available.length,
                    itemBuilder: (context, index) {
                      final asset = _available[index];
                      final installed = _installed[asset.name] ?? false;
                      final downloading = _downloading.contains(asset.name);
                      final progress = _progress[asset.name];

                      return Container(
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
                                color: installed
                                    ? CupertinoColors.systemGreen
                                    : fillColor,
                              ),
                              child: Icon(
                                installed
                                    ? CupertinoIcons.book_fill
                                    : CupertinoIcons.cloud_download,
                                color: installed
                                    ? CupertinoColors.white
                                    : secondaryLabel,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _displayName(asset.name),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: installed
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: label,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                  Text(
                                    '${(asset.size / 1048576).toStringAsFixed(1)} MB',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: secondaryLabel,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                  if (downloading && progress != null) ...[
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Container(
                                        height: 4,
                                        color: fillColor,
                                        child: FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: progress.clamp(0.0, 1.0),
                                          child: Container(color: primary),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${(progress * 100).toStringAsFixed(1)}%',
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
                            if (downloading)
                              const CupertinoActivityIndicator()
                            else if (installed)
                              CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: () => _delete(asset),
                                child: const Icon(
                                  CupertinoIcons.delete,
                                  color: CupertinoColors.destructiveRed,
                                  size: 22,
                                ),
                              )
                            else
                              CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: () => _download(asset),
                                child: Icon(
                                  CupertinoIcons.cloud_download,
                                  color: primary,
                                  size: 22,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
