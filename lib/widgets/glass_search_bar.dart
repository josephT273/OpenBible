import 'package:flutter/material.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

/// Legacy GlassSearchBar migrated to solid Material 3 surface.
class GlassSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final double? blurSigma;
  final double? opacity;
  final double? borderRadius;

  const GlassSearchBar({
    super.key,
    required this.controller,
    required this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.blurSigma,
    this.opacity,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;
    final primary = Theme.of(context).colorScheme.primary;
    final double radius = borderRadius ?? AppRadius.md;
    final borderCol = themeColors.divider.withValues(alpha: 0.3);

    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(
          color: themeColors.cardBackground,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderCol, width: 0.5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: themeColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              autofocus: autofocus,
              style: TextStyle(
                fontSize: AppFontSize.bodyLarge,
                color: themeColors.textPrimary,
              ),
              cursorColor: primary,
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: TextStyle(
                  color: themeColors.textSecondary.withValues(alpha: 0.6),
                  fontSize: AppFontSize.bodyLarge,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: () {
                controller.clear();
                onChanged?.call('');
              },
              icon: Icon(
                Icons.cancel,
                color: themeColors.textSecondary,
                size: 18,
              ),
            ),
        ],
      ),
    ),
  );
 }
}
