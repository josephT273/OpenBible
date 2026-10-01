import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:provider/provider.dart';

/// Legacy GlassToast migrated to solid surface without glassmorphic blur.
class GlassToast {
  static void show(BuildContext context, String message, {Duration duration = const Duration(seconds: 2)}) {
    final themeColors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final overlay = Overlay.of(context);
    
    final borderCol = themeColors.divider.withValues(alpha: 0.3);

    final entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 80,
        left: 24,
        right: 24,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: themeColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: borderCol, width: 0.5),
              boxShadow: AppShadows.md(Colors.black),
            ),
            child: Text(
              message,
              style: TextStyle(
                color: themeColors.textPrimary,
                fontSize: AppFontSize.caption + 2,
                fontWeight: AppFontWeight.medium,
                decoration: TextDecoration.none,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(duration, () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }
}
