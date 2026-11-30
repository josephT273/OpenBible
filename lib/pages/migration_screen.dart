import 'dart:async';
import 'package:flutter/material.dart';
import 'package:openbible/services/migration_service.dart';
import 'package:openbible/services/settings_service.dart';
import 'package:openbible/theme/app_theme_type.dart';
import 'package:openbible/theme/theme_presets.dart';

class MigrationScreen extends StatefulWidget {
  final VoidCallback onMigrationComplete;

  const MigrationScreen({
    super.key,
    required this.onMigrationComplete,
  });

  @override
  State<MigrationScreen> createState() => _MigrationScreenState();
}

class _MigrationScreenState extends State<MigrationScreen> {
  bool _isMigrating = false;
  double _progress = 0.0;
  String _statusText = 'Ready to upgrade local data';
  String? _errorMessage;
  StreamSubscription<MigrationProgress>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _startMigration() {
    setState(() {
      _isMigrating = true;
      _errorMessage = null;
      _progress = 0.05;
      _statusText = 'Starting migration...';
    });

    _subscription?.cancel();
    _subscription = MigrationService.instance.executeMigration().listen(
      (progress) {
        setState(() {
          _progress = progress.progress;
          _statusText = progress.description;
          if (progress.error != null) {
            _errorMessage = progress.error;
            _isMigrating = false;
          } else if (progress.isCompleted) {
            _isMigrating = false;
          }
        });

        if (progress.isCompleted) {
          _finalizeAndProceed();
        }
      },
      onError: (err) {
        setState(() {
          _isMigrating = false;
          _errorMessage = err.toString();
          _statusText = 'Migration failed';
        });
      },
    );
  }

  Future<void> _finalizeAndProceed() async {
    await SettingsService.instance.reload();
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      widget.onMigrationComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = kThemePresets[AppThemeType.classicDark]!;
    final isDone = _progress >= 1.0 && _errorMessage == null;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                color: colors.cardBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colors.divider, width: 1),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : Icons.storage_rounded,
                            size: 36,
                            color: isDone ? Colors.green : colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isDone
                            ? 'Database Upgrade Complete'
                            : 'Database Upgrade Required',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isDone
                            ? 'Your local data has been successfully migrated to the new SQLite database engine.'
                            : 'OpenBible has upgraded its storage engine to SQLite for faster searches and improved reliability. We need to migrate your existing local reading plans, streaks, and preferences.\n\nYour existing data will remain completely preserved during this process.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (_isMigrating || isDone) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _progress,
                            minHeight: 8,
                            backgroundColor: colors.surface,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDone ? Colors.green : colors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _statusText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDone ? Colors.green : colors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      if (!_isMigrating && !isDone)
                        ElevatedButton(
                          onPressed: _startMigration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.surface,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            _errorMessage != null
                                ? 'Retry Migration'
                                : 'Migrate My Data',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
