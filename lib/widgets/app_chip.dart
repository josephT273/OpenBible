import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class AppChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color? selectedColor;
  final Color? selectedLabelColor;
  final double? height;

  const AppChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.selectedColor,
    this.selectedLabelColor,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final labelColor = context.appThemeColors.textPrimary;
    final fillColor = context.appThemeColors.cardBackground;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height ?? 36,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? (selectedColor ?? primary)
              : fillColor,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: isSelected
              ? null
              : Border.all(
                  color: context.appThemeColors.divider.withValues(alpha: 0.3)),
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
    );
  }
}
