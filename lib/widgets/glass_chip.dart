import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

/// Legacy GlassChip migrated to solid surface without glassmorphic blur.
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
    final primary = Theme.of(context).colorScheme.primary;
    final labelColor = context.appThemeColors.textPrimary;
    final themeColors = context.appThemeColors;
    final borderCol = themeColors.divider.withValues(alpha: 0.3);

    final chipColor = isSelected
        ? (selectedColor ?? primary)
        : themeColors.cardBackground;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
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
                  ? (selectedLabelColor ?? Theme.of(context).colorScheme.onPrimary)
                  : labelColor,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
