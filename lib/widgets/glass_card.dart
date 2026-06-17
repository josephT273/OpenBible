import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? borderColor;
  final double? borderRadius;
  final List<BoxShadow>? shadows;
  final Color? color;
  final VoidCallback? onTap;
  final double? blurSigma;
  final double? opacity;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.color,
    this.onTap,
    this.blurSigma,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;
    final baseColor = color ?? themeColors.cardBackground;
    final double activeOpacity = opacity ?? GlassTokens.opacity;
    final double activeBlur = blurSigma ?? GlassTokens.blurSigma;
    final double radius = borderRadius ?? GlassRadius.medium;
    final borderCol = borderColor ?? themeColors.divider.withValues(alpha: GlassTokens.borderOpacity);

    final card = Container(
      margin: margin ?? const EdgeInsets.only(bottom: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: activeBlur, sigmaY: activeBlur),
          child: Container(
            padding: padding ?? AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: baseColor.withValues(alpha: activeOpacity),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: borderCol),
              boxShadow: shadows ?? GlassTokens.shadows(CupertinoColors.black),
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      );
    }
    return card;
  }
}
