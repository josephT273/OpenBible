import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';
import 'package:provider/provider.dart';

class GlassToast {
  static void show(BuildContext context, String message, {Duration duration = const Duration(seconds: 2)}) {
    final themeColors = Provider.of<AppThemeProvider>(context, listen: false).colors;
    final overlay = Overlay.of(context);
    
    final borderCol = themeColors.divider.withValues(alpha: GlassTokens.borderOpacity);

    final entry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 80,
        left: 24,
        right: 24,
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(GlassRadius.large),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: GlassTokens.blurSigma, sigmaY: GlassTokens.blurSigma),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: themeColors.surface.withValues(alpha: GlassTokens.opacity),
                  borderRadius: BorderRadius.circular(GlassRadius.large),
                  border: Border.all(color: borderCol, width: 0.5),
                  boxShadow: GlassTokens.shadows(CupertinoColors.black),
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
