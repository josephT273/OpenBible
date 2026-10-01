import 'dart:io';
import 'package:flutter/material.dart';
import 'package:openbible/models/database_asset.dart';
import 'package:openbible/services/database_download_service.dart';
import 'package:openbible/services/database_registry_service.dart';
import 'package:openbible/services/database_release_service.dart';
import 'package:openbible/services/database_verification_service.dart';
import 'package:openbible/services/data_transfer_service.dart';
import 'package:openbible/services/resource_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:path/path.dart' as p;

class StudyResourcesScreen extends StatefulWidget {
  final bool embedded;
  const StudyResourcesScreen({super.key, this.embedded = false});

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
    final confirm = await AppDialog.show<bool>(
      context,
      title: Text('Delete ${_displayName(asset.name)}'),
      content: const Text(
        'Are you sure you want to delete this study resource?',
      ),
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

    final dir = await _getResourceDir();
    final file = File(p.join(dir, asset.name));
    if (await file.exists()) await file.delete();

    _registry.markRemoved(asset.name);

    if (mounted) {
      setState(() => _installed[asset.name] = false);
      _showToast('${_displayName(asset.name)} deleted');
    }
  }

  Future<void> _shareResource(DatabaseAsset asset) async {
    final dir = await _getResourceDir();
    final file = File(p.join(dir, asset.name));
    if (await file.exists()) {
      await DataTransferService().shareFile(
        file,
        title: _displayName(asset.name),
      );
    } else {
      _showError('Resource file not found on disk.');
    }
  }

  Future<void> _importResource() async {
    try {
      final file = await DataTransferService().pickFileToImport();
      if (file == null || !mounted) return;
      final detection = await DataTransferService().inspectFile(file);
      final msg = await DataTransferService().executeImport(file, detection);
      await _fetchResources();
      _showToast(msg);
    } catch (e) {
      _showError('Import failed: $e');
    }
  }

  String _displayName(String name) {
    return DatabaseReleaseService.displayNames[name] ?? name;
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    AppDialog.show(
      context,
      title: const Text('Error'),
      content: Text(message),
      actions: [
        AppDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final label = context.appThemeColors.textPrimary;
    final secondaryLabel = context.appThemeColors.textSecondary;
    final fillColor = context.appThemeColors.surface;

    final content = SafeArea(
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: Theme.of(context).colorScheme.error,
                            size: 48,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: secondaryLabel,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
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
                              color: context.appThemeColors.divider.withValues(alpha: 0.3),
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
                                    ? Colors.green
                                    : fillColor,
                              ),
                              child: Icon(
                                installed
                                    ? Icons.menu_book_rounded
                                    : Icons.cloud_download_outlined,
                                color: installed
                                    ? Colors.white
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
                                    ),
                                  ),
                                  Text(
                                    '${(asset.size / 1048576).toStringAsFixed(1)} MB',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: secondaryLabel,
                                    ),
                                  ),
                                  if (downloading && progress != null) ...[
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: progress.clamp(0.0, 1.0),
                                        backgroundColor: fillColor,
                                        valueColor: AlwaysStoppedAnimation<Color>(primary),
                                        minHeight: 4,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${(progress * 100).toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: secondaryLabel,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (downloading)
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else if (installed)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Share with friends',
                                    onPressed: () => _shareResource(asset),
                                    icon: Icon(
                                      Icons.share_outlined,
                                      color: primary,
                                      size: 20,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete resource',
                                    onPressed: () => _delete(asset),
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
                                onPressed: () => _download(asset),
                                icon: Icon(
                                  Icons.cloud_download_outlined,
                                  color: primary,
                                  size: 22,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
      );

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      appBar: AppTopBar(
        titleText: 'Study Resources',
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload_outlined),
            tooltip: 'Import Resource',
            onPressed: _importResource,
          ),
        ],
      ),
      body: content,
    );
  }
}
