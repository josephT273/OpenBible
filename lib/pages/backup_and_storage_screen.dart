import 'dart:io';
import 'package:flutter/material.dart';
import 'package:openbible/database/note_database.dart';
import 'package:openbible/providers/app_streak_provider.dart';
import 'package:openbible/providers/bible_provider.dart';
import 'package:openbible/providers/reading_plan_provider.dart';
import 'package:openbible/providers/verse_bookmark_provider.dart';
import 'package:openbible/services/data_transfer_service.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:openbible/widgets/app_card.dart';
import 'package:openbible/widgets/app_dialog.dart';
import 'package:openbible/widgets/app_top_bar.dart';
import 'package:provider/provider.dart';

/// Screen allowing users to:
/// 1. Backup, share, and restore user data (Drift SQLite database + Hive boxes)
/// 2. Share downloaded Bible SQLite files with friends or export to folder
/// 3. Share downloaded Study Resource SQLite files with friends or export to folder
/// 4. Bundle all downloaded offline resources into a single package for friends
/// 5. Import any external SQLite Bible, resource, or backup file
class BackupAndStorageScreen extends StatefulWidget {
  const BackupAndStorageScreen({super.key});

  @override
  State<BackupAndStorageScreen> createState() => _BackupAndStorageScreenState();
}

class _BackupAndStorageScreenState extends State<BackupAndStorageScreen> {
  final _service = DataTransferService();

  bool _isLoading = true;
  bool _isProcessing = false;
  String _processingMessage = '';

  List<InstalledBibleInfo> _bibles = [];
  List<InstalledResourceInfo> _resources = [];

  @override
  void initState() {
    super.initState();
    _loadInstalledData();
  }

  Future<void> _loadInstalledData() async {
    setState(() => _isLoading = true);
    try {
      final bibles = await _service.getInstalledBibles();
      final resources = await _service.getInstalledResources();
      if (mounted) {
        setState(() {
          _bibles = bibles;
          _resources = resources;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showToast('Failed to load storage details: $e', isError: true);
      }
    }
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ACTIONS: USER DATA BACKUP & RESTORE
  // ---------------------------------------------------------------------------

  Future<void> _shareUserDataBackup() async {
    setState(() {
      _isProcessing = true;
      _processingMessage = 'Creating user data backup...';
    });

    try {
      await _service.shareUserDataBackup();
      if (mounted) {
        _showToast('Backup prepared for sharing');
      }
    } catch (e) {
      if (mounted) {
        _showToast('Failed to export backup: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _saveUserDataBackupToFolder() async {
    setState(() {
      _isProcessing = true;
      _processingMessage = 'Creating user data backup...';
    });

    try {
      final backupFile = await _service.createUserDataBackup();
      final savedPath = await _service.exportFileToDirectory(backupFile);
      if (mounted) {
        if (savedPath != null) {
          _showToast('Backup saved to: $savedPath');
        }
      }
    } catch (e) {
      if (mounted) {
        _showToast('Failed to save backup: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // ACTIONS: RESOURCE BUNDLE EXPORT
  // ---------------------------------------------------------------------------

  Future<void> _shareResourcesBundle() async {
    if (_bibles.isEmpty && _resources.isEmpty) {
      _showToast('No downloaded Bibles or resources to bundle', isError: true);
      return;
    }

    setState(() {
      _isProcessing = true;
      _processingMessage = 'Bundling all offline Bibles & resources...';
    });

    try {
      await _service.shareResourcesBundle();
      if (mounted) {
        _showToast('Offline resources bundle prepared for sharing');
      }
    } catch (e) {
      if (mounted) {
        _showToast('Failed to create bundle: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _saveResourcesBundleToFolder() async {
    if (_bibles.isEmpty && _resources.isEmpty) {
      _showToast('No downloaded Bibles or resources to bundle', isError: true);
      return;
    }

    setState(() {
      _isProcessing = true;
      _processingMessage = 'Bundling all offline Bibles & resources...';
    });

    try {
      final bundleFile = await _service.createResourcesBundle();
      final savedPath = await _service.exportFileToDirectory(bundleFile);
      if (mounted) {
        if (savedPath != null) {
          _showToast('Resources bundle saved to: $savedPath');
        }
      }
    } catch (e) {
      if (mounted) {
        _showToast('Failed to save bundle: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // ACTIONS: INDIVIDUAL FILE SHARING & EXPORT
  // ---------------------------------------------------------------------------

  Future<void> _shareFile(File file, String displayName) async {
    try {
      await _service.shareFile(
        file,
        title: displayName,
        text: 'OpenBible database file: $displayName',
      );
    } catch (e) {
      _showToast('Failed to share $displayName: $e', isError: true);
    }
  }

  Future<void> _exportFile(File file, String displayName) async {
    try {
      final savedPath = await _service.exportFileToDirectory(file);
      if (savedPath != null && mounted) {
        _showToast('Exported $displayName to folder');
      }
    } catch (e) {
      _showToast('Failed to export $displayName: $e', isError: true);
    }
  }

  // ---------------------------------------------------------------------------
  // ACTIONS: UNIVERSAL FILE IMPORT
  // ---------------------------------------------------------------------------

  Future<void> _pickAndImportFile() async {
    try {
      final pickedFile = await _service.pickFileToImport();
      if (pickedFile == null || !mounted) return;

      setState(() {
        _isProcessing = true;
        _processingMessage = 'Inspecting database file...';
      });

      final detection = await _service.inspectFile(pickedFile);
      if (!mounted) return;

      setState(() => _isProcessing = false);

      final shouldProceed = await _showImportConfirmationDialog(detection);
      if (shouldProceed != true || !mounted) return;

      setState(() {
        _isProcessing = true;
        _processingMessage = 'Importing and validating data...';
      });

      final successMsg = await _service.executeImport(pickedFile, detection);

      // Instantly reload all in-memory providers so notes, bookmarks,
      // reading plans, and Bible versions update immediately across all screens.
      if (mounted) {
        await NoteDatabase().reload();
        try {
          await context.read<VerseBookmarkProvider>().reload();
        } catch (_) {}
        try {
          await context.read<ReadingPlanProvider>().load();
        } catch (_) {}
        try {
          await context.read<AppStreakProvider>().load();
        } catch (_) {}
        try {
          final bibleProvider = Provider.of<BibleProvider>(context, listen: false);
          await bibleProvider.loadVersions();
        } catch (_) {}
      }

      await _loadInstalledData();

      if (mounted) {
        _showToast(successMsg);
      }
    } catch (e) {
      if (mounted) {
        _showToast('Import failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<bool?> _showImportConfirmationDialog(
    ImportDetectionResult detection,
  ) {
    IconData icon;
    String typeLabel;

    switch (detection.type) {
      case ImportType.bible:
        icon = Icons.menu_book_rounded;
        typeLabel = 'Bible Translation';
        break;
      case ImportType.studyResource:
        icon = Icons.auto_stories_rounded;
        typeLabel = 'Study Resource';
        break;
      case ImportType.userDataBackup:
        icon = Icons.backup_rounded;
        typeLabel = 'User Data Backup';
        break;
      case ImportType.resourceBundle:
        icon = Icons.folder_zip_rounded;
        typeLabel = 'Resources Bundle';
        break;
      case ImportType.unknown:
        icon = Icons.help_outline_rounded;
        typeLabel = 'Unknown Database';
        break;
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppDialog.show<bool>(
      context,
      title: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text('Import $typeLabel')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detection.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(detection.description),
          const SizedBox(height: 10),
          Text(
            'File size: ${_service.formatBytes(detection.fileSizeBytes)}',
            style: TextStyle(
              fontSize: 12.5,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (detection.type == ImportType.userDataBackup) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
              ),
              child: const Text(
                'Notice: Restoring will overwrite existing notes and bookmarks with the backup data.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ],
      ),
      actions: [
        AppDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        AppDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Import'),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD METHOD & UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeColors = context.appThemeColors;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppTopBar(
        titleText: 'Backup, Export & Share',
        actions: [
          IconButton(
            tooltip: 'Import from File',
            icon: const Icon(Icons.file_upload_outlined),
            onPressed: _isProcessing ? null : _pickAndImportFile,
          ),
        ],
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadInstalledData,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.lg,
                    ),
                    children: [
                      _buildOverviewCard(themeColors, colorScheme),
                      const SizedBox(height: AppSpacing.lg),
                      _buildUserDataCard(themeColors, colorScheme),
                      const SizedBox(height: AppSpacing.lg),
                      _buildBiblesCard(themeColors, colorScheme),
                      const SizedBox(height: AppSpacing.lg),
                      _buildStudyResourcesCard(themeColors, colorScheme),
                      const SizedBox(height: AppSpacing.lg),
                      _buildResourceBundleCard(themeColors, colorScheme),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.6),
              child: Center(
                child: AppCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          _processingMessage,
                          style: TextStyle(
                            color: themeColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    AppThemeColors themeColors,
    ColorScheme colorScheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.sync_alt_rounded,
                  color: colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offline Data & Storage',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: themeColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_bibles.length} Bibles · ${_resources.length} study resources installed',
                      style: TextStyle(
                        fontSize: 13,
                        color: themeColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Share downloaded SQLite files with friends nearby or across chat apps so they do not need internet to download them. You can also backup notes and bookmarks.',
            style: TextStyle(
              fontSize: 13,
              color: themeColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
            ),
            onPressed: _isProcessing ? null : _pickAndImportFile,
            icon: const Icon(Icons.file_upload_outlined, size: 18),
            label: const Text('Import from File (.sqlite, .openbible)'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDataCard(
    AppThemeColors themeColors,
    ColorScheme colorScheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.backup_outlined, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'User Data & Settings Backup',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: themeColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Backs up your notes, bookmarks, highlights, reading streak, and app preferences into a portable .openbible file.',
            style: TextStyle(
              fontSize: 13,
              color: themeColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _shareUserDataBackup,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Share Backup'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _isProcessing ? null : _saveUserDataBackupToFolder,
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Save to Folder'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBiblesCard(
    AppThemeColors themeColors,
    ColorScheme colorScheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Downloaded Bibles (${_bibles.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: themeColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Share raw SQLite Bible translations with others.',
            style: TextStyle(
              fontSize: 12.5,
              color: themeColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          if (_bibles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No external Bibles downloaded yet.',
                style: TextStyle(
                  color: themeColors.textSecondary,
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _bibles.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, color: themeColors.divider),
              itemBuilder: (context, index) {
                final b = _bibles[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                                color: themeColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${b.id.toUpperCase()} · ${_service.formatBytes(b.sizeBytes)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: themeColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Share with friends',
                        icon: const Icon(Icons.share_outlined, size: 20),
                        onPressed: () => _shareFile(b.file, b.name),
                      ),
                      IconButton(
                        tooltip: 'Export to folder',
                        icon: const Icon(Icons.folder_open_outlined, size: 20),
                        onPressed: () => _exportFile(b.file, b.name),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildStudyResourcesCard(
    AppThemeColors themeColors,
    ColorScheme colorScheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_rounded, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Downloaded Study Resources (${_resources.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: themeColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Share Strong\'s Concordance, Commentaries, or Lectionary SQLite databases.',
            style: TextStyle(
              fontSize: 12.5,
              color: themeColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          if (_resources.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No study resources downloaded yet.',
                style: TextStyle(
                  color: themeColors.textSecondary,
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _resources.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, color: themeColors.divider),
              itemBuilder: (context, index) {
                final r = _resources[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.5,
                                color: themeColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${r.fileName} · ${_service.formatBytes(r.sizeBytes)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: themeColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Share with friends',
                        icon: const Icon(Icons.share_outlined, size: 20),
                        onPressed: () => _shareFile(r.file, r.name),
                      ),
                      IconButton(
                        tooltip: 'Export to folder',
                        icon: const Icon(Icons.folder_open_outlined, size: 20),
                        onPressed: () => _exportFile(r.file, r.name),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResourceBundleCard(
    AppThemeColors themeColors,
    ColorScheme colorScheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.folder_zip_outlined, color: colorScheme.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bundle All Offline Resources',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: themeColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Package all your installed Bibles and study resources into a single .openbible archive so a friend can install all of them at once with one tap.',
            style: TextStyle(
              fontSize: 13,
              color: themeColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _shareResourcesBundle,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Share Bundle'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _isProcessing ? null : _saveResourcesBundleToFolder,
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Save Bundle'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
