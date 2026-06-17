import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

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
    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;
    final double radius = borderRadius ?? GlassRadius.medium;
    final borderCol = themeColors.divider.withValues(alpha: GlassTokens.borderOpacity);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
        child: Container(
          decoration: BoxDecoration(
            color: themeColors.cardBackground.withValues(alpha: activeOpacity),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderCol, width: 0.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              Icon(
                CupertinoIcons.search,
                color: themeColors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CupertinoTextField(
                  controller: controller,
                  placeholder: placeholder,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  autofocus: autofocus,
                  decoration: null,
                  style: TextStyle(
                    fontSize: AppFontSize.bodyLarge,
                    color: themeColors.textPrimary,
                    decoration: TextDecoration.none,
                  ),
                  placeholderStyle: TextStyle(
                    color: themeColors.textSecondary.withValues(alpha: 0.6),
                    fontSize: AppFontSize.bodyLarge,
                  ),
                  cursorColor: CupertinoTheme.of(context).primaryColor,
                ),
              ),
              if (controller.text.isNotEmpty)
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                  child: Icon(
                    CupertinoIcons.xmark_circle_fill,
                    color: themeColors.textSecondary,
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
