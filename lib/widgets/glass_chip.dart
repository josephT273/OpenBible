import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class GlassChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color? selectedColor;
  final Color? selectedLabelColor;
  final double? height;
  final double? blurSigma;
  final double? opacity;

  const GlassChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.selectedColor,
    this.selectedLabelColor,
    this.height,
    this.blurSigma,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final labelColor = context.appThemeColors.textPrimary;
    final themeColors = context.appThemeColors;

    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;
    
    final borderCol = themeColors.divider.withValues(alpha: GlassTokens.borderOpacity);

    final chipColor = isSelected
        ? (selectedColor ?? primary).withValues(alpha: 0.8)
        : themeColors.cardBackground.withValues(alpha: activeOpacity);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
          child: Container(
            height: height ?? 36,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: chipColor,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: borderCol, width: 0.5),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppFontSize.caption + 1,
                fontWeight: AppFontWeight.medium,
                color: isSelected
                    ? (selectedLabelColor ??
                        CupertinoTheme.of(context).primaryContrastingColor)
                    : labelColor,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
