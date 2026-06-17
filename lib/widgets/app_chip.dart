import 'package:flutter/cupertino.dart';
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
    final labelColor = CupertinoColors.label.resolveFrom(context);
    final fillColor = CupertinoColors.tertiarySystemGroupedBackground
        .resolveFrom(context);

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
                  color: CupertinoColors.separator.withValues(alpha: 0.3)),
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
